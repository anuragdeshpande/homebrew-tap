import Darwin
import Foundation

/// Captured outcome from a bounded, deadlock-free subprocess execution.
public struct SubprocessResult: Sendable {
    public let exitCode: Int32
    public let stdout: Data
    public let stderr: Data
    public let timedOut: Bool

    public var stdoutString: String {
        String(data: stdout, encoding: .utf8) ?? ""
    }

    public var stderrString: String {
        String(data: stderr, encoding: .utf8) ?? ""
    }
}

private final class LockedDataBuffer: @unchecked Sendable {
    private let lock = NSLock()
    private var storage = Data()
    private let maxBytes: Int

    init(maxBytes: Int) {
        self.maxBytes = max(1024, maxBytes)
    }

    func append(_ chunk: Data) {
        guard !chunk.isEmpty else { return }
        lock.lock()
        let remaining = maxBytes - storage.count
        if remaining > 0 {
            storage.append(chunk.prefix(remaining))
        }
        lock.unlock()
    }

    var data: Data {
        lock.lock()
        defer { lock.unlock() }
        return storage
    }
}

/// Runs subprocesses with concurrent pipe draining (preventing 64 KB pipe deadlocks) and bounded timeouts.
public enum SubprocessRunner {
    /// Synchronously executes `executableURL` while concurrently draining stdout/stderr pipes and enforcing `timeoutSeconds`.
    public static func runSync(
        executableURL: URL,
        arguments: [String],
        environment: [String: String]? = nil,
        stdinData: Data? = nil,
        timeoutSeconds: TimeInterval = 30.0,
        maxOutputBytes: Int = 4_194_304
    ) throws -> SubprocessResult {
        let process = Process()
        process.executableURL = executableURL
        process.arguments = arguments
        if let environment {
            process.environment = environment
        }

        let stdoutPipe = Pipe()
        let stderrPipe = Pipe()
        process.standardOutput = stdoutPipe
        process.standardError = stderrPipe

        let stdinPipe: Pipe?
        if stdinData != nil {
            let pipe = Pipe()
            process.standardInput = pipe
            stdinPipe = pipe
        } else {
            process.standardInput = FileHandle.nullDevice
            stdinPipe = nil
        }

        let stdoutBuf = LockedDataBuffer(maxBytes: maxOutputBytes)
        let stderrBuf = LockedDataBuffer(maxBytes: maxOutputBytes)
        stdoutPipe.fileHandleForReading.readabilityHandler = { handle in
            let chunk = handle.availableData
            if chunk.isEmpty {
                handle.readabilityHandler = nil
            } else {
                stdoutBuf.append(chunk)
            }
        }
        stderrPipe.fileHandleForReading.readabilityHandler = { handle in
            let chunk = handle.availableData
            if chunk.isEmpty {
                handle.readabilityHandler = nil
            } else {
                stderrBuf.append(chunk)
            }
        }

        let exitSemaphore = DispatchSemaphore(value: 0)
        process.terminationHandler = { _ in
            exitSemaphore.signal()
        }

        try process.run()

        if let stdinData, let stdinHandle = stdinPipe?.fileHandleForWriting {
            DispatchQueue.global(qos: .utility).async {
                try? stdinHandle.write(contentsOf: stdinData)
                try? stdinHandle.close()
            }
        }

        let waitResult = exitSemaphore.wait(timeout: .now() + max(0.1, timeoutSeconds))
        var timedOut = false
        if waitResult == .timedOut {
            timedOut = true
            process.terminate()
            if exitSemaphore.wait(timeout: .now() + 0.2) == .timedOut, process.isRunning {
                Darwin.kill(process.processIdentifier, SIGKILL)
                _ = exitSemaphore.wait(timeout: .now() + 0.2)
            }
        }

        stdoutPipe.fileHandleForReading.readabilityHandler = nil
        stderrPipe.fileHandleForReading.readabilityHandler = nil
        if let trailingOut = try? stdoutPipe.fileHandleForReading.readToEnd(), !trailingOut.isEmpty {
            stdoutBuf.append(trailingOut)
        }
        if let trailingErr = try? stderrPipe.fileHandleForReading.readToEnd(), !trailingErr.isEmpty {
            stderrBuf.append(trailingErr)
        }

        return SubprocessResult(
            exitCode: timedOut ? -1 : process.terminationStatus,
            stdout: stdoutBuf.data,
            stderr: stderrBuf.data,
            timedOut: timedOut
        )
    }

    /// Asynchronously executes `executableURL` off `@MainActor` with concurrent pipe draining and timeout enforcement.
    public static func run(
        executableURL: URL,
        arguments: [String],
        environment: [String: String]? = nil,
        stdinData: Data? = nil,
        timeout: Duration = .seconds(30),
        maxOutputBytes: Int = 4_194_304
    ) async throws -> SubprocessResult {
        let components = timeout.components
        let timeoutSeconds = Double(components.seconds) + Double(components.attoseconds) / 1e18
        return try await Task.detached(priority: .utility) {
            try runSync(
                executableURL: executableURL,
                arguments: arguments,
                environment: environment,
                stdinData: stdinData,
                timeoutSeconds: max(0.1, timeoutSeconds),
                maxOutputBytes: maxOutputBytes
            )
        }.value
    }
}

import Foundation

public enum ExtensionStorageError: Error, Equatable, Sendable, LocalizedError {
    case invalidExtensionID(String)
    case invalidFileName(String)
    case encodingFailed

    public var errorDescription: String? {
        switch self {
        case .invalidExtensionID(let id):
            return "Invalid extension identifier '\(id)'."
        case .invalidFileName(let name):
            return "Invalid storage file name '\(name)'."
        case .encodingFailed:
            return "Unable to encode extension storage payload."
        }
    }
}

/// Cross-extension atomic JSON persistence scoped to `Application Support/Archipelago/Extensions/<id>`.
public struct ExtensionStorage<T: Codable & Sendable>: Sendable {
    public let fileURL: URL

    public init(extensionID: String, fileName: String = "settings.json") throws {
        let dir = try Self.resolveExtensionDirectory(extensionID: extensionID)
        try self.init(directoryURL: dir, fileName: fileName)
    }

    public init(directoryURL: URL, fileName: String = "settings.json") throws {
        let trimmed = fileName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty,
              !trimmed.contains(".."),
              !trimmed.contains("/"),
              !trimmed.contains("\\") else {
            throw ExtensionStorageError.invalidFileName(fileName)
        }
        self.fileURL = directoryURL.appendingPathComponent(trimmed, isDirectory: false)
    }

    public static func resolveExtensionDirectory(extensionID: String) throws -> URL {
        let trimmed = extensionID.trimmingCharacters(in: .whitespacesAndNewlines)
        let allowed = CharacterSet.alphanumerics.union(CharacterSet(charactersIn: "._-"))
        guard !trimmed.isEmpty,
              !trimmed.contains(".."),
              trimmed.unicodeScalars.allSatisfy({ allowed.contains($0) }) else {
            throw ExtensionStorageError.invalidExtensionID(extensionID)
        }
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support", isDirectory: true)
        return appSupport
            .appendingPathComponent("Archipelago", isDirectory: true)
            .appendingPathComponent("Extensions", isDirectory: true)
            .appendingPathComponent(trimmed, isDirectory: true)
    }

    public func load(decoder: JSONDecoder = JSONDecoder()) throws -> T? {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            return nil
        }
        let data = try Data(contentsOf: fileURL)
        return try decoder.decode(T.self, from: data)
    }

    public func loadOrDefault(_ defaultValue: @autoclosure () -> T, decoder: JSONDecoder = JSONDecoder()) -> T {
        (try? load(decoder: decoder)) ?? defaultValue()
    }

    public func save(_ value: T, encoder: JSONEncoder? = nil) throws {
        let resolvedEncoder = encoder ?? Self.defaultEncoder()
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(
            at: directory,
            withIntermediateDirectories: true,
            attributes: [.posixPermissions: NSNumber(value: Int16(0o700))]
        )
        try FileManager.default.setAttributes(
            [.posixPermissions: NSNumber(value: Int16(0o700))],
            ofItemAtPath: directory.path
        )

        let data = try resolvedEncoder.encode(value)
        let tempURL = directory.appendingPathComponent(".\(fileURL.lastPathComponent).tmp.\(ProcessInfo.processInfo.processIdentifier)")
        try data.write(to: tempURL, options: [.atomic])
        try FileManager.default.setAttributes(
            [.posixPermissions: NSNumber(value: Int16(0o600))],
            ofItemAtPath: tempURL.path
        )
        if FileManager.default.fileExists(atPath: fileURL.path) {
            _ = try FileManager.default.replaceItemAt(fileURL, withItemAt: tempURL)
        } else {
            try FileManager.default.moveItem(at: tempURL, to: fileURL)
        }
        try FileManager.default.setAttributes(
            [.posixPermissions: NSNumber(value: Int16(0o600))],
            ofItemAtPath: fileURL.path
        )
    }

    private static func defaultEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }
}

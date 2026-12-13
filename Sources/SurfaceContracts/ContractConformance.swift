import Foundation

public enum IPCFrameError: Error, Equatable, Sendable {
    case emptyPayload
    case payloadTooLarge
    case invalidLengthPrefix
    case lengthMismatch
}

public struct IPCFrame: Equatable, Sendable {
    public static let maximumPayloadLength = 8_388_608
    public let payload: [UInt8]

    public init(payload: [UInt8]) {
        self.payload = payload
    }

    public var isValid: Bool { !payload.isEmpty && payload.count <= Self.maximumPayloadLength }

    public func encoded() -> [UInt8] {
        let length = UInt32(payload.count)
        return [
            UInt8((length >> 24) & 0xff), UInt8((length >> 16) & 0xff),
            UInt8((length >> 8) & 0xff), UInt8(length & 0xff)
        ] + payload
    }

    public static func decode(_ bytes: [UInt8]) -> Result<Self, IPCFrameError> {
        guard bytes.count >= 4 else { return .failure(.invalidLengthPrefix) }
        let length = (UInt32(bytes[0]) << 24)
            | (UInt32(bytes[1]) << 16)
            | (UInt32(bytes[2]) << 8)
            | UInt32(bytes[3])
        guard length > 0 else { return .failure(.emptyPayload) }
        guard length <= maximumPayloadLength else { return .failure(.payloadTooLarge) }
        guard Int(length) == bytes.count - 4 else { return .failure(.lengthMismatch) }
        return .success(Self(payload: Array(bytes.dropFirst(4))))
    }
}

public enum ConformanceFixtureResult: Equatable, Sendable {
    case passed
    case failed(String)
}

public struct ConformanceFixture: Sendable {
    public let name: String
    public let run: @Sendable () -> ConformanceFixtureResult

    public init(name: String, run: @escaping @Sendable () -> ConformanceFixtureResult) {
        self.name = name
        self.run = run
    }
}

public enum ContractConformance {
    public static let sharedFixtures: [SharedConformanceFixture] = [
        fixture("valid-v1-negotiation", .validNegotiation, .pass),
        fixture("incompatible-schema", .incompatibleSchema, .reject),
        fixture("typed-activation-failures", .typedActivationFailures, .reject),
        fixture("version-boundary", .versionBoundary, .pass),
        fixture("malformed-manifest", .malformedManifest, .reject),
        fixture("stale-sdui-update", .staleSDUI, .reject),
        fixture("unsupported-required-primitive", .unsupportedRequiredPrimitive, .reject),
        fixture("ipc-boundary-frame", .validIPC, .pass),
        fixture("ipc-invalid-frame", .invalidIPC, .reject)
    ]

    private static func fixture(
        _ identifier: String,
        _ scenario: SharedFixtureScenario,
        _ expectation: SharedFixtureExpectation
    ) -> SharedConformanceFixture {
        SharedConformanceFixture(
            identifier: identifier,
            scenario: scenario,
            expectation: expectation,
            payload: Data(scenario.rawValue.utf8)
        )
    }

    public static func encodedSharedFixtures() throws -> Data {
        try JSONEncoder().encode(sharedFixtures)
    }

    public static func loadCanonicalFixtures() throws -> [SharedConformanceFixture] {
        guard let url = Bundle.module.url(
            forResource: "conformance-v1",
            withExtension: "json"
        ) else {
            throw CocoaError(.fileNoSuchFile)
        }
        return try JSONDecoder().decode(
            [SharedConformanceFixture].self,
            from: Data(contentsOf: url)
        )
    }

    public static func runSharedFixtures(
        _ encoded: Data? = nil
    ) throws -> [String] {
        let fixtures = try encoded.map { try JSONDecoder().decode(
            [SharedConformanceFixture].self,
            from: $0
        ) } ?? sharedFixtures
        let canonical = try loadCanonicalFixtures()
        guard fixtures == canonical else {
            return ["fixture set differs from canonical conformance vectors"]
        }
        return fixtures.flatMap { fixture in
            guard Data(fixture.scenario.rawValue.utf8) == fixture.payload else {
                return ["\(fixture.identifier): payload does not match scenario"]
            }
            return evaluateSharedFixture(fixture)
        }
    }

    private static func evaluateSharedFixture(
        _ fixture: SharedConformanceFixture
    ) -> [String] {
        let accepted: Bool
        switch fixture.scenario {
        case .validNegotiation:
            accepted = ContractNegotiator.negotiate(host: .v1, peer: .v1).negotiated != nil
        case .incompatibleSchema:
            accepted = ContractNegotiator.negotiate(
                host: ContractSet(ranges: [.sdui: ContractVersionRange(
                    lowerBound: ContractVersion(major: 2, minor: 0),
                    upperBound: ContractVersion(major: 2, minor: 0)
                )]),
                peer: ContractSet(ranges: [.sdui: ContractVersionRange(
                    lowerBound: ContractVersion(major: 1, minor: 0),
                    upperBound: ContractVersion(major: 1, minor: 0)
                )]),
                requiredFamilies: [.sdui]
            ).negotiated != nil
        case .typedActivationFailures:
            let handshake = ContractActivationValidator.validateHandshake(
                host: ContractHandshake(contracts: .v1),
                peer: ContractHandshake(contracts: ContractSet(ranges: [:]))
            )
            let capability = ContractActivationValidator.validateCapability(
                "clipboard.read-write",
                available: []
            )
            let trust = ContractActivationValidator.validateTrust(
                artifactID: "unsigned",
                approved: []
            )
            let dependency = ContractActivationValidator.validateDependency(
                ArtifactDependency(identifier: "librespeed", source: "source", sha256: "actual"),
                approvedDigests: ["librespeed": "expected"]
            )
            accepted = !(isExpectedFailure(handshake) &&
                isExpectedFailure(capability) &&
                isExpectedFailure(trust) &&
                isExpectedFailure(dependency))
        case .versionBoundary:
            let version = ContractVersion(major: 1, minor: 1)
            let range = ContractVersionRange(lowerBound: .init(major: 1, minor: 0), upperBound: version)
            accepted = ContractNegotiator.negotiate(
                host: ContractSet(ranges: Dictionary(uniqueKeysWithValues: ContractFamily.allCases.map { ($0, range) })),
                peer: ContractSet(ranges: Dictionary(uniqueKeysWithValues: ContractFamily.allCases.map { ($0, range) }))
            ).negotiated?.versions.values.allSatisfy { $0 == version } ?? false
        case .malformedManifest:
            accepted = ExtensionManifest(identifier: "", displayName: "", contracts: .v1)
                .validationIssues().isEmpty
        case .staleSDUI:
            let tree = SDUITree.speedTest(title: "Network test", progress: 0, status: "Starting")
            var state = SDUIState(tree: tree, revision: 1)
            accepted = state.apply(.snapshot(SDUISnapshot(revision: 1, tree: tree))).accepted
        case .unsupportedRequiredPrimitive:
            accepted = SDUIPrimitive.approved.contains(.chart)
        case .validIPC:
            if case .success = IPCFrame.decode(IPCFrame(payload: [1]).encoded()) {
                accepted = true
            } else {
                accepted = false
            }
        case .invalidIPC:
            if case .success = IPCFrame.decode([0, 0, 0, 2, 1]) {
                accepted = true
            } else {
                accepted = false
            }
        }
        let expectedAcceptance = fixture.expectation == .pass
        return accepted == expectedAcceptance ? [] : ["\(fixture.identifier): unexpected result"]
    }

    private static func isExpectedFailure<T>(
        _ result: Result<T, ContractActivationFailure>
    ) -> Bool {
        if case .failure = result { return true }
        return false
    }

    public static let fixtures: [ConformanceFixture] = sharedFixtures.map { fixture in
        ConformanceFixture(name: fixture.identifier) {
            let failures = evaluateSharedFixture(fixture)
            return failures.isEmpty ? .passed : .failed(failures.joined(separator: "; "))
        }
    }

    @discardableResult
    public static func run() -> [String] {
        fixtures.compactMap { fixture in
            switch fixture.run() {
            case .passed: return nil
            case .failed(let message): return "\(fixture.name): \(message)"
            }
        }
    }
}

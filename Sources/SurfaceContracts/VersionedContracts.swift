import Foundation

public enum ContractFamily: String, CaseIterable, Codable, Sendable {
    case manifest
    case ipc
    case sdui
    case lifecycle
    case capability
    case trust
    case catalog
    case dependency
    case conformance
}

public struct ContractVersion: Hashable, Comparable, Codable, Sendable {
    public let major: UInt16
    public let minor: UInt16

    public init(major: UInt16, minor: UInt16) {
        self.major = major
        self.minor = minor
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.major, lhs.minor) < (rhs.major, rhs.minor)
    }
}

public struct ContractVersionRange: Equatable, Codable, Sendable {
    public let lowerBound: ContractVersion
    public let upperBound: ContractVersion

    public init(lowerBound: ContractVersion, upperBound: ContractVersion) {
        self.lowerBound = lowerBound
        self.upperBound = upperBound
    }

    public var isValid: Bool { lowerBound <= upperBound }

    public func contains(_ version: ContractVersion) -> Bool {
        lowerBound <= version && version <= upperBound
    }

    public func intersection(with other: Self) -> Self? {
        let lower = max(lowerBound, other.lowerBound)
        let upper = min(upperBound, other.upperBound)
        guard lower <= upper else { return nil }
        return Self(lowerBound: lower, upperBound: upper)
    }
}

public struct ContractSet: Equatable, Codable, Sendable {
    public let ranges: [ContractFamily: ContractVersionRange]

    public init(ranges: [ContractFamily: ContractVersionRange]) {
        self.ranges = ranges
    }

    public static let v1 = Self(
        ranges: Dictionary(
            uniqueKeysWithValues: ContractFamily.allCases.map {
                ($0, ContractVersionRange(
                    lowerBound: ContractVersion(major: 1, minor: 0),
                    upperBound: ContractVersion(major: 1, minor: 0)
                ))
            }
        )
    )
}

public enum ContractNegotiationFailure: Equatable, Sendable {
    case malformedRange(family: ContractFamily)
    case missingFamily(ContractFamily)
    case incompatibleRange(family: ContractFamily, host: ContractVersionRange, peer: ContractVersionRange)
}

public enum ContractActivationFailure: Error, Equatable, Sendable {
    case handshake(ContractNegotiationFailure)
    case unsupportedSchema(ContractFamily)
    case unsupportedRequiredPrimitive(SDUIPrimitive)
    case unavailableCapability(String)
    case untrustedArtifact(String)
    case invalidDependency(String)
}

public struct ContractDeprecation: Codable, Equatable, Sendable {
    public let family: ContractFamily
    public let version: ContractVersion
    public let supportedUntilMajor: UInt16
    public let message: String

    public init(
        family: ContractFamily,
        version: ContractVersion,
        supportedUntilMajor: UInt16,
        message: String
    ) {
        self.family = family
        self.version = version
        self.supportedUntilMajor = supportedUntilMajor
        self.message = message
    }

    public func diagnostic(for selected: ContractVersion) -> String? {
        guard selected == version else { return nil }
        return message
    }
}

public struct ContractMigrationAdapter: Codable, Equatable, Sendable {
    public let identifier: String
    public let family: ContractFamily
    public let from: ContractVersion
    public let to: ContractVersion
    public let deprecation: ContractDeprecation

    public init(
        identifier: String,
        family: ContractFamily,
        from: ContractVersion,
        to: ContractVersion,
        deprecation: ContractDeprecation
    ) {
        self.identifier = identifier
        self.family = family
        self.from = from
        self.to = to
        self.deprecation = deprecation
    }

    public var isOneMajorWindow: Bool {
        to.major >= from.major &&
            to.major - from.major <= 1 &&
            to.major <= deprecation.supportedUntilMajor &&
            deprecation.family == family &&
            deprecation.version == from
    }
}

public enum ContractMigrationDiagnostic: Equatable, Sendable {
    case deprecated(ContractDeprecation)
    case unsupportedMigration(family: ContractFamily, from: ContractVersion, to: ContractVersion)
}

public struct ContractHandshake: Equatable, Sendable {
    public let contracts: ContractSet

    public init(contracts: ContractSet) {
        self.contracts = contracts
    }
}

public enum ContractActivationValidator {
    public static func validateHandshake(
        host: ContractHandshake,
        peer: ContractHandshake
    ) -> Result<NegotiatedContracts, ContractActivationFailure> {
        switch ContractNegotiator.negotiate(host: host.contracts, peer: peer.contracts) {
        case .accepted(let result):
            return .success(result)
        case .rejected(let failure):
            return .failure(.handshake(failure))
        }
    }

    public static func validateRequiredPrimitive(
        _ primitive: SDUIPrimitive,
        supported: Set<SDUIPrimitive>
    ) -> Result<Void, ContractActivationFailure> {
        supported.contains(primitive)
            ? .success(())
            : .failure(.unsupportedRequiredPrimitive(primitive))
    }

    public static func validateCapability(
        _ capability: String,
        available: Set<String>
    ) -> Result<Void, ContractActivationFailure> {
        available.contains(capability)
            ? .success(())
            : .failure(.unavailableCapability(capability))
    }

    public static func validateTrust(
        artifactID: String,
        approved: Set<String>
    ) -> Result<Void, ContractActivationFailure> {
        approved.contains(artifactID)
            ? .success(())
            : .failure(.untrustedArtifact(artifactID))
    }

    public static func validateDependency(
        _ dependency: ArtifactDependency,
        approvedDigests: [String: String]
    ) -> Result<Void, ContractActivationFailure> {
        guard approvedDigests[dependency.identifier] == dependency.sha256 else {
            return .failure(.invalidDependency(dependency.identifier))
        }
        return .success(())
    }
}

public struct NegotiatedContracts: Codable, Equatable, Sendable {
    public let versions: [ContractFamily: ContractVersion]

    public init(versions: [ContractFamily: ContractVersion]) {
        self.versions = versions
    }
}

public enum ContractNegotiationResult: Equatable, Sendable {
    case accepted(NegotiatedContracts)
    case rejected(ContractNegotiationFailure)

    public var negotiated: NegotiatedContracts? {
        guard case .accepted(let value) = self else { return nil }
        return value
    }
}

public enum ContractNegotiator {
    /// The host selects the highest mutually supported version for every family.
    public static func negotiate(
        host: ContractSet,
        peer: ContractSet,
        requiredFamilies: Set<ContractFamily> = Set(ContractFamily.allCases)
    ) -> ContractNegotiationResult {
        var selected: [ContractFamily: ContractVersion] = [:]
        for family in ContractFamily.allCases where requiredFamilies.contains(family) {
            guard let hostRange = host.ranges[family] else {
                return .rejected(.missingFamily(family))
            }
            guard let peerRange = peer.ranges[family] else {
                return .rejected(.missingFamily(family))
            }
            guard hostRange.isValid else {
                return .rejected(.malformedRange(family: family))
            }
            guard peerRange.isValid else {
                return .rejected(.malformedRange(family: family))
            }
            guard let overlap = hostRange.intersection(with: peerRange) else {
                return .rejected(.incompatibleRange(
                    family: family,
                    host: hostRange,
                    peer: peerRange
                ))
            }
            selected[family] = overlap.upperBound
        }
        return .accepted(NegotiatedContracts(versions: selected))
    }
}

public struct ArtifactDependency: Equatable, Codable, Sendable {
    public let identifier: String
    public let source: String
    public let sha256: String
    public let required: Bool

    public init(identifier: String, source: String, sha256: String, required: Bool = true) {
        self.identifier = identifier
        self.source = source
        self.sha256 = sha256
        self.required = required
    }
}

public struct ExtensionManifest: Equatable, Codable, Sendable {
    public let identifier: String
    public let displayName: String
    public let contracts: ContractSet
    public let dependencies: [ArtifactDependency]
    public let providesServices: [String]
    public let consumesServices: [String]

    enum CodingKeys: String, CodingKey {
        case identifier
        case displayName
        case contracts
        case dependencies
        case providesServices
        case snakeProvidesServices = "provides_services"
        case consumesServices
        case snakeConsumesServices = "consumes_services"
    }

    public init(
        identifier: String,
        displayName: String,
        contracts: ContractSet,
        dependencies: [ArtifactDependency] = [],
        providesServices: [String] = [],
        consumesServices: [String] = []
    ) {
        self.identifier = identifier
        self.displayName = displayName
        self.contracts = contracts
        self.dependencies = dependencies
        self.providesServices = providesServices
        self.consumesServices = consumesServices
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        identifier = try c.decode(String.self, forKey: .identifier)
        displayName = try c.decode(String.self, forKey: .displayName)
        contracts = try c.decode(ContractSet.self, forKey: .contracts)
        dependencies = try c.decodeIfPresent([ArtifactDependency].self, forKey: .dependencies) ?? []
        providesServices = try c.decodeIfPresent([String].self, forKey: .providesServices)
            ?? c.decodeIfPresent([String].self, forKey: .snakeProvidesServices)
            ?? []
        consumesServices = try c.decodeIfPresent([String].self, forKey: .consumesServices)
            ?? c.decodeIfPresent([String].self, forKey: .snakeConsumesServices)
            ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(identifier, forKey: .identifier)
        try c.encode(displayName, forKey: .displayName)
        try c.encode(contracts, forKey: .contracts)
        try c.encode(dependencies, forKey: .dependencies)
        if !providesServices.isEmpty {
            try c.encode(providesServices, forKey: .providesServices)
        }
        if !consumesServices.isEmpty {
            try c.encode(consumesServices, forKey: .consumesServices)
        }
    }

    public func validationIssues() -> [ManifestValidationIssue] {
        var issues: [ManifestValidationIssue] = []
        if identifier.isEmpty { issues.append(.emptyIdentifier) }
        if displayName.isEmpty { issues.append(.emptyDisplayName) }
        for family in ContractFamily.allCases {
            guard let range = contracts.ranges[family] else {
                issues.append(.missingContractFamily(family))
                continue
            }
            if !range.isValid { issues.append(.malformedContractRange(family)) }
        }
        var identifiers = Set<String>()
        for dependency in dependencies {
            if dependency.identifier.isEmpty || dependency.source.isEmpty || dependency.sha256.isEmpty {
                issues.append(.malformedDependency(dependency.identifier))
            }
            if !identifiers.insert(dependency.identifier).inserted {
                issues.append(.duplicateDependency(dependency.identifier))
            }
        }
        return issues
    }
}

public enum ManifestValidationIssue: Equatable, Sendable {
    case emptyIdentifier
    case emptyDisplayName
    case missingContractFamily(ContractFamily)
    case malformedContractRange(ContractFamily)
    case malformedDependency(String)
    case duplicateDependency(String)
}

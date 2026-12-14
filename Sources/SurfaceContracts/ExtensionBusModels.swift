import Foundation

/// Constants and validation rules for the capability-scoped Inter-Extension Bus.
public enum BusServiceValidation {
    public static let maxPayloadBytes: Int = 262_144
    public static let maxInvokeTimeoutMs: UInt64 = 30_000
    public static let defaultInvokeTimeoutMs: UInt64 = 10_000

    /// Validates a bus service identifier (`2..=64` chars, `[a-z0-9][a-z0-9._-]*`, no `..`).
    public static func isValidServiceId(_ id: String) -> Bool {
        let bytes = Array(id.utf8)
        guard bytes.count >= 2, bytes.count <= 64, !id.contains("..") else {
            return false
        }
        guard let first = bytes.first, isLowerAlphaNum(first) else {
            return false
        }
        return bytes.dropFirst().allSatisfy { b in
            isLowerAlphaNum(b) || b == 46 || b == 95 || b == 45
        }
    }

    private static func isLowerAlphaNum(_ byte: UInt8) -> Bool {
        (byte >= 97 && byte <= 122) || (byte >= 48 && byte <= 57)
    }
}

public enum BusErrorCode: String, Codable, Equatable, Hashable, Sendable {
    case unauthorized
    case notFound = "not_found"
    case payloadTooLarge = "payload_too_large"
    case rateLimited = "rate_limited"
    case timeout
    case invalidServiceId = "invalid_service_id"
    case peerDisconnected = "peer_disconnected"
}

public struct BusPeerInfo: Codable, Equatable, Sendable {
    public let extensionId: String
    public let providesServices: [String]
    public let consumesServices: [String]
    public let online: Bool

    enum CodingKeys: String, CodingKey {
        case extensionId = "extension_id"
        case camelExtensionId = "extensionId"
        case providesServices = "provides_services"
        case camelProvidesServices = "providesServices"
        case consumesServices = "consumes_services"
        case camelConsumesServices = "consumesServices"
        case online
    }

    public init(
        extensionId: String,
        providesServices: [String] = [],
        consumesServices: [String] = [],
        online: Bool
    ) {
        self.extensionId = extensionId
        self.providesServices = providesServices
        self.consumesServices = consumesServices
        self.online = online
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        extensionId = try c.decodeIfPresent(String.self, forKey: .extensionId)
            ?? c.decode(String.self, forKey: .camelExtensionId)
        providesServices = try c.decodeIfPresent([String].self, forKey: .providesServices)
            ?? c.decodeIfPresent([String].self, forKey: .camelProvidesServices)
            ?? []
        consumesServices = try c.decodeIfPresent([String].self, forKey: .consumesServices)
            ?? c.decodeIfPresent([String].self, forKey: .camelConsumesServices)
            ?? []
        online = try c.decodeIfPresent(Bool.self, forKey: .online) ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(extensionId, forKey: .extensionId)
        try c.encode(providesServices, forKey: .providesServices)
        try c.encode(consumesServices, forKey: .consumesServices)
        try c.encode(online, forKey: .online)
    }
}

public struct BusSubscribeRequest: Codable, Equatable, Sendable {
    public let service: String
    public let topic: String?

    public init(service: String, topic: String? = nil) {
        self.service = service
        self.topic = topic
    }
}

public struct BusPeerChangedEvent: Codable, Equatable, Sendable {
    public let extensionId: String
    public let online: Bool
    public let providesServices: [String]
    public let consumesServices: [String]

    enum CodingKeys: String, CodingKey {
        case extensionId = "extension_id"
        case camelExtensionId = "extensionId"
        case online
        case providesServices = "provides_services"
        case camelProvidesServices = "providesServices"
        case consumesServices = "consumes_services"
        case camelConsumesServices = "consumesServices"
    }

    public init(
        extensionId: String,
        online: Bool,
        providesServices: [String] = [],
        consumesServices: [String] = []
    ) {
        self.extensionId = extensionId
        self.online = online
        self.providesServices = providesServices
        self.consumesServices = consumesServices
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        extensionId = try c.decodeIfPresent(String.self, forKey: .extensionId)
            ?? c.decode(String.self, forKey: .camelExtensionId)
        online = try c.decodeIfPresent(Bool.self, forKey: .online) ?? false
        providesServices = try c.decodeIfPresent([String].self, forKey: .providesServices)
            ?? c.decodeIfPresent([String].self, forKey: .camelProvidesServices)
            ?? []
        consumesServices = try c.decodeIfPresent([String].self, forKey: .consumesServices)
            ?? c.decodeIfPresent([String].self, forKey: .camelConsumesServices)
            ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(extensionId, forKey: .extensionId)
        try c.encode(online, forKey: .online)
        try c.encode(providesServices, forKey: .providesServices)
        try c.encode(consumesServices, forKey: .consumesServices)
    }
}

/// Metadata-only snapshot of active Inter-Extension Bus state (never exposes payloads).
public struct BusInspectSnapshot: Codable, Equatable, Sendable {
    public let peerCount: Int
    public let subscriptionCount: Int
    public let pendingInvocationCount: Int
    public let routedMessages: UInt64
    public let routedInvocations: UInt64
    public let rejectedUnauthorized: UInt64
    public let rejectedRateLimited: UInt64
    public let rejectedOversized: UInt64
    public let timedOutInvocations: UInt64
    public let peers: [BusPeerInfo]

    public init(
        peerCount: Int,
        subscriptionCount: Int,
        pendingInvocationCount: Int,
        routedMessages: UInt64,
        routedInvocations: UInt64,
        rejectedUnauthorized: UInt64,
        rejectedRateLimited: UInt64,
        rejectedOversized: UInt64,
        timedOutInvocations: UInt64,
        peers: [BusPeerInfo]
    ) {
        self.peerCount = peerCount
        self.subscriptionCount = subscriptionCount
        self.pendingInvocationCount = pendingInvocationCount
        self.routedMessages = routedMessages
        self.routedInvocations = routedInvocations
        self.rejectedUnauthorized = rejectedUnauthorized
        self.rejectedRateLimited = rejectedRateLimited
        self.rejectedOversized = rejectedOversized
        self.timedOutInvocations = timedOutInvocations
        self.peers = peers
    }
}

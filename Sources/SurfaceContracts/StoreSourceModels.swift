import Foundation

public enum StoreSourceKind: String, Codable, Equatable, Sendable {
    case official
    case indie
    case enterprise
}

public enum StoreTrustMode: String, Codable, Equatable, Sendable {
    case operatorSigned
    case enterpriseTrusted
    case sha256Only
}

public struct StoreBrandingMetadata: Codable, Equatable, Sendable {
    public let storeName: String
    public let organizationName: String
    public let tagline: String
    public let logoUrl: String
    public let darkLogoUrl: String
    public let bannerUrl: String
    public let accentColorHex: String
    public let supportUrl: String
    public let repoUrl: String

    enum CodingKeys: String, CodingKey {
        case storeName, organizationName, tagline, logoUrl, darkLogoUrl, bannerUrl, accentColorHex, supportUrl, repoUrl
    }

    public init(
        storeName: String = "",
        organizationName: String = "",
        tagline: String = "",
        logoUrl: String = "",
        darkLogoUrl: String = "",
        bannerUrl: String = "",
        accentColorHex: String = "",
        supportUrl: String = "",
        repoUrl: String = ""
    ) {
        self.storeName = storeName
        self.organizationName = organizationName
        self.tagline = tagline
        self.logoUrl = logoUrl
        self.darkLogoUrl = darkLogoUrl
        self.bannerUrl = bannerUrl
        self.accentColorHex = accentColorHex
        self.supportUrl = supportUrl
        self.repoUrl = repoUrl
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        storeName = try c.decodeIfPresent(String.self, forKey: .storeName) ?? ""
        organizationName = try c.decodeIfPresent(String.self, forKey: .organizationName) ?? ""
        tagline = try c.decodeIfPresent(String.self, forKey: .tagline) ?? ""
        logoUrl = try c.decodeIfPresent(String.self, forKey: .logoUrl) ?? ""
        darkLogoUrl = try c.decodeIfPresent(String.self, forKey: .darkLogoUrl) ?? ""
        bannerUrl = try c.decodeIfPresent(String.self, forKey: .bannerUrl) ?? ""
        accentColorHex = try c.decodeIfPresent(String.self, forKey: .accentColorHex) ?? ""
        supportUrl = try c.decodeIfPresent(String.self, forKey: .supportUrl) ?? ""
        repoUrl = try c.decodeIfPresent(String.self, forKey: .repoUrl) ?? ""
    }
}

public struct StoreSourceRecord: Codable, Equatable, Identifiable, Sendable {
    public static let officialSourceID = "archipelago-official"

    public let id: String
    public let name: String
    public let indexUrl: String
    public let kind: StoreSourceKind
    public let trustMode: StoreTrustMode
    public var enabled: Bool
    public var lastRevision: UInt64
    public var lastSyncedAt: String?
    public var pinnedSigningKey: String?
    public var signingKeyId: String?
    public var authMode: String?
    public var oidcIssuerUrl: String?
    public var oidcClientId: String?
    public var branding: StoreBrandingMetadata?
    public var lockdownWhenUnreachable: Bool
    public var lockdownGraceSeconds: UInt32
    public var disablePublicStore: Bool
    public var disableCustomUserSources: Bool

    public init(
        id: String,
        name: String,
        indexUrl: String,
        kind: StoreSourceKind,
        trustMode: StoreTrustMode,
        enabled: Bool = true,
        lastRevision: UInt64 = 0,
        lastSyncedAt: String? = nil,
        pinnedSigningKey: String? = nil,
        signingKeyId: String? = nil,
        authMode: String? = nil,
        oidcIssuerUrl: String? = nil,
        oidcClientId: String? = nil,
        branding: StoreBrandingMetadata? = nil,
        lockdownWhenUnreachable: Bool = true,
        lockdownGraceSeconds: UInt32 = 60,
        disablePublicStore: Bool = false,
        disableCustomUserSources: Bool = false
    ) {
        self.id = id
        self.name = name
        self.indexUrl = indexUrl
        self.kind = kind
        self.trustMode = trustMode
        self.enabled = enabled
        self.lastRevision = lastRevision
        self.lastSyncedAt = lastSyncedAt
        self.pinnedSigningKey = pinnedSigningKey
        self.signingKeyId = signingKeyId
        self.authMode = authMode
        self.oidcIssuerUrl = oidcIssuerUrl
        self.oidcClientId = oidcClientId
        self.branding = branding
        self.lockdownWhenUnreachable = lockdownWhenUnreachable
        self.lockdownGraceSeconds = lockdownGraceSeconds
        self.disablePublicStore = disablePublicStore
        self.disableCustomUserSources = disableCustomUserSources
    }

    public static func officialDefault() -> StoreSourceRecord {
        StoreSourceRecord(
            id: officialSourceID,
            name: "Archipelago Official",
            indexUrl: "https://github.com/anuragdeshpande/homebrew-tap/releases/download/store-index/store-index.json",
            kind: .official,
            trustMode: .operatorSigned,
            signingKeyId: "op-key-1",
            lockdownWhenUnreachable: false,
            lockdownGraceSeconds: 0
        )
    }
}

/// Zero-secret `.archipelagostore` v2 bootstrap descriptor matching `archipelago-enterprise`.
public struct EnterpriseStoreBootstrapDescriptor: Codable, Equatable, Sendable {
    public static let currentSchemaVersion = 2

    public let schemaVersion: Int
    public let organizationName: String
    public let storeName: String
    public let serverUrl: String
    public let authMode: String
    public let oidcIssuerUrl: String
    public let oidcClientId: String
    public let signingKeyId: String
    public let ed25519PublicKeyHex: String
    public let ed25519PublicKeyBase64: String
    public let brandingPreview: StoreBrandingMetadata?
    public let signatureBase64: String

    public init(
        schemaVersion: Int = EnterpriseStoreBootstrapDescriptor.currentSchemaVersion,
        organizationName: String,
        storeName: String,
        serverUrl: String,
        authMode: String = "local",
        oidcIssuerUrl: String = "",
        oidcClientId: String = "",
        signingKeyId: String,
        ed25519PublicKeyHex: String,
        ed25519PublicKeyBase64: String,
        brandingPreview: StoreBrandingMetadata? = nil,
        signatureBase64: String
    ) {
        self.schemaVersion = schemaVersion
        self.organizationName = organizationName
        self.storeName = storeName
        self.serverUrl = serverUrl
        self.authMode = authMode
        self.oidcIssuerUrl = oidcIssuerUrl
        self.oidcClientId = oidcClientId
        self.signingKeyId = signingKeyId
        self.ed25519PublicKeyHex = ed25519PublicKeyHex
        self.ed25519PublicKeyBase64 = ed25519PublicKeyBase64
        self.brandingPreview = brandingPreview
        self.signatureBase64 = signatureBase64
    }

    public func canonicalPayload() -> String {
        [
            String(schemaVersion),
            organizationName,
            storeName,
            serverUrl,
            authMode,
            oidcIssuerUrl,
            oidcClientId,
            signingKeyId,
            ed25519PublicKeyHex,
            ed25519PublicKeyBase64,
        ].joined(separator: "|")
    }
}

public enum EnterpriseLockdownState: String, Codable, Equatable, Sendable {
    case connected
    case gracePeriod
    case locked
    case wiped
}

public struct EnterpriseApiInvokeRequest: Codable, Equatable, Sendable {
    public let requestId: String
    public let wrapperId: String
    public let method: String
    public let path: String
    public let body: String?

    public init(requestId: String, wrapperId: String, method: String, path: String, body: String? = nil) {
        self.requestId = requestId
        self.wrapperId = wrapperId
        self.method = method
        self.path = path
        self.body = body
    }
}

public struct EnterpriseApiInvokeResponse: Codable, Equatable, Sendable {
    public let requestId: String
    public let ok: Bool
    public let statusCode: Int
    public let body: String
    public let errorCode: String?
    public let errorMessage: String?

    public init(
        requestId: String,
        ok: Bool,
        statusCode: Int,
        body: String = "",
        errorCode: String? = nil,
        errorMessage: String? = nil
    ) {
        self.requestId = requestId
        self.ok = ok
        self.statusCode = statusCode
        self.body = body
        self.errorCode = errorCode
        self.errorMessage = errorMessage
    }
}

public enum StoreSourceValidation {
    public static func isOfficialReservedExtensionID(_ id: String) -> Bool {
        id.trimmingCharacters(in: .whitespacesAndNewlines).lowercased().hasPrefix("com.archipelago.")
    }

    public static func computeAddedCapabilities(granted: [String], candidate: [String]) -> [String] {
        let existing = Set(granted.map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }.filter { !$0.isEmpty })
        let added = candidate
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty && !existing.contains($0) }
        return Array(Set(added)).sorted()
    }

    public static func validateRemoteStoreURL(
        _ rawURL: String,
        kind: StoreSourceKind,
        allowEnterpriseLoopbackHTTP: Bool = false
    ) -> Bool {
        guard let components = URLComponents(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              let scheme = components.scheme?.lowercased(),
              let host = components.host?.lowercased(),
              !host.isEmpty,
              components.user == nil,
              components.password == nil else {
            return false
        }
        let isLoopback = host == "localhost" || host == "::1" || host.hasPrefix("127.")
        if scheme == "http" {
            return kind == .enterprise && allowEnterpriseLoopbackHTTP && isLoopback
        }
        guard scheme == "https" else { return false }
        if host == "metadata.google.internal" || host == "metadata.goog" || host == "100.100.100.200" || host == "0.0.0.0" {
            return false
        }
        if host.hasPrefix("169.254.") || host.hasPrefix("fe80:") {
            return false
        }
        if kind != .enterprise {
            if isLoopback || host.hasPrefix("10.") || host.hasPrefix("192.168.") || host.hasPrefix("fc") || host.hasPrefix("fd") {
                return false
            }
            if isRFC172Private(host) {
                return false
            }
        }
        return true
    }

    public static func parseStoreDeepLink(_ rawURL: String) -> String? {
        guard let components = URLComponents(string: rawURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              components.scheme?.lowercased() == "archipelago",
              components.host?.lowercased() == "store",
              components.path == "/add",
              let target = components.queryItems?.first(where: { $0.name == "url" })?.value,
              validateRemoteStoreURL(target, kind: .indie) else {
            return nil
        }
        return target
    }

    private static func isRFC172Private(_ host: String) -> Bool {
        let parts = host.split(separator: ".")
        guard parts.count == 4, parts[0] == "172", let second = Int(parts[1]) else { return false }
        return (16...31).contains(second)
    }
}

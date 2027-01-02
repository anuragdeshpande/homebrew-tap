import Foundation

public enum AccountProviderKind: String, Codable, Equatable, Sendable, CaseIterable {
    case github
    case gitlab
    case linkedin
    case google
    case microsoft

    public var displayName: String {
        switch self {
        case .github: return "GitHub"
        case .gitlab: return "GitLab"
        case .linkedin: return "LinkedIn"
        case .google: return "Google"
        case .microsoft: return "Microsoft"
        }
    }

    public var defaultHost: String {
        switch self {
        case .github: return "github.com"
        case .gitlab: return "gitlab.com"
        case .linkedin: return "linkedin.com"
        case .google: return "google.com"
        case .microsoft: return "microsoft.com"
        }
    }

    public var defaultBaseURL: String {
        switch self {
        case .github: return "https://api.github.com"
        case .gitlab: return "https://gitlab.com"
        case .linkedin: return "https://api.linkedin.com"
        case .google: return "https://www.googleapis.com"
        case .microsoft: return "https://graph.microsoft.com"
        }
    }

    public var cliBinaryName: String? {
        switch self {
        case .github: return "gh"
        case .gitlab: return "glab"
        case .linkedin, .google, .microsoft: return nil
        }
    }

    public var iconName: String {
        switch self {
        case .github: return "chevron.left.forwardslash.chevron.right"
        case .gitlab: return "arrow.triangle.branch"
        case .linkedin: return "person.crop.rectangle"
        case .google: return "envelope.badge"
        case .microsoft: return "building.2"
        }
    }

    /// Official `thesvg.org` brand slug bundled under `assets/Icons/brands/`.
    public var brandSlug: String? {
        switch self {
        case .github: return "github"
        case .gitlab: return "gitlab"
        case .linkedin: return "linkedin"
        case .google: return "google"
        case .microsoft: return "microsoft"
        }
    }
}

public enum AccountSecretBackendKind: String, Codable, Equatable, Sendable, CaseIterable {
    case osVault = "os_vault"
    case onePassword = "one_password"
    case customManager = "custom_manager"

    public var displayName: String {
        switch self {
        case .osVault: return "OS Keychain"
        case .onePassword: return "1Password"
        case .customManager: return "Password Manager"
        }
    }
}

public enum AccountCLILoginStatus: String, Codable, Equatable, Sendable {
    case notInstalled = "not_installed"
    case notApplied = "not_applied"
    case appliedAndVerified = "applied_and_verified"
    case verificationFailed = "verification_failed"

    public var displayLabel: String {
        switch self {
        case .notInstalled: return "Install & Login"
        case .notApplied: return "Login"
        case .appliedAndVerified: return "Logged in"
        case .verificationFailed: return "Retry Login"
        }
    }
}

/// Strictly non-secret account metadata exposed to UI, CLI, extensions, and mesh sync.
public struct HostAccountDescriptor: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let provider: AccountProviderKind
    public let host: String
    public let baseURL: String
    public let username: String
    public let displayLabel: String
    public let secretBackend: AccountSecretBackendKind
    /// Password-manager reference URI (e.g. `op://Vault/Item/token`) — NEVER a raw token.
    public let secretReference: String?
    public let originatingExtensionId: String?
    public let syncedFromDevice: String?
    public var cliStatus: AccountCLILoginStatus
    public var syncEnabled: Bool
    public let createdAt: String
    public var updatedAt: String

    public init(
        id: String,
        provider: AccountProviderKind,
        host: String,
        baseURL: String,
        username: String,
        displayLabel: String,
        secretBackend: AccountSecretBackendKind = .osVault,
        secretReference: String? = nil,
        originatingExtensionId: String? = nil,
        syncedFromDevice: String? = nil,
        cliStatus: AccountCLILoginStatus = .notApplied,
        syncEnabled: Bool = true,
        createdAt: String = ISO8601DateFormatter().string(from: Date()),
        updatedAt: String = ISO8601DateFormatter().string(from: Date())
    ) {
        self.id = id
        self.provider = provider
        self.host = host
        self.baseURL = baseURL
        self.username = username
        self.displayLabel = displayLabel
        self.secretBackend = secretBackend
        self.secretReference = secretReference
        self.originatingExtensionId = originatingExtensionId
        self.syncedFromDevice = syncedFromDevice
        self.cliStatus = cliStatus
        self.syncEnabled = syncEnabled
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        provider = try c.decode(AccountProviderKind.self, forKey: .provider)
        host = try c.decode(String.self, forKey: .host)
        baseURL = try c.decode(String.self, forKey: .baseURL)
        username = try c.decode(String.self, forKey: .username)
        displayLabel = try c.decode(String.self, forKey: .displayLabel)
        secretBackend = try c.decodeIfPresent(AccountSecretBackendKind.self, forKey: .secretBackend) ?? .osVault
        secretReference = try c.decodeIfPresent(String.self, forKey: .secretReference)
        originatingExtensionId = try c.decodeIfPresent(String.self, forKey: .originatingExtensionId)
        syncedFromDevice = try c.decodeIfPresent(String.self, forKey: .syncedFromDevice)
        cliStatus = try c.decodeIfPresent(AccountCLILoginStatus.self, forKey: .cliStatus) ?? .notApplied
        syncEnabled = try c.decodeIfPresent(Bool.self, forKey: .syncEnabled) ?? true
        createdAt = try c.decodeIfPresent(String.self, forKey: .createdAt) ?? ISO8601DateFormatter().string(from: Date())
        updatedAt = try c.decodeIfPresent(String.self, forKey: .updatedAt) ?? createdAt
    }

    public var hasValidSecretReference: Bool {
        if secretBackend == .onePassword {
            guard let ref = secretReference?.trimmingCharacters(in: .whitespacesAndNewlines) else { return false }
            return ref.hasPrefix("op://") && ref.count > 8
        }
        return true
    }

    /// Returns `true` for self-hosted / enterprise GitHub, GitLab, Google Workspace, or Microsoft Entra accounts.
    public var isEnterpriseHost: Bool {
        let normalized = host.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch provider {
        case .github:
            return !normalized.isEmpty && normalized != "github.com"
        case .gitlab:
            return !normalized.isEmpty && normalized != "gitlab.com"
        case .google:
            return !normalized.isEmpty && !["google.com", "gmail.com", "googlemail.com"].contains(normalized)
        case .microsoft:
            return !normalized.isEmpty && !["microsoft.com", "outlook.com", "live.com", "hotmail.com", "msn.com"].contains(normalized)
        case .linkedin:
            return false
        }
    }
}

public struct AccountAccessGrant: Codable, Equatable, Identifiable, Sendable {
    public var id: String { "\(extensionId)::\(accountId)" }
    public let extensionId: String
    public let accountId: String
    public let scopes: [String]
    public let grantedAt: String
    public var lastUsedAt: String?
    public let autoGrantedByOrigin: Bool

    public init(
        extensionId: String,
        accountId: String,
        scopes: [String] = ["read"],
        grantedAt: String = ISO8601DateFormatter().string(from: Date()),
        lastUsedAt: String? = nil,
        autoGrantedByOrigin: Bool = false
    ) {
        self.extensionId = extensionId
        self.accountId = accountId
        self.scopes = scopes
        self.grantedAt = grantedAt
        self.lastUsedAt = lastUsedAt
        self.autoGrantedByOrigin = autoGrantedByOrigin
    }
}

public struct AccountConsentRequest: Codable, Equatable, Identifiable, Sendable {
    public var id: String { requestId }
    public let requestId: String
    public let extensionId: String
    public let extensionName: String
    public let accountId: String
    public let scopes: [String]
    public let reason: String
    public let requestedAt: String

    public init(
        requestId: String = UUID().uuidString,
        extensionId: String,
        extensionName: String,
        accountId: String,
        scopes: [String] = ["read"],
        reason: String,
        requestedAt: String = ISO8601DateFormatter().string(from: Date())
    ) {
        self.requestId = requestId
        self.extensionId = extensionId
        self.extensionName = extensionName
        self.accountId = accountId
        self.scopes = scopes
        self.reason = reason
        self.requestedAt = requestedAt
    }
}

public struct BrokeredAccountAPIRequest: Codable, Equatable, Sendable {
    public let requestId: String
    public let accountId: String
    public let method: String
    public let path: String
    public let queryItems: [String: String]
    public let headers: [String: String]
    public let body: String?
    public let hostOverride: String?

    public init(
        requestId: String,
        accountId: String,
        method: String,
        path: String,
        queryItems: [String: String] = [:],
        headers: [String: String] = [:],
        body: String? = nil,
        hostOverride: String? = nil
    ) {
        self.requestId = requestId
        self.accountId = accountId
        self.method = method
        self.path = path
        self.queryItems = queryItems
        self.headers = headers
        self.body = body
        self.hostOverride = hostOverride
    }
}

public struct BrokeredAccountAPIResponse: Codable, Equatable, Sendable {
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
        body: String,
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

public struct AccountMeshSyncEnvelope: Codable, Equatable, Sendable {
    public static let channelName = "relay.mesh-sync.v1"

    public let schemaVersion: Int
    public let channel: String
    public let senderDeviceName: String
    public let accounts: [HostAccountDescriptor]
    public let requiresDualApprovalForSecrets: Bool

    public init(senderDeviceName: String, accounts: [HostAccountDescriptor]) {
        self.schemaVersion = 1
        self.channel = Self.channelName
        self.senderDeviceName = senderDeviceName
        self.accounts = accounts
        self.requiresDualApprovalForSecrets = accounts.contains { $0.secretBackend != .onePassword }
    }
}

public struct AccountActivityDay: Codable, Equatable, Sendable {
    public let date: String
    public let count: Int
    public let commits: Int?
    public let pullRequests: Int?
    public let issues: Int?
    public let reviews: Int?
    public let comments: Int?

    public init(
        date: String,
        count: Int,
        commits: Int? = nil,
        pullRequests: Int? = nil,
        issues: Int? = nil,
        reviews: Int? = nil,
        comments: Int? = nil
    ) {
        self.date = date
        self.count = count
        self.commits = commits
        self.pullRequests = pullRequests
        self.issues = issues
        self.reviews = reviews
        self.comments = comments
    }
}

public struct AccountActivityHeatmap: Codable, Equatable, Sendable {
    public let accountId: String
    public let totalContributions: Int
    public let days: [AccountActivityDay]
    public let fetchedAt: Date

    public init(accountId: String, totalContributions: Int, days: [AccountActivityDay], fetchedAt: Date = Date()) {
        self.accountId = accountId
        self.totalContributions = totalContributions
        self.days = days
        self.fetchedAt = fetchedAt
    }
}

public struct AccountTokenScopeInfo: Codable, Equatable, Identifiable, Sendable {
    public var id: String { scope }
    public let scope: String
    public let description: String

    public init(scope: String, description: String) {
        self.scope = scope
        self.description = description
    }
}

public struct StoredAccountBadgeItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let accentHex: String
    public let redacted: Bool
    public let earnedAt: String
    public let tier: String?
    public let count: Int?
    public let descriptionText: String?

    public init(
        id: String,
        title: String,
        subtitle: String,
        accentHex: String,
        redacted: Bool,
        earnedAt: String,
        tier: String? = nil,
        count: Int? = nil,
        descriptionText: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.accentHex = accentHex
        self.redacted = redacted
        self.earnedAt = earnedAt
        self.tier = tier
        self.count = count
        self.descriptionText = descriptionText
    }
}

/// Per-account badge line item nested inside the single parent OS Keychain entry.
public struct StoredAccountBadgesRecord: Codable, Equatable, Identifiable, Sendable {
    public var id: String { accountId }
    public let accountId: String
    public let provider: AccountProviderKind
    public let username: String
    public let privacyMode: String
    public let totalContributions: Int
    public let mergedCount: Int
    public let distinctRepoCount: Int
    public let analyzedAt: String
    public let badges: [StoredAccountBadgeItem]
    public let languages: [String]?
    public let firstCommitDate: String?
    public let isEnterprise: Bool?

    public init(
        accountId: String,
        provider: AccountProviderKind,
        username: String,
        privacyMode: String,
        totalContributions: Int,
        mergedCount: Int,
        distinctRepoCount: Int,
        analyzedAt: String = ISO8601DateFormatter().string(from: Date()),
        badges: [StoredAccountBadgeItem],
        languages: [String]? = nil,
        firstCommitDate: String? = nil,
        isEnterprise: Bool? = nil
    ) {
        self.accountId = accountId
        self.provider = provider
        self.username = username
        self.privacyMode = privacyMode
        self.totalContributions = totalContributions
        self.mergedCount = mergedCount
        self.distinctRepoCount = distinctRepoCount
        self.analyzedAt = analyzedAt
        self.badges = badges
        self.languages = languages
        self.firstCommitDate = firstCommitDate
        self.isEnterprise = isEnterprise
    }
}

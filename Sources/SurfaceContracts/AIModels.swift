import Foundation

/// Supported local OpenAI-compatible runtime kinds.
public enum LocalAIProviderKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case appleIntelligence = "apple_intelligence"
    case ollama
    case omlx
    case llamaCpp = "llama_cpp"
    case custom

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .appleIntelligence: return "Apple Intelligence (On-Device)"
        case .ollama: return "Ollama"
        case .omlx: return "oMLX"
        case .llamaCpp: return "llama.cpp"
        case .custom: return "Custom OpenAI-Compatible"
        }
    }

    public var defaultBaseURL: String {
        switch self {
        case .appleIntelligence: return "apple://foundation-models"
        case .ollama: return "http://127.0.0.1:11434/v1"
        case .omlx: return "http://127.0.0.1:8000/v1"
        case .llamaCpp: return "http://127.0.0.1:8080/v1"
        case .custom: return "http://127.0.0.1:8080/v1"
        }
    }

    public var iconName: String {
        switch self {
        case .appleIntelligence: return "apple.intelligence"
        case .ollama: return "cpu.fill"
        case .omlx: return "bolt.horizontal.fill"
        case .llamaCpp: return "terminal.fill"
        case .custom: return "server.rack"
        }
    }
}

/// Live load-lifecycle status for on-demand local AI runtimes (Parakeet, oMLX, custom).
public enum AIRuntimeLoadState: Equatable, Sendable {
    case idle
    case loading(status: String)
    case loaded
    case unloading
    case failed(message: String)

    public var label: String {
        switch self {
        case .idle: return "Unloaded"
        case .loading(let status): return status
        case .loaded: return "Loaded in memory"
        case .unloading: return "Unloading…"
        case .failed(let message): return message
        }
    }

    public var isTransitioning: Bool {
        switch self {
        case .loading, .unloading: return true
        default: return false
        }
    }
}

/// Configuration for a single local OpenAI-compatible AI endpoint (users may configure multiple).
public struct LocalAIProviderConfig: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var name: String
    public var kind: LocalAIProviderKind
    public var baseURL: String
    public var customBaseURLEnabled: Bool
    public var isEnabled: Bool
    public var defaultModel: String?
    public var discoveredModels: [String]
    public var isReachable: Bool
    public var lastError: String?

    public init(
        id: String = UUID().uuidString,
        name: String,
        kind: LocalAIProviderKind,
        baseURL: String? = nil,
        customBaseURLEnabled: Bool? = nil,
        isEnabled: Bool = true,
        defaultModel: String? = nil,
        discoveredModels: [String] = [],
        isReachable: Bool = false,
        lastError: String? = nil
    ) {
        let resolvedURL = baseURL ?? kind.defaultBaseURL
        self.id = id
        self.name = name
        self.kind = kind
        self.baseURL = resolvedURL
        self.customBaseURLEnabled = customBaseURLEnabled ?? (resolvedURL != kind.defaultBaseURL)
        self.isEnabled = isEnabled
        self.defaultModel = defaultModel
        self.discoveredModels = discoveredModels
        self.isReachable = isReachable
        self.lastError = lastError
    }

    private enum CodingKeys: String, CodingKey {
        case id, name, kind, baseURL, customBaseURLEnabled, isEnabled, defaultModel, discoveredModels, isReachable, lastError
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(LocalAIProviderKind.self, forKey: .kind)
        let baseURL = try c.decodeIfPresent(String.self, forKey: .baseURL) ?? kind.defaultBaseURL
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decode(String.self, forKey: .name)
        self.kind = kind
        self.baseURL = baseURL
        self.customBaseURLEnabled = try c.decodeIfPresent(Bool.self, forKey: .customBaseURLEnabled)
            ?? (baseURL != kind.defaultBaseURL)
        self.isEnabled = try c.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        self.defaultModel = try c.decodeIfPresent(String.self, forKey: .defaultModel)
        self.discoveredModels = try c.decodeIfPresent([String].self, forKey: .discoveredModels) ?? []
        self.isReachable = try c.decodeIfPresent(Bool.self, forKey: .isReachable) ?? false
        self.lastError = try c.decodeIfPresent(String.self, forKey: .lastError)
    }
}

/// Supported cloud AI providers authenticated via CLI login.
public enum CloudAIProviderKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case openai
    case claude
    case antigravity
    case openrouter
    case githubCopilot = "github_copilot"

    public var id: String { rawValue }

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        if raw == "gemini" {
            self = .antigravity
            return
        }
        guard let decoded = CloudAIProviderKind(rawValue: raw) else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unknown CloudAIProviderKind '\(raw)'"
            )
        }
        self = decoded
    }

    public var title: String {
        switch self {
        case .openai: return "OpenAI"
        case .claude: return "Claude"
        case .antigravity: return "Antigravity"
        case .openrouter: return "OpenRouter"
        case .githubCopilot: return "GitHub Copilot"
        }
    }

    public var cliCommandHint: String {
        switch self {
        case .openai: return "codex login"
        case .claude: return "claude login"
        case .antigravity: return "agy login"
        case .openrouter: return "openrouter login"
        case .githubCopilot: return "gh auth login"
        }
    }

    public var defaultBaseURL: String {
        switch self {
        case .openai: return "https://api.openai.com/v1"
        case .claude: return "https://api.anthropic.com/v1"
        case .antigravity: return "antigravity://cli"
        case .openrouter: return "https://openrouter.ai/api/v1"
        case .githubCopilot: return "copilot://acp"
        }
    }

    public var iconName: String {
        switch self {
        case .openai: return "brain.head.profile"
        case .claude: return "text.bubble.fill"
        case .antigravity: return "sparkles"
        case .openrouter: return "point.3.connected.trianglepath.dotted"
        case .githubCopilot: return "chevron.left.forwardslash.chevron.right"
        }
    }
}

public enum CloudAIAuthStatus: String, Codable, Equatable, Sendable {
    case notConfigured = "not_configured"
    case signedOut = "signed_out"
    case authenticated
    case error
}

/// Configuration & auth status for a cloud AI provider.
public struct CloudAIProviderConfig: Codable, Equatable, Identifiable, Sendable {
    public var id: String { provider.rawValue }
    public let provider: CloudAIProviderKind
    public var isAdded: Bool
    public var isEnabled: Bool
    public var authStatus: CloudAIAuthStatus
    public var accountLabel: String?
    public var baseURL: String
    public var customBaseURLEnabled: Bool
    public var defaultModel: String?
    public var availableModels: [String]
    public var lastError: String?

    public init(
        provider: CloudAIProviderKind,
        isAdded: Bool? = nil,
        isEnabled: Bool = false,
        authStatus: CloudAIAuthStatus = .notConfigured,
        accountLabel: String? = nil,
        baseURL: String? = nil,
        customBaseURLEnabled: Bool = false,
        defaultModel: String? = nil,
        availableModels: [String]? = nil,
        lastError: String? = nil
    ) {
        self.provider = provider
        self.isAdded = isAdded ?? (isEnabled || authStatus == .authenticated)
        self.isEnabled = isEnabled
        self.authStatus = authStatus
        self.accountLabel = accountLabel
        let resolvedURL = baseURL ?? provider.defaultBaseURL
        self.baseURL = resolvedURL
        self.customBaseURLEnabled = customBaseURLEnabled || (resolvedURL != provider.defaultBaseURL)
        self.defaultModel = defaultModel
        self.availableModels = availableModels ?? []
        self.lastError = lastError
    }

    private enum CodingKeys: String, CodingKey {
        case provider, isAdded, isEnabled, authStatus, accountLabel, baseURL, customBaseURLEnabled, defaultModel, availableModels, lastError
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let provider = try c.decode(CloudAIProviderKind.self, forKey: .provider)
        let isEnabled = try c.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? false
        let authStatus = try c.decodeIfPresent(CloudAIAuthStatus.self, forKey: .authStatus) ?? .notConfigured
        let rawURL = try c.decodeIfPresent(String.self, forKey: .baseURL)
        let legacyGeminiURL = "https://generativelanguage.googleapis.com/v1beta"
        let resolvedURL: String
        if provider == .antigravity && rawURL == legacyGeminiURL {
            resolvedURL = provider.defaultBaseURL
        } else {
            resolvedURL = rawURL ?? provider.defaultBaseURL
        }
        self.provider = provider
        self.isAdded = try c.decodeIfPresent(Bool.self, forKey: .isAdded) ?? (isEnabled || authStatus == .authenticated)
        self.isEnabled = isEnabled
        self.authStatus = authStatus
        self.accountLabel = try c.decodeIfPresent(String.self, forKey: .accountLabel)
        self.baseURL = resolvedURL
        self.customBaseURLEnabled = try c.decodeIfPresent(Bool.self, forKey: .customBaseURLEnabled)
            ?? (resolvedURL != provider.defaultBaseURL)
        let decodedModels = try c.decodeIfPresent([String].self, forKey: .availableModels) ?? []
        self.availableModels = authStatus == .authenticated ? decodedModels : []
        let decodedDefault = try c.decodeIfPresent(String.self, forKey: .defaultModel)
        self.defaultModel = authStatus == .authenticated ? decodedDefault : nil
        self.lastError = try c.decodeIfPresent(String.self, forKey: .lastError)
    }
}

/// Approval policy for a built-in AI feature or an extension declaring AI access.
public enum AIApprovalPolicy: String, CaseIterable, Codable, Sendable {
    case requireApproval = "require_approval"
    case alwaysAllow = "always_allow"

    public var title: String {
        switch self {
        case .requireApproval: return "Require Approval Per Request"
        case .alwaysAllow: return "Always Allow (Automatic)"
        }
    }
}

/// Per-caller (built-in or extension) AI access policy entry.
public struct AICallerPolicyEntry: Codable, Equatable, Identifiable, Sendable {
    public var id: String { callerId }
    public let callerId: String
    public var callerName: String
    public let isBuiltIn: Bool
    public var policy: AIApprovalPolicy

    public init(
        callerId: String,
        callerName: String,
        isBuiltIn: Bool,
        policy: AIApprovalPolicy = .requireApproval
    ) {
        self.callerId = callerId
        self.callerName = callerName
        self.isBuiltIn = isBuiltIn
        self.policy = policy
    }
}

public enum AIPendingRequestStatus: String, Codable, Equatable, Sendable {
    case pending
    case approved
    case denied
}

/// Queued AI inference or transcription request awaiting explicit user approval.
public struct AIPendingRequest: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let callerId: String
    public let callerName: String
    public let providerLabel: String
    public let model: String
    public let promptPreview: String
    public let createdAt: Date
    public var status: AIPendingRequestStatus

    public init(
        id: String = UUID().uuidString,
        callerId: String,
        callerName: String,
        providerLabel: String,
        model: String,
        promptPreview: String,
        createdAt: Date = Date(),
        status: AIPendingRequestStatus = .pending
    ) {
        self.id = id
        self.callerId = callerId
        self.callerName = callerName
        self.providerLabel = providerLabel
        self.model = model
        self.promptPreview = promptPreview
        self.createdAt = createdAt
        self.status = status
    }
}

/// Metered AI token & request counters for a single configured provider.
public struct AIProviderUsage: Codable, Equatable, Sendable {
    public var requests: Int
    public var promptTokens: Int
    public var completionTokens: Int

    public init(
        requests: Int = 0,
        promptTokens: Int = 0,
        completionTokens: Int = 0
    ) {
        self.requests = requests
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
    }
}

/// Metered AI usage counters across callers and providers.
public struct AIUsageSummary: Codable, Equatable, Sendable {
    public var totalRequests: Int
    public var totalPromptTokens: Int
    public var totalCompletionTokens: Int
    public var requestsByCaller: [String: Int]
    public var usageByProvider: [String: AIProviderUsage]

    public init(
        totalRequests: Int = 0,
        totalPromptTokens: Int = 0,
        totalCompletionTokens: Int = 0,
        requestsByCaller: [String: Int] = [:],
        usageByProvider: [String: AIProviderUsage] = [:]
    ) {
        self.totalRequests = totalRequests
        self.totalPromptTokens = totalPromptTokens
        self.totalCompletionTokens = totalCompletionTokens
        self.requestsByCaller = requestsByCaller
        self.usageByProvider = usageByProvider
    }

    private enum CodingKeys: String, CodingKey {
        case totalRequests, totalPromptTokens, totalCompletionTokens, requestsByCaller, usageByProvider
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.totalRequests = try c.decodeIfPresent(Int.self, forKey: .totalRequests) ?? 0
        self.totalPromptTokens = try c.decodeIfPresent(Int.self, forKey: .totalPromptTokens) ?? 0
        self.totalCompletionTokens = try c.decodeIfPresent(Int.self, forKey: .totalCompletionTokens) ?? 0
        self.requestsByCaller = try c.decodeIfPresent([String: Int].self, forKey: .requestsByCaller) ?? [:]
        self.usageByProvider = try c.decodeIfPresent([String: AIProviderUsage].self, forKey: .usageByProvider) ?? [:]
    }
}

/// Writing-tools style presets for selected-text AI rewriting.
public enum AIRewriteStyle: String, CaseIterable, Codable, Identifiable, Sendable {
    case rewrite
    case concise
    case friendly
    case professional

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .rewrite: return "Rewrite"
        case .concise: return "Concise"
        case .friendly: return "Friendly"
        case .professional: return "Professional"
        }
    }

    public var iconName: String {
        switch self {
        case .rewrite: return "sparkles"
        case .concise: return "arrow.down.right.and.arrow.up.left"
        case .friendly: return "face.smiling"
        case .professional: return "briefcase"
        }
    }

    public var systemInstructions: String {
        switch self {
        case .rewrite:
            return "Rewrite the provided text to improve clarity, grammar, and flow while preserving the original meaning. Return only the rewritten text."
        case .concise:
            return "Make the provided text more concise and direct without losing key information. Return only the rewritten text."
        case .friendly:
            return "Rewrite the provided text in a warm, friendly, and approachable tone. Return only the rewritten text."
        case .professional:
            return "Rewrite the provided text in a clear, polished, professional tone. Return only the rewritten text."
        }
    }
}

import Foundation

/// A password manager source tab inside an `ExtensionSDUICredentialPickerPayload`.
public struct ExtensionSDUICredentialSource: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let icon: String
    public let isAvailable: Bool
    public let statusText: String?

    enum CodingKeys: String, CodingKey {
        case id, name, icon
        case isAvailable = "is_available"
        case camelIsAvailable = "isAvailable"
        case statusText = "status_text"
        case camelStatusText = "statusText"
    }

    public init(
        id: String,
        name: String,
        icon: String,
        isAvailable: Bool = true,
        statusText: String? = nil
    ) {
        self.id = id
        self.name = name
        self.icon = icon
        self.isAvailable = isAvailable
        self.statusText = statusText
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? id
        icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? "key.fill"
        isAvailable = try c.decodeIfPresent(Bool.self, forKey: .isAvailable)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsAvailable)
            ?? true
        statusText = try c.decodeIfPresent(String.self, forKey: .statusText)
            ?? c.decodeIfPresent(String.self, forKey: .camelStatusText)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(icon, forKey: .icon)
        try c.encode(isAvailable, forKey: .isAvailable)
        try c.encodeIfPresent(statusText, forKey: .statusText)
    }
}

/// Metadata-only entry listed inside `.credentialPicker`; never persists or carries raw secrets.
public struct ExtensionSDUICredentialItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let sourceId: String
    public let title: String
    public let subtitle: String?
    public let vault: String?
    public let username: String?
    public let referenceUri: String
    public let detailLines: [String]

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, vault, username
        case sourceId = "source_id", camelSourceId = "sourceId"
        case referenceUri = "reference_uri", camelReferenceUri = "referenceUri"
        case detailLines = "detail_lines", camelDetailLines = "detailLines"
    }

    public init(
        id: String,
        sourceId: String,
        title: String,
        subtitle: String? = nil,
        vault: String? = nil,
        username: String? = nil,
        referenceUri: String,
        detailLines: [String] = []
    ) {
        self.id = id
        self.sourceId = sourceId
        self.title = title
        self.subtitle = subtitle
        self.vault = vault
        self.username = username
        self.referenceUri = referenceUri
        self.detailLines = detailLines
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        sourceId = try c.decodeIfPresent(String.self, forKey: .sourceId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSourceId)
            ?? ""
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? id
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        vault = try c.decodeIfPresent(String.self, forKey: .vault)
        username = try c.decodeIfPresent(String.self, forKey: .username)
        referenceUri = try c.decodeIfPresent(String.self, forKey: .referenceUri)
            ?? c.decodeIfPresent(String.self, forKey: .camelReferenceUri)
            ?? ""
        detailLines = try c.decodeIfPresent([String].self, forKey: .detailLines)
            ?? c.decodeIfPresent([String].self, forKey: .camelDetailLines)
            ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(sourceId, forKey: .sourceId)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(vault, forKey: .vault)
        try c.encodeIfPresent(username, forKey: .username)
        try c.encode(referenceUri, forKey: .referenceUri)
        if !detailLines.isEmpty {
            try c.encode(detailLines, forKey: .detailLines)
        }
    }
}

/// Declarative multi-source searchable credential picker with transient hover preview support.
public struct ExtensionSDUICredentialPickerPayload: Codable, Equatable, Sendable {
    public let label: String
    public let subtitle: String?
    public let placeholder: String?
    public let selectedId: String?
    public let activeSourceId: String
    public let sources: [ExtensionSDUICredentialSource]
    public let items: [ExtensionSDUICredentialItem]
    public let selectActionId: String
    public let sourceChangeActionId: String?
    public let refreshActionId: String?
    public let previewRequestActionId: String?
    public let isLoading: Bool

    enum CodingKeys: String, CodingKey {
        case label, subtitle, placeholder, sources, items
        case selectedId = "selected_id", camelSelectedId = "selectedId"
        case activeSourceId = "active_source_id", camelActiveSourceId = "activeSourceId"
        case selectActionId = "select_action_id", camelSelectActionId = "selectActionId"
        case sourceChangeActionId = "source_change_action_id", camelSourceChangeActionId = "sourceChangeActionId"
        case refreshActionId = "refresh_action_id", camelRefreshActionId = "refreshActionId"
        case previewRequestActionId = "preview_request_action_id", camelPreviewRequestActionId = "previewRequestActionId"
        case isLoading = "is_loading", camelIsLoading = "isLoading"
    }

    public init(
        label: String,
        subtitle: String? = nil,
        placeholder: String? = nil,
        selectedId: String? = nil,
        activeSourceId: String,
        sources: [ExtensionSDUICredentialSource],
        items: [ExtensionSDUICredentialItem],
        selectActionId: String,
        sourceChangeActionId: String? = nil,
        refreshActionId: String? = nil,
        previewRequestActionId: String? = nil,
        isLoading: Bool = false
    ) {
        self.label = label
        self.subtitle = subtitle
        self.placeholder = placeholder
        self.selectedId = selectedId
        self.activeSourceId = activeSourceId
        self.sources = sources
        self.items = items
        self.selectActionId = selectActionId
        self.sourceChangeActionId = sourceChangeActionId
        self.refreshActionId = refreshActionId
        self.previewRequestActionId = previewRequestActionId
        self.isLoading = isLoading
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        label = try c.decodeIfPresent(String.self, forKey: .label) ?? "Password"
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        placeholder = try c.decodeIfPresent(String.self, forKey: .placeholder)
        selectedId = try c.decodeIfPresent(String.self, forKey: .selectedId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSelectedId)
        sources = try c.decodeIfPresent([ExtensionSDUICredentialSource].self, forKey: .sources) ?? []
        activeSourceId = try c.decodeIfPresent(String.self, forKey: .activeSourceId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActiveSourceId)
            ?? sources.first?.id
            ?? ""
        items = try c.decodeIfPresent([ExtensionSDUICredentialItem].self, forKey: .items) ?? []
        selectActionId = try c.decodeIfPresent(String.self, forKey: .selectActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSelectActionId)
            ?? "select_credential"
        sourceChangeActionId = try c.decodeIfPresent(String.self, forKey: .sourceChangeActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSourceChangeActionId)
        refreshActionId = try c.decodeIfPresent(String.self, forKey: .refreshActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRefreshActionId)
        previewRequestActionId = try c.decodeIfPresent(String.self, forKey: .previewRequestActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelPreviewRequestActionId)
        isLoading = try c.decodeIfPresent(Bool.self, forKey: .isLoading)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsLoading)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(label, forKey: .label)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(placeholder, forKey: .placeholder)
        try c.encodeIfPresent(selectedId, forKey: .selectedId)
        try c.encode(activeSourceId, forKey: .activeSourceId)
        try c.encode(sources, forKey: .sources)
        try c.encode(items, forKey: .items)
        try c.encode(selectActionId, forKey: .selectActionId)
        try c.encodeIfPresent(sourceChangeActionId, forKey: .sourceChangeActionId)
        try c.encodeIfPresent(refreshActionId, forKey: .refreshActionId)
        try c.encodeIfPresent(previewRequestActionId, forKey: .previewRequestActionId)
        if isLoading {
            try c.encode(isLoading, forKey: .isLoading)
        }
    }
}

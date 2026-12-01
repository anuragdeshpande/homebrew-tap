import Foundation

/// Single file or directory item displayed inside `ExtensionSDUINode.fileBrowser`.
public struct ExtensionSDUIFileBrowserItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let path: String
    public let isDirectory: Bool
    public let sizeBytes: Int64
    public let kind: String?
    public let actionId: String
    public let copyActionId: String?
    public let moveActionId: String?
    public let copyTooltip: String?
    public let moveTooltip: String?

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case path
        case isDirectory = "is_directory"
        case camelIsDirectory = "isDirectory"
        case sizeBytes = "size_bytes"
        case camelSizeBytes = "sizeBytes"
        case kind
        case actionId = "action_id"
        case camelActionId = "actionId"
        case copyActionId = "copy_action_id"
        case camelCopyActionId = "copyActionId"
        case moveActionId = "move_action_id"
        case camelMoveActionId = "moveActionId"
        case copyTooltip = "copy_tooltip"
        case camelCopyTooltip = "copyTooltip"
        case moveTooltip = "move_tooltip"
        case camelMoveTooltip = "moveTooltip"
    }

    public init(
        id: String,
        name: String,
        path: String,
        isDirectory: Bool,
        sizeBytes: Int64 = 0,
        kind: String? = nil,
        actionId: String,
        copyActionId: String? = nil,
        moveActionId: String? = nil,
        copyTooltip: String? = nil,
        moveTooltip: String? = nil
    ) {
        self.id = id
        self.name = name
        self.path = path
        self.isDirectory = isDirectory
        self.sizeBytes = sizeBytes
        self.kind = kind
        self.actionId = actionId
        self.copyActionId = copyActionId
        self.moveActionId = moveActionId
        self.copyTooltip = copyTooltip
        self.moveTooltip = moveTooltip
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        path = try c.decodeIfPresent(String.self, forKey: .path) ?? name
        isDirectory = try c.decodeIfPresent(Bool.self, forKey: .isDirectory)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsDirectory)
            ?? false
        sizeBytes = try c.decodeIfPresent(Int64.self, forKey: .sizeBytes)
            ?? c.decodeIfPresent(Int64.self, forKey: .camelSizeBytes)
            ?? 0
        kind = try c.decodeIfPresent(String.self, forKey: .kind)
        actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
            ?? id
        copyActionId = try c.decodeIfPresent(String.self, forKey: .copyActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelCopyActionId)
        moveActionId = try c.decodeIfPresent(String.self, forKey: .moveActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelMoveActionId)
        copyTooltip = try c.decodeIfPresent(String.self, forKey: .copyTooltip)
            ?? c.decodeIfPresent(String.self, forKey: .camelCopyTooltip)
        moveTooltip = try c.decodeIfPresent(String.self, forKey: .moveTooltip)
            ?? c.decodeIfPresent(String.self, forKey: .camelMoveTooltip)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(path, forKey: .path)
        try c.encode(isDirectory, forKey: .isDirectory)
        try c.encode(sizeBytes, forKey: .sizeBytes)
        try c.encodeIfPresent(kind, forKey: .kind)
        try c.encode(actionId, forKey: .actionId)
        try c.encodeIfPresent(copyActionId, forKey: .copyActionId)
        try c.encodeIfPresent(moveActionId, forKey: .moveActionId)
        try c.encodeIfPresent(copyTooltip, forKey: .copyTooltip)
        try c.encodeIfPresent(moveTooltip, forKey: .moveTooltip)
    }
}

/// Independent swipeable pane inside a dual-pane `ExtensionSDUINode.fileBrowser`.
public struct ExtensionSDUIFileBrowserPane: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let icon: String?
    public let currentPath: String
    public let rootLabel: String
    public let canGoBack: Bool
    public let backActionId: String?
    public let refreshActionId: String?
    public let isLoading: Bool
    public let errorMessage: String?
    public let emptyMessage: String?
    public let entries: [ExtensionSDUIFileBrowserItem]

    enum CodingKeys: String, CodingKey {
        case id, title, icon, entries
        case currentPath = "current_path"
        case camelCurrentPath = "currentPath"
        case rootLabel = "root_label"
        case camelRootLabel = "rootLabel"
        case canGoBack = "can_go_back"
        case camelCanGoBack = "canGoBack"
        case backActionId = "back_action_id"
        case camelBackActionId = "backActionId"
        case refreshActionId = "refresh_action_id"
        case camelRefreshActionId = "refreshActionId"
        case isLoading = "is_loading"
        case camelIsLoading = "isLoading"
        case errorMessage = "error_message"
        case camelErrorMessage = "errorMessage"
        case emptyMessage = "empty_message"
        case camelEmptyMessage = "emptyMessage"
    }

    public init(
        id: String,
        title: String,
        icon: String? = nil,
        currentPath: String,
        rootLabel: String,
        canGoBack: Bool,
        backActionId: String? = nil,
        refreshActionId: String? = nil,
        isLoading: Bool = false,
        errorMessage: String? = nil,
        emptyMessage: String? = nil,
        entries: [ExtensionSDUIFileBrowserItem]
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.currentPath = currentPath
        self.rootLabel = rootLabel
        self.canGoBack = canGoBack
        self.backActionId = backActionId
        self.refreshActionId = refreshActionId
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.emptyMessage = emptyMessage
        self.entries = entries
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? id.capitalized
        icon = try c.decodeIfPresent(String.self, forKey: .icon)
        currentPath = try c.decodeIfPresent(String.self, forKey: .currentPath)
            ?? c.decodeIfPresent(String.self, forKey: .camelCurrentPath)
            ?? "/"
        rootLabel = try c.decodeIfPresent(String.self, forKey: .rootLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelRootLabel)
            ?? title
        canGoBack = try c.decodeIfPresent(Bool.self, forKey: .canGoBack)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanGoBack)
            ?? (currentPath != "/")
        backActionId = try c.decodeIfPresent(String.self, forKey: .backActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelBackActionId)
        refreshActionId = try c.decodeIfPresent(String.self, forKey: .refreshActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRefreshActionId)
        isLoading = try c.decodeIfPresent(Bool.self, forKey: .isLoading)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsLoading)
            ?? false
        errorMessage = try c.decodeIfPresent(String.self, forKey: .errorMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelErrorMessage)
        emptyMessage = try c.decodeIfPresent(String.self, forKey: .emptyMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelEmptyMessage)
        entries = try c.decodeIfPresent([ExtensionSDUIFileBrowserItem].self, forKey: .entries) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encode(currentPath, forKey: .currentPath)
        try c.encode(rootLabel, forKey: .rootLabel)
        try c.encode(canGoBack, forKey: .canGoBack)
        try c.encodeIfPresent(backActionId, forKey: .backActionId)
        try c.encodeIfPresent(refreshActionId, forKey: .refreshActionId)
        try c.encode(isLoading, forKey: .isLoading)
        try c.encodeIfPresent(errorMessage, forKey: .errorMessage)
        try c.encodeIfPresent(emptyMessage, forKey: .emptyMessage)
        try c.encode(entries, forKey: .entries)
    }
}

/// Finder-style directory browser payload for `ExtensionSDUINode.fileBrowser`.
public struct ExtensionSDUIFileBrowserPayload: Codable, Equatable, Sendable {
    public let currentPath: String
    public let rootLabel: String
    public let canGoBack: Bool
    public let backActionId: String?
    public let refreshActionId: String?
    public let isLoading: Bool
    public let errorMessage: String?
    public let emptyMessage: String?
    public let defaultViewMode: String
    public let defaultColumns: Int
    public let entries: [ExtensionSDUIFileBrowserItem]
    public let panes: [ExtensionSDUIFileBrowserPane]?

    public var resolvedPanes: [ExtensionSDUIFileBrowserPane] {
        if let panes, !panes.isEmpty {
            return panes
        }
        return [
            ExtensionSDUIFileBrowserPane(
                id: "primary",
                title: rootLabel,
                icon: "folder",
                currentPath: currentPath,
                rootLabel: rootLabel,
                canGoBack: canGoBack,
                backActionId: backActionId,
                refreshActionId: refreshActionId,
                isLoading: isLoading,
                errorMessage: errorMessage,
                emptyMessage: emptyMessage,
                entries: entries
            )
        ]
    }

    enum CodingKeys: String, CodingKey {
        case currentPath = "current_path"
        case camelCurrentPath = "currentPath"
        case rootLabel = "root_label"
        case camelRootLabel = "rootLabel"
        case canGoBack = "can_go_back"
        case camelCanGoBack = "canGoBack"
        case backActionId = "back_action_id"
        case camelBackActionId = "backActionId"
        case refreshActionId = "refresh_action_id"
        case camelRefreshActionId = "refreshActionId"
        case isLoading = "is_loading"
        case camelIsLoading = "isLoading"
        case errorMessage = "error_message"
        case camelErrorMessage = "errorMessage"
        case emptyMessage = "empty_message"
        case camelEmptyMessage = "emptyMessage"
        case defaultViewMode = "default_view_mode"
        case camelDefaultViewMode = "defaultViewMode"
        case defaultColumns = "default_columns"
        case camelDefaultColumns = "defaultColumns"
        case entries
        case panes
    }

    public init(
        currentPath: String,
        rootLabel: String = "Files",
        canGoBack: Bool,
        backActionId: String? = nil,
        refreshActionId: String? = nil,
        isLoading: Bool = false,
        errorMessage: String? = nil,
        emptyMessage: String? = nil,
        defaultViewMode: String = "list",
        defaultColumns: Int = 3,
        entries: [ExtensionSDUIFileBrowserItem],
        panes: [ExtensionSDUIFileBrowserPane]? = nil
    ) {
        self.currentPath = currentPath
        self.rootLabel = rootLabel
        self.canGoBack = canGoBack
        self.backActionId = backActionId
        self.refreshActionId = refreshActionId
        self.isLoading = isLoading
        self.errorMessage = errorMessage
        self.emptyMessage = emptyMessage
        self.defaultViewMode = defaultViewMode
        self.defaultColumns = max(2, min(5, defaultColumns))
        self.entries = entries
        self.panes = panes
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        currentPath = try c.decodeIfPresent(String.self, forKey: .currentPath)
            ?? c.decodeIfPresent(String.self, forKey: .camelCurrentPath)
            ?? "/"
        rootLabel = try c.decodeIfPresent(String.self, forKey: .rootLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelRootLabel)
            ?? "Files"
        canGoBack = try c.decodeIfPresent(Bool.self, forKey: .canGoBack)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanGoBack)
            ?? (currentPath != "/")
        backActionId = try c.decodeIfPresent(String.self, forKey: .backActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelBackActionId)
        refreshActionId = try c.decodeIfPresent(String.self, forKey: .refreshActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRefreshActionId)
        isLoading = try c.decodeIfPresent(Bool.self, forKey: .isLoading)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsLoading)
            ?? false
        errorMessage = try c.decodeIfPresent(String.self, forKey: .errorMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelErrorMessage)
        emptyMessage = try c.decodeIfPresent(String.self, forKey: .emptyMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelEmptyMessage)
        defaultViewMode = try c.decodeIfPresent(String.self, forKey: .defaultViewMode)
            ?? c.decodeIfPresent(String.self, forKey: .camelDefaultViewMode)
            ?? "list"
        let cols = try c.decodeIfPresent(Int.self, forKey: .defaultColumns)
            ?? c.decodeIfPresent(Int.self, forKey: .camelDefaultColumns)
            ?? 3
        defaultColumns = max(2, min(5, cols))
        entries = try c.decodeIfPresent([ExtensionSDUIFileBrowserItem].self, forKey: .entries) ?? []
        panes = try c.decodeIfPresent([ExtensionSDUIFileBrowserPane].self, forKey: .panes)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(currentPath, forKey: .currentPath)
        try c.encode(rootLabel, forKey: .rootLabel)
        try c.encode(canGoBack, forKey: .canGoBack)
        try c.encodeIfPresent(backActionId, forKey: .backActionId)
        try c.encodeIfPresent(refreshActionId, forKey: .refreshActionId)
        try c.encode(isLoading, forKey: .isLoading)
        try c.encodeIfPresent(errorMessage, forKey: .errorMessage)
        try c.encodeIfPresent(emptyMessage, forKey: .emptyMessage)
        try c.encode(defaultViewMode, forKey: .defaultViewMode)
        try c.encode(defaultColumns, forKey: .defaultColumns)
        try c.encode(entries, forKey: .entries)
        try c.encodeIfPresent(panes, forKey: .panes)
    }
}

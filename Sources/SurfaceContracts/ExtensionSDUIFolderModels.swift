import Foundation

/// Miniature cell displayed inside `mini_icon_grid` (e.g. a 3×3 folder squircle at rest).
public struct ExtensionSDUIMiniIconCell: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let icon: ExtensionSDUIImageSource?
    public let nestedIcons: [ExtensionSDUIImageSource]?
    public let tintHex: String?

    enum CodingKeys: String, CodingKey {
        case id
        case icon
        case nestedIcons = "nested_icons"
        case camelNestedIcons = "nestedIcons"
        case tintHex = "tint_hex"
        case camelTintHex = "tintHex"
    }

    public init(
        id: String,
        icon: ExtensionSDUIImageSource? = nil,
        nestedIcons: [ExtensionSDUIImageSource]? = nil,
        tintHex: String? = nil
    ) {
        self.id = id
        self.icon = icon
        self.nestedIcons = nestedIcons
        self.tintHex = tintHex
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.icon = try c.decodeIfPresent(ExtensionSDUIImageSource.self, forKey: .icon)
        self.nestedIcons = try c.decodeIfPresent([ExtensionSDUIImageSource].self, forKey: .nestedIcons)
            ?? c.decodeIfPresent([ExtensionSDUIImageSource].self, forKey: .camelNestedIcons)
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(nestedIcons, forKey: .nestedIcons)
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
    }
}

/// Payload for `mini_icon_grid`: compact iOS-style miniature grid tile inside a Dock Widget squircle.
public struct ExtensionSDUIMiniIconGridPayload: Codable, Equatable, Sendable {
    public let columns: Int
    public let cells: [ExtensionSDUIMiniIconCell]
    public let tintHex: String?
    public let emptySymbol: String?
    public let badgeCount: Int?

    enum CodingKeys: String, CodingKey {
        case columns
        case cells
        case tintHex = "tint_hex"
        case camelTintHex = "tintHex"
        case emptySymbol = "empty_symbol"
        case camelEmptySymbol = "emptySymbol"
        case badgeCount = "badge_count"
        case camelBadgeCount = "badgeCount"
    }

    public init(
        columns: Int = 3,
        cells: [ExtensionSDUIMiniIconCell],
        tintHex: String? = nil,
        emptySymbol: String? = "folder",
        badgeCount: Int? = nil
    ) {
        self.columns = max(2, min(4, columns))
        self.cells = cells
        self.tintHex = tintHex
        self.emptySymbol = emptySymbol
        self.badgeCount = badgeCount
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let rawCols = try c.decodeIfPresent(Int.self, forKey: .columns) ?? 3
        self.columns = max(2, min(4, rawCols))
        self.cells = try c.decodeIfPresent([ExtensionSDUIMiniIconCell].self, forKey: .cells) ?? []
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
        self.emptySymbol = try c.decodeIfPresent(String.self, forKey: .emptySymbol)
            ?? c.decodeIfPresent(String.self, forKey: .camelEmptySymbol)
            ?? "folder"
        self.badgeCount = try c.decodeIfPresent(Int.self, forKey: .badgeCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelBadgeCount)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(columns, forKey: .columns)
        try c.encode(cells, forKey: .cells)
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
        try c.encodeIfPresent(emptySymbol, forKey: .emptySymbol)
        try c.encodeIfPresent(badgeCount, forKey: .badgeCount)
    }
}

/// Item displayed inside an expanded `folder_grid`.
public struct ExtensionSDUIFolderGridItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let kind: String
    public let path: String?
    public let icon: ExtensionSDUIImageSource?
    public let miniIcons: [ExtensionSDUIImageSource]?
    public let tintHex: String?
    public let isMissing: Bool
    public let contextActions: [ExtensionSDUIButtonItem]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case kind
        case path
        case icon
        case miniIcons = "mini_icons"
        case camelMiniIcons = "miniIcons"
        case tintHex = "tint_hex"
        case camelTintHex = "tintHex"
        case isMissing = "is_missing"
        case camelIsMissing = "isMissing"
        case contextActions = "context_actions"
        case camelContextActions = "contextActions"
    }

    public init(
        id: String,
        title: String,
        kind: String,
        path: String? = nil,
        icon: ExtensionSDUIImageSource? = nil,
        miniIcons: [ExtensionSDUIImageSource]? = nil,
        tintHex: String? = nil,
        isMissing: Bool = false,
        contextActions: [ExtensionSDUIButtonItem] = []
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.path = path
        self.icon = icon
        self.miniIcons = miniIcons
        self.tintHex = tintHex
        self.isMissing = isMissing
        self.contextActions = contextActions
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decode(String.self, forKey: .title)
        self.kind = try c.decode(String.self, forKey: .kind)
        self.path = try c.decodeIfPresent(String.self, forKey: .path)
        self.icon = try c.decodeIfPresent(ExtensionSDUIImageSource.self, forKey: .icon)
        self.miniIcons = try c.decodeIfPresent([ExtensionSDUIImageSource].self, forKey: .miniIcons)
            ?? c.decodeIfPresent([ExtensionSDUIImageSource].self, forKey: .camelMiniIcons)
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
        self.isMissing = try c.decodeIfPresent(Bool.self, forKey: .isMissing)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsMissing)
            ?? false
        self.contextActions = try c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .contextActions)
            ?? c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .camelContextActions)
            ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(kind, forKey: .kind)
        try c.encodeIfPresent(path, forKey: .path)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(miniIcons, forKey: .miniIcons)
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
        if isMissing {
            try c.encode(isMissing, forKey: .isMissing)
        }
        if !contextActions.isEmpty {
            try c.encode(contextActions, forKey: .contextActions)
        }
    }
}

/// Breadcrumb entry shown in the header of a nested `folder_grid`.
public struct ExtensionSDUIFolderBreadcrumb: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let isRealFolder: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case isRealFolder = "is_real_folder"
        case camelIsRealFolder = "isRealFolder"
    }

    public init(id: String, title: String, isRealFolder: Bool = false) {
        self.id = id
        self.title = title
        self.isRealFolder = isRealFolder
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decode(String.self, forKey: .title)
        self.isRealFolder = try c.decodeIfPresent(Bool.self, forKey: .isRealFolder)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsRealFolder)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        if isRealFolder {
            try c.encode(isRealFolder, forKey: .isRealFolder)
        }
    }
}

/// Payload for `folder_grid`: interactive iOS-style Liquid Glass folder popover with
/// inline rename, nested virtual + real folder navigation, paging, and drag-and-drop.
public struct ExtensionSDUIFolderGridPayload: Codable, Equatable, Sendable {
    public let widgetId: String
    public let folderId: String
    public let title: String
    public let isTitleEditable: Bool
    public let renameActionId: String
    public let canGoBack: Bool
    public let backActionId: String
    public let breadcrumbs: [ExtensionSDUIFolderBreadcrumb]
    public let columns: Int
    public let tintHex: String?
    public let isRealFolder: Bool
    public let realFolderPath: String?
    public let items: [ExtensionSDUIFolderGridItem]
    public let addActions: [ExtensionSDUIButtonItem]
    public let emptyTitle: String?
    public let emptySubtitle: String?

    enum CodingKeys: String, CodingKey {
        case widgetId = "widget_id", camelWidgetId = "widgetId"
        case folderId = "folder_id", camelFolderId = "folderId"
        case title
        case isTitleEditable = "is_title_editable", camelIsTitleEditable = "isTitleEditable"
        case renameActionId = "rename_action_id", camelRenameActionId = "renameActionId"
        case canGoBack = "can_go_back", camelCanGoBack = "canGoBack"
        case backActionId = "back_action_id", camelBackActionId = "backActionId"
        case breadcrumbs
        case columns
        case tintHex = "tint_hex", camelTintHex = "tintHex"
        case isRealFolder = "is_real_folder", camelIsRealFolder = "isRealFolder"
        case realFolderPath = "real_folder_path", camelRealFolderPath = "realFolderPath"
        case items
        case addActions = "add_actions", camelAddActions = "addActions"
        case emptyTitle = "empty_title", camelEmptyTitle = "emptyTitle"
        case emptySubtitle = "empty_subtitle", camelEmptySubtitle = "emptySubtitle"
    }

    public init(
        widgetId: String,
        folderId: String,
        title: String,
        isTitleEditable: Bool = true,
        renameActionId: String,
        canGoBack: Bool = false,
        backActionId: String = "nav_back",
        breadcrumbs: [ExtensionSDUIFolderBreadcrumb] = [],
        columns: Int = 3,
        tintHex: String? = nil,
        isRealFolder: Bool = false,
        realFolderPath: String? = nil,
        items: [ExtensionSDUIFolderGridItem] = [],
        addActions: [ExtensionSDUIButtonItem] = [],
        emptyTitle: String? = nil,
        emptySubtitle: String? = nil
    ) {
        self.widgetId = widgetId
        self.folderId = folderId
        self.title = title
        self.isTitleEditable = isTitleEditable
        self.renameActionId = renameActionId
        self.canGoBack = canGoBack
        self.backActionId = backActionId
        self.breadcrumbs = breadcrumbs
        self.columns = max(3, min(4, columns))
        self.tintHex = tintHex
        self.isRealFolder = isRealFolder
        self.realFolderPath = realFolderPath
        self.items = items
        self.addActions = addActions
        self.emptyTitle = emptyTitle
        self.emptySubtitle = emptySubtitle
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.widgetId = try c.decodeIfPresent(String.self, forKey: .widgetId)
            ?? c.decode(String.self, forKey: .camelWidgetId)
        self.folderId = try c.decodeIfPresent(String.self, forKey: .folderId)
            ?? c.decode(String.self, forKey: .camelFolderId)
        self.title = try c.decode(String.self, forKey: .title)
        self.isTitleEditable = try c.decodeIfPresent(Bool.self, forKey: .isTitleEditable)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsTitleEditable)
            ?? true
        self.renameActionId = try c.decodeIfPresent(String.self, forKey: .renameActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRenameActionId)
            ?? "rename_folder"
        self.canGoBack = try c.decodeIfPresent(Bool.self, forKey: .canGoBack)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanGoBack)
            ?? false
        self.backActionId = try c.decodeIfPresent(String.self, forKey: .backActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelBackActionId)
            ?? "nav_back"
        self.breadcrumbs = try c.decodeIfPresent([ExtensionSDUIFolderBreadcrumb].self, forKey: .breadcrumbs) ?? []
        let rawCols = try c.decodeIfPresent(Int.self, forKey: .columns) ?? 3
        self.columns = max(3, min(4, rawCols))
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
        self.isRealFolder = try c.decodeIfPresent(Bool.self, forKey: .isRealFolder)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsRealFolder)
            ?? false
        self.realFolderPath = try c.decodeIfPresent(String.self, forKey: .realFolderPath)
            ?? c.decodeIfPresent(String.self, forKey: .camelRealFolderPath)
        self.items = try c.decodeIfPresent([ExtensionSDUIFolderGridItem].self, forKey: .items) ?? []
        self.addActions = try c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .addActions)
            ?? c.decodeIfPresent([ExtensionSDUIButtonItem].self, forKey: .camelAddActions)
            ?? []
        self.emptyTitle = try c.decodeIfPresent(String.self, forKey: .emptyTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelEmptyTitle)
        self.emptySubtitle = try c.decodeIfPresent(String.self, forKey: .emptySubtitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelEmptySubtitle)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(widgetId, forKey: .widgetId)
        try c.encode(folderId, forKey: .folderId)
        try c.encode(title, forKey: .title)
        try c.encode(isTitleEditable, forKey: .isTitleEditable)
        try c.encode(renameActionId, forKey: .renameActionId)
        try c.encode(canGoBack, forKey: .canGoBack)
        try c.encode(backActionId, forKey: .backActionId)
        if !breadcrumbs.isEmpty { try c.encode(breadcrumbs, forKey: .breadcrumbs) }
        try c.encode(columns, forKey: .columns)
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
        if isRealFolder { try c.encode(isRealFolder, forKey: .isRealFolder) }
        try c.encodeIfPresent(realFolderPath, forKey: .realFolderPath)
        try c.encode(items, forKey: .items)
        if !addActions.isEmpty { try c.encode(addActions, forKey: .addActions) }
        try c.encodeIfPresent(emptyTitle, forKey: .emptyTitle)
        try c.encodeIfPresent(emptySubtitle, forKey: .emptySubtitle)
    }
}

import Foundation

/// Layout mode for a multi-view Dock Widget.
public enum DockWidgetMultiViewMode: String, Codable, Equatable, CaseIterable, Sendable {
    /// Host-native segmented summary strip (hover) + bottom segmented pill bar (expanded).
    case segmented
    /// iPhone-like Smart Stack with horizontal (default) or vertical scroll switching and dots (> 2 pages).
    case stack

    public init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self))?.lowercased() ?? "stack"
        self = raw == "segmented" ? .segmented : .stack
    }
}

/// Scroll axis for `.stack` mode Dock Widgets.
public enum DockWidgetStackAxis: String, Codable, Equatable, CaseIterable, Sendable {
    /// Default axis matching the Dock Widget's horizontal expansion direction.
    case horizontal
    /// Vertical scrolling stack (best for 2–3 compact pages).
    case vertical

    public init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self))?.lowercased() ?? "horizontal"
        self = raw == "vertical" ? .vertical : .horizontal
    }

    /// Returns `true` when horizontal stacking is explicitly recommended (`> 3` items).
    public static func isHorizontalRecommended(pageCount: Int) -> Bool {
        pageCount > 3
    }
}

/// A single declarative page inside a multi-view Dock Widget.
public struct DockWidgetPageSpec: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let icon: String?
    public let badge: String?
    public let defaultSquare: ExtensionSDUINode?
    public let hoverExpanded: ExtensionSDUINode?
    public let summaryCell: ExtensionSDUISummaryCellItem?
    public let verticalExpanded: ExtensionSDUINode
    public let selectActionId: String?

    enum CodingKeys: String, CodingKey {
        case id, title, icon, badge
        case defaultSquare = "default_square", camelDefaultSquare = "defaultSquare"
        case hoverExpanded = "hover_expanded", camelHoverExpanded = "hoverExpanded"
        case summaryCell = "summary_cell", camelSummaryCell = "summaryCell"
        case verticalExpanded = "vertical_expanded", camelVerticalExpanded = "verticalExpanded"
        case selectActionId = "select_action_id", camelSelectActionId = "selectActionId"
    }

    public init(
        id: String,
        title: String,
        icon: String? = nil,
        badge: String? = nil,
        defaultSquare: ExtensionSDUINode? = nil,
        hoverExpanded: ExtensionSDUINode? = nil,
        summaryCell: ExtensionSDUISummaryCellItem? = nil,
        verticalExpanded: ExtensionSDUINode,
        selectActionId: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.badge = badge
        self.defaultSquare = defaultSquare
        self.hoverExpanded = hoverExpanded
        self.summaryCell = summaryCell
        self.verticalExpanded = verticalExpanded
        self.selectActionId = selectActionId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decodeIfPresent(String.self, forKey: .title) ?? id
        self.icon = try c.decodeIfPresent(String.self, forKey: .icon)
        self.badge = try c.decodeIfPresent(String.self, forKey: .badge)
        self.defaultSquare = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .defaultSquare)
            ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelDefaultSquare)
        self.hoverExpanded = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .hoverExpanded)
            ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelHoverExpanded)
        self.summaryCell = try c.decodeIfPresent(ExtensionSDUISummaryCellItem.self, forKey: .summaryCell)
            ?? c.decodeIfPresent(ExtensionSDUISummaryCellItem.self, forKey: .camelSummaryCell)
        self.verticalExpanded = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .verticalExpanded)
            ?? c.decode(ExtensionSDUINode.self, forKey: .camelVerticalExpanded)
        self.selectActionId = try c.decodeIfPresent(String.self, forKey: .selectActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelSelectActionId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(badge, forKey: .badge)
        try c.encodeIfPresent(defaultSquare, forKey: .defaultSquare)
        try c.encodeIfPresent(hoverExpanded, forKey: .hoverExpanded)
        try c.encodeIfPresent(summaryCell, forKey: .summaryCell)
        try c.encode(verticalExpanded, forKey: .verticalExpanded)
        try c.encodeIfPresent(selectActionId, forKey: .selectActionId)
    }
}

/// Declarative multi-view specification enabling Widget Stack & Segmented Multi-Section modes
/// with automatic single-view fallback when `pages.count <= 1`.
public struct DockWidgetMultiViewSpec: Codable, Equatable, Sendable {
    public let pages: [DockWidgetPageSpec]
    public let defaultMode: DockWidgetMultiViewMode
    public let supportedModes: [DockWidgetMultiViewMode]
    public let defaultStackAxis: DockWidgetStackAxis
    public let activePageId: String?

    enum CodingKeys: String, CodingKey {
        case pages
        case defaultMode = "default_mode", camelDefaultMode = "defaultMode"
        case supportedModes = "supported_modes", camelSupportedModes = "supportedModes"
        case defaultStackAxis = "default_stack_axis", camelDefaultStackAxis = "defaultStackAxis"
        case activePageId = "active_page_id", camelActivePageId = "activePageId"
    }

    public init(
        pages: [DockWidgetPageSpec],
        defaultMode: DockWidgetMultiViewMode = .stack,
        supportedModes: [DockWidgetMultiViewMode] = [.stack, .segmented],
        defaultStackAxis: DockWidgetStackAxis = .horizontal,
        activePageId: String? = nil
    ) {
        self.pages = pages
        self.defaultMode = defaultMode
        self.supportedModes = supportedModes.isEmpty ? [defaultMode] : supportedModes
        self.defaultStackAxis = defaultStackAxis
        self.activePageId = activePageId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.pages = try c.decodeIfPresent([DockWidgetPageSpec].self, forKey: .pages) ?? []
        let mode = try c.decodeIfPresent(DockWidgetMultiViewMode.self, forKey: .defaultMode)
            ?? c.decodeIfPresent(DockWidgetMultiViewMode.self, forKey: .camelDefaultMode)
            ?? .stack
        self.defaultMode = mode
        let modes = try c.decodeIfPresent([DockWidgetMultiViewMode].self, forKey: .supportedModes)
            ?? c.decodeIfPresent([DockWidgetMultiViewMode].self, forKey: .camelSupportedModes)
            ?? [.stack, .segmented]
        self.supportedModes = modes.isEmpty ? [mode] : modes
        self.defaultStackAxis = try c.decodeIfPresent(DockWidgetStackAxis.self, forKey: .defaultStackAxis)
            ?? c.decodeIfPresent(DockWidgetStackAxis.self, forKey: .camelDefaultStackAxis)
            ?? .horizontal
        self.activePageId = try c.decodeIfPresent(String.self, forKey: .activePageId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActivePageId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(pages, forKey: .pages)
        try c.encode(defaultMode, forKey: .defaultMode)
        try c.encode(supportedModes, forKey: .supportedModes)
        try c.encode(defaultStackAxis, forKey: .defaultStackAxis)
        try c.encodeIfPresent(activePageId, forKey: .activePageId)
    }

    /// Resolves whether horizontal stacking should be recommended for this spec.
    public var isHorizontalRecommended: Bool {
        DockWidgetStackAxis.isHorizontalRecommended(pageCount: pages.count)
    }
}

/// Host → extension event payload emitted when the user switches the active page in a multi-view Dock Widget.
public struct DockWidgetPageChangedEvent: Codable, Equatable, Sendable {
    public let name: String
    public let widgetId: String
    public let pageId: String
    public let mode: DockWidgetMultiViewMode?

    enum CodingKeys: String, CodingKey {
        case name
        case widgetId = "widget_id", camelWidgetId = "widgetId"
        case pageId = "page_id", camelPageId = "pageId"
        case mode
    }

    public init(widgetId: String, pageId: String, mode: DockWidgetMultiViewMode? = nil) {
        self.name = "dock_widget_page_changed"
        self.widgetId = widgetId
        self.pageId = pageId
        self.mode = mode
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.name = try c.decodeIfPresent(String.self, forKey: .name) ?? "dock_widget_page_changed"
        self.widgetId = try c.decodeIfPresent(String.self, forKey: .widgetId)
            ?? c.decode(String.self, forKey: .camelWidgetId)
        self.pageId = try c.decodeIfPresent(String.self, forKey: .pageId)
            ?? c.decode(String.self, forKey: .camelPageId)
        self.mode = try c.decodeIfPresent(DockWidgetMultiViewMode.self, forKey: .mode)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(widgetId, forKey: .widgetId)
        try c.encode(pageId, forKey: .pageId)
        try c.encodeIfPresent(mode, forKey: .mode)
    }
}

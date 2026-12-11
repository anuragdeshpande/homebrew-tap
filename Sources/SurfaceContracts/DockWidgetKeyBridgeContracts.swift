import Foundation

/// Selectable tab or sub-tab belonging to a built-in or extension Dock Widget.
public struct DockWidgetTabDescriptor: Codable, Equatable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let symbolName: String?
    public let accentHex: String?
    public let actionId: String?
    public let parentTabId: String?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle
        case symbolName = "symbol_name", camelSymbolName = "symbolName"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case actionId = "action_id", camelActionId = "actionId"
        case parentTabId = "parent_tab_id", camelParentTabId = "parentTabId"
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        symbolName: String? = nil,
        accentHex: String? = nil,
        actionId: String? = nil,
        parentTabId: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.symbolName = symbolName
        self.accentHex = accentHex
        self.actionId = actionId
        self.parentTabId = parentTabId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        symbolName = try c.decodeIfPresent(String.self, forKey: .symbolName)
            ?? c.decodeIfPresent(String.self, forKey: .camelSymbolName)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
        actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
        parentTabId = try c.decodeIfPresent(String.self, forKey: .parentTabId)
            ?? c.decodeIfPresent(String.self, forKey: .camelParentTabId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(symbolName, forKey: .symbolName)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        try c.encodeIfPresent(actionId, forKey: .actionId)
        try c.encodeIfPresent(parentTabId, forKey: .parentTabId)
    }
}

/// Catalog entry describing a Dock Widget and its selectable tabs/sub-tabs for hardware key mapping.
public struct DockWidgetKeyDescriptor: Codable, Equatable, Sendable, Identifiable {
    public var id: String { widgetId }
    public let widgetId: String
    public let title: String
    public let extensionId: String?
    public let symbolName: String?
    public let tabs: [DockWidgetTabDescriptor]

    enum CodingKeys: String, CodingKey {
        case title, tabs
        case widgetId = "widget_id", camelWidgetId = "widgetId"
        case extensionId = "extension_id", camelExtensionId = "extensionId"
        case symbolName = "symbol_name", camelSymbolName = "symbolName"
    }

    public init(
        widgetId: String,
        title: String,
        extensionId: String? = nil,
        symbolName: String? = nil,
        tabs: [DockWidgetTabDescriptor] = []
    ) {
        self.widgetId = widgetId
        self.title = title
        self.extensionId = extensionId
        self.symbolName = symbolName
        self.tabs = tabs
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        widgetId = try c.decodeIfPresent(String.self, forKey: .widgetId)
            ?? c.decode(String.self, forKey: .camelWidgetId)
        title = try c.decode(String.self, forKey: .title)
        extensionId = try c.decodeIfPresent(String.self, forKey: .extensionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelExtensionId)
        symbolName = try c.decodeIfPresent(String.self, forKey: .symbolName)
            ?? c.decodeIfPresent(String.self, forKey: .camelSymbolName)
        tabs = try c.decodeIfPresent([DockWidgetTabDescriptor].self, forKey: .tabs) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(widgetId, forKey: .widgetId)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(extensionId, forKey: .extensionId)
        try c.encodeIfPresent(symbolName, forKey: .symbolName)
        try c.encode(tabs, forKey: .tabs)
    }
}

/// Single `(widgetId, tabId)` pair subscribed by an extension for live hardware key previews.
public struct DockWidgetKeySubscriptionItem: Codable, Equatable, Hashable, Sendable {
    public let widgetId: String
    public let tabId: String?

    enum CodingKeys: String, CodingKey {
        case widgetId = "widget_id", camelWidgetId = "widgetId"
        case tabId = "tab_id", camelTabId = "tabId"
    }

    public init(widgetId: String, tabId: String? = nil) {
        self.widgetId = widgetId
        self.tabId = tabId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        widgetId = try c.decodeIfPresent(String.self, forKey: .widgetId)
            ?? c.decode(String.self, forKey: .camelWidgetId)
        tabId = try c.decodeIfPresent(String.self, forKey: .tabId)
            ?? c.decodeIfPresent(String.self, forKey: .camelTabId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(widgetId, forKey: .widgetId)
        try c.encodeIfPresent(tabId, forKey: .tabId)
    }
}

/// Extension request subscribing to live previews for mapped Dock Widget keys.
public struct DockWidgetKeySubscriptionSpec: Codable, Equatable, Sendable {
    public let keys: [DockWidgetKeySubscriptionItem]
    public let previewSizePx: Int

    enum CodingKeys: String, CodingKey {
        case keys
        case previewSizePx = "preview_size_px", camelPreviewSizePx = "previewSizePx"
    }

    public init(keys: [DockWidgetKeySubscriptionItem], previewSizePx: Int = 72) {
        self.keys = keys
        self.previewSizePx = previewSizePx
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        keys = try c.decodeIfPresent([DockWidgetKeySubscriptionItem].self, forKey: .keys) ?? []
        let size = try c.decodeIfPresent(Int.self, forKey: .previewSizePx)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPreviewSizePx)
            ?? 72
        previewSizePx = max(32, min(144, size))
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(keys, forKey: .keys)
        try c.encode(previewSizePx, forKey: .previewSizePx)
    }
}

/// Live preview snapshot published continuously for a mapped Dock Widget or specific tab/sub-tab.
public struct DockWidgetKeyTileSnapshot: Codable, Equatable, Sendable {
    public let widgetId: String
    public let tabId: String?
    public let title: String
    public let valueText: String
    public let subtitle: String?
    public let metricFraction: Double?
    public let sparkline: [Double]?
    public let accentHex: String?
    public let symbolName: String?
    public let isExpanded: Bool
    public let isActiveTab: Bool
    public let previewSizePx: Int?
    public let previewRgbB64: String?

    enum CodingKeys: String, CodingKey {
        case title, subtitle, sparkline
        case widgetId = "widget_id", camelWidgetId = "widgetId"
        case tabId = "tab_id", camelTabId = "tabId"
        case valueText = "value_text", camelValueText = "valueText"
        case metricFraction = "metric_fraction", camelMetricFraction = "metricFraction"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case symbolName = "symbol_name", camelSymbolName = "symbolName"
        case isExpanded = "is_expanded", camelIsExpanded = "isExpanded"
        case isActiveTab = "is_active_tab", camelIsActiveTab = "isActiveTab"
        case previewSizePx = "preview_size_px", camelPreviewSizePx = "previewSizePx"
        case previewRgbB64 = "preview_rgb_b64", camelPreviewRgbB64 = "previewRgbB64"
    }

    public init(
        widgetId: String,
        tabId: String? = nil,
        title: String,
        valueText: String,
        subtitle: String? = nil,
        metricFraction: Double? = nil,
        sparkline: [Double]? = nil,
        accentHex: String? = nil,
        symbolName: String? = nil,
        isExpanded: Bool = false,
        isActiveTab: Bool = false,
        previewSizePx: Int? = nil,
        previewRgbB64: String? = nil
    ) {
        self.widgetId = widgetId
        self.tabId = tabId
        self.title = title
        self.valueText = valueText
        self.subtitle = subtitle
        self.metricFraction = metricFraction
        self.sparkline = sparkline
        self.accentHex = accentHex
        self.symbolName = symbolName
        self.isExpanded = isExpanded
        self.isActiveTab = isActiveTab
        self.previewSizePx = previewSizePx
        self.previewRgbB64 = previewRgbB64
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        widgetId = try c.decodeIfPresent(String.self, forKey: .widgetId)
            ?? c.decode(String.self, forKey: .camelWidgetId)
        tabId = try c.decodeIfPresent(String.self, forKey: .tabId)
            ?? c.decodeIfPresent(String.self, forKey: .camelTabId)
        title = try c.decode(String.self, forKey: .title)
        valueText = try c.decodeIfPresent(String.self, forKey: .valueText)
            ?? c.decodeIfPresent(String.self, forKey: .camelValueText)
            ?? ""
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        metricFraction = try c.decodeIfPresent(Double.self, forKey: .metricFraction)
            ?? c.decodeIfPresent(Double.self, forKey: .camelMetricFraction)
        sparkline = try c.decodeIfPresent([Double].self, forKey: .sparkline)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
        symbolName = try c.decodeIfPresent(String.self, forKey: .symbolName)
            ?? c.decodeIfPresent(String.self, forKey: .camelSymbolName)
        isExpanded = try c.decodeIfPresent(Bool.self, forKey: .isExpanded)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsExpanded)
            ?? false
        isActiveTab = try c.decodeIfPresent(Bool.self, forKey: .isActiveTab)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsActiveTab)
            ?? false
        previewSizePx = try c.decodeIfPresent(Int.self, forKey: .previewSizePx)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPreviewSizePx)
        previewRgbB64 = try c.decodeIfPresent(String.self, forKey: .previewRgbB64)
            ?? c.decodeIfPresent(String.self, forKey: .camelPreviewRgbB64)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(widgetId, forKey: .widgetId)
        try c.encodeIfPresent(tabId, forKey: .tabId)
        try c.encode(title, forKey: .title)
        try c.encode(valueText, forKey: .valueText)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(metricFraction, forKey: .metricFraction)
        try c.encodeIfPresent(sparkline, forKey: .sparkline)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        try c.encodeIfPresent(symbolName, forKey: .symbolName)
        try c.encode(isExpanded, forKey: .isExpanded)
        try c.encode(isActiveTab, forKey: .isActiveTab)
        try c.encodeIfPresent(previewSizePx, forKey: .previewSizePx)
        try c.encodeIfPresent(previewRgbB64, forKey: .previewRgbB64)
    }
}

import Foundation

/// Colored horizontal allocation segment inside a `metric_sparkline` SDUI node.
public struct ExtensionSDUISparklineSegment: Codable, Equatable, Hashable, Sendable {
    public let fraction: Double
    public let colorHex: String

    enum CodingKeys: String, CodingKey {
        case fraction
        case colorHex = "color_hex", camelColorHex = "colorHex"
    }

    public init(fraction: Double, colorHex: String) {
        self.fraction = fraction
        self.colorHex = colorHex
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        fraction = try c.decode(Double.self, forKey: .fraction)
        colorHex = try c.decodeIfPresent(String.self, forKey: .colorHex)
            ?? c.decode(String.self, forKey: .camelColorHex)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(fraction, forKey: .fraction)
        try c.encode(colorHex, forKey: .colorHex)
    }
}

/// Legend column item displayed beneath a `metric_sparkline` chart (e.g. App / Ext / Wakeups).
public struct ExtensionSDUISparklineLegendItem: Codable, Equatable, Hashable, Sendable {
    public let colorHex: String
    public let label: String
    public let value: String

    enum CodingKeys: String, CodingKey {
        case colorHex = "color_hex", camelColorHex = "colorHex"
        case label
        case value
    }

    public init(colorHex: String, label: String, value: String) {
        self.colorHex = colorHex
        self.label = label
        self.value = value
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        colorHex = try c.decodeIfPresent(String.self, forKey: .colorHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelColorHex)
            ?? "#8E8E93"
        label = try c.decodeIfPresent(String.self, forKey: .label) ?? ""
        value = try c.decodeIfPresent(String.self, forKey: .value) ?? ""
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(colorHex, forKey: .colorHex)
        try c.encode(label, forKey: .label)
        try c.encode(value, forKey: .value)
    }
}

/// Generic SDUI payload for Performance-Monitor-style sparkline charts and allocation bars.
public struct ExtensionSDUIMetricSparklinePayload: Codable, Equatable, Hashable, Sendable {
    public let title: String
    public let valueText: String
    public let subtitle: String?
    public let accentHex: String
    public let points: [Double]
    public let segments: [ExtensionSDUISparklineSegment]
    public let compact: Bool
    public let height: Double?
    public let iconName: String?
    public let overlayMode: Bool
    public let showEndDot: Bool
    public let showGridlines: Bool
    public let peakLabel: String?
    public let lowLabel: String?
    public let axisStartLabel: String?
    public let axisEndLabel: String?
    public let legendItems: [ExtensionSDUISparklineLegendItem]
    public let previewMode: Bool
    public let badgeLabel: String?
    public let subDetail: String?
    public let headerUnit: String?
    public let morphOnScroll: Bool

    enum CodingKeys: String, CodingKey {
        case title, subtitle, points, segments, compact, height
        case valueText = "value_text", camelValueText = "valueText"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case iconName = "icon_name", camelIconName = "iconName"
        case overlayMode = "overlay_mode", camelOverlayMode = "overlayMode"
        case showEndDot = "show_end_dot", camelShowEndDot = "showEndDot"
        case showGridlines = "show_gridlines", camelShowGridlines = "showGridlines"
        case peakLabel = "peak_label", camelPeakLabel = "peakLabel"
        case lowLabel = "low_label", camelLowLabel = "lowLabel"
        case axisStartLabel = "axis_start_label", camelAxisStartLabel = "axisStartLabel"
        case axisEndLabel = "axis_end_label", camelAxisEndLabel = "axisEndLabel"
        case legendItems = "legend_items", camelLegendItems = "legendItems"
        case previewMode = "preview_mode", camelPreviewMode = "previewMode"
        case badgeLabel = "badge_label", camelBadgeLabel = "badgeLabel"
        case subDetail = "sub_detail", camelSubDetail = "subDetail"
        case headerUnit = "header_unit", camelHeaderUnit = "headerUnit"
        case morphOnScroll = "morph_on_scroll", camelMorphOnScroll = "morphOnScroll"
    }

    public init(
        title: String,
        valueText: String,
        subtitle: String? = nil,
        accentHex: String = "#38BDF8",
        points: [Double] = [],
        segments: [ExtensionSDUISparklineSegment] = [],
        compact: Bool = false,
        height: Double? = nil,
        iconName: String? = nil,
        overlayMode: Bool = false,
        showEndDot: Bool = false,
        showGridlines: Bool = false,
        peakLabel: String? = nil,
        lowLabel: String? = nil,
        axisStartLabel: String? = nil,
        axisEndLabel: String? = nil,
        legendItems: [ExtensionSDUISparklineLegendItem] = [],
        previewMode: Bool = false,
        badgeLabel: String? = nil,
        subDetail: String? = nil,
        headerUnit: String? = nil,
        morphOnScroll: Bool = false
    ) {
        self.title = title
        self.valueText = valueText
        self.subtitle = subtitle
        self.accentHex = accentHex
        self.points = points
        self.segments = segments
        self.compact = compact
        self.height = height
        self.iconName = iconName
        self.overlayMode = overlayMode
        self.showEndDot = showEndDot
        self.showGridlines = showGridlines
        self.peakLabel = peakLabel
        self.lowLabel = lowLabel
        self.axisStartLabel = axisStartLabel
        self.axisEndLabel = axisEndLabel
        self.legendItems = legendItems
        self.previewMode = previewMode
        self.badgeLabel = badgeLabel
        self.subDetail = subDetail
        self.headerUnit = headerUnit
        self.morphOnScroll = morphOnScroll
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        valueText = try c.decodeIfPresent(String.self, forKey: .valueText)
            ?? c.decodeIfPresent(String.self, forKey: .camelValueText)
            ?? ""
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
            ?? "#38BDF8"
        points = try c.decodeIfPresent([Double].self, forKey: .points) ?? []
        segments = try c.decodeIfPresent([ExtensionSDUISparklineSegment].self, forKey: .segments) ?? []
        compact = try c.decodeIfPresent(Bool.self, forKey: .compact) ?? false
        height = try c.decodeIfPresent(Double.self, forKey: .height)
        iconName = try c.decodeIfPresent(String.self, forKey: .iconName)
            ?? c.decodeIfPresent(String.self, forKey: .camelIconName)
        overlayMode = try c.decodeIfPresent(Bool.self, forKey: .overlayMode)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelOverlayMode)
            ?? false
        showEndDot = try c.decodeIfPresent(Bool.self, forKey: .showEndDot)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelShowEndDot)
            ?? false
        showGridlines = try c.decodeIfPresent(Bool.self, forKey: .showGridlines)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelShowGridlines)
            ?? false
        peakLabel = try c.decodeIfPresent(String.self, forKey: .peakLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelPeakLabel)
        lowLabel = try c.decodeIfPresent(String.self, forKey: .lowLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelLowLabel)
        axisStartLabel = try c.decodeIfPresent(String.self, forKey: .axisStartLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelAxisStartLabel)
        axisEndLabel = try c.decodeIfPresent(String.self, forKey: .axisEndLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelAxisEndLabel)
        legendItems = try c.decodeIfPresent([ExtensionSDUISparklineLegendItem].self, forKey: .legendItems)
            ?? c.decodeIfPresent([ExtensionSDUISparklineLegendItem].self, forKey: .camelLegendItems)
            ?? []
        previewMode = try c.decodeIfPresent(Bool.self, forKey: .previewMode)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelPreviewMode)
            ?? false
        badgeLabel = try c.decodeIfPresent(String.self, forKey: .badgeLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelBadgeLabel)
        subDetail = try c.decodeIfPresent(String.self, forKey: .subDetail)
            ?? c.decodeIfPresent(String.self, forKey: .camelSubDetail)
        headerUnit = try c.decodeIfPresent(String.self, forKey: .headerUnit)
            ?? c.decodeIfPresent(String.self, forKey: .camelHeaderUnit)
        morphOnScroll = try c.decodeIfPresent(Bool.self, forKey: .morphOnScroll)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelMorphOnScroll)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(title, forKey: .title)
        try c.encode(valueText, forKey: .valueText)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encode(accentHex, forKey: .accentHex)
        try c.encode(points, forKey: .points)
        try c.encode(segments, forKey: .segments)
        try c.encode(compact, forKey: .compact)
        try c.encodeIfPresent(height, forKey: .height)
        try c.encodeIfPresent(iconName, forKey: .iconName)
        if overlayMode { try c.encode(overlayMode, forKey: .overlayMode) }
        if showEndDot { try c.encode(showEndDot, forKey: .showEndDot) }
        if showGridlines { try c.encode(showGridlines, forKey: .showGridlines) }
        try c.encodeIfPresent(peakLabel, forKey: .peakLabel)
        try c.encodeIfPresent(lowLabel, forKey: .lowLabel)
        try c.encodeIfPresent(axisStartLabel, forKey: .axisStartLabel)
        try c.encodeIfPresent(axisEndLabel, forKey: .axisEndLabel)
        if !legendItems.isEmpty { try c.encode(legendItems, forKey: .legendItems) }
        if previewMode { try c.encode(previewMode, forKey: .previewMode) }
        try c.encodeIfPresent(badgeLabel, forKey: .badgeLabel)
        try c.encodeIfPresent(subDetail, forKey: .subDetail)
        try c.encodeIfPresent(headerUnit, forKey: .headerUnit)
        if morphOnScroll { try c.encode(morphOnScroll, forKey: .morphOnScroll) }
    }
}

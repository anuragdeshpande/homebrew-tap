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

    enum CodingKeys: String, CodingKey {
        case title, subtitle, points, segments, compact, height
        case valueText = "value_text", camelValueText = "valueText"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
    }

    public init(
        title: String,
        valueText: String,
        subtitle: String? = nil,
        accentHex: String = "#38BDF8",
        points: [Double] = [],
        segments: [ExtensionSDUISparklineSegment] = [],
        compact: Bool = false,
        height: Double? = nil
    ) {
        self.title = title
        self.valueText = valueText
        self.subtitle = subtitle
        self.accentHex = accentHex
        self.points = points
        self.segments = segments
        self.compact = compact
        self.height = height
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
    }
}

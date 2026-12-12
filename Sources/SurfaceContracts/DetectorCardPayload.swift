import Foundation

/// Structured, compact payload rendered by `SelectionHUDDetectorCardView` inside `ExpandedTooltipContent.body`.
public struct DetectorCardPayload: Codable, Equatable, Sendable {
    public static let wirePrefix = "DETECTOR_CARD_V1\n"

    public struct Row: Codable, Equatable, Identifiable, Sendable {
        public var id: String { "\(label):\(value)" }
        public let label: String
        public let value: String
        public let copyValue: String
        public let isMonospace: Bool

        public init(
            label: String,
            value: String,
            copyValue: String? = nil,
            isMonospace: Bool = false
        ) {
            self.label = label
            self.value = value
            self.copyValue = copyValue ?? value
            self.isMonospace = isMonospace
        }
    }

    public struct ComparisonPanel: Codable, Equatable, Identifiable, Sendable {
        public var id: String { "\(label):\(value)" }
        public let label: String
        public let badge: String?
        public let value: String
        public let isPrimaryResult: Bool
        public let isMonospace: Bool

        public init(
            label: String,
            badge: String? = nil,
            value: String,
            isPrimaryResult: Bool = false,
            isMonospace: Bool = false
        ) {
            self.label = label
            self.badge = badge
            self.value = value
            self.isPrimaryResult = isPrimaryResult
            self.isMonospace = isMonospace
        }
    }

    public let headerValue: String
    public let notice: String?
    public let swatchHex: String?
    public let rows: [Row]
    public let codeBlock: String?
    public let panels: [ComparisonPanel]
    public let primaryResultValue: String?
    public let primaryResultLabel: String?

    enum CodingKeys: String, CodingKey {
        case headerValue
        case notice
        case swatchHex
        case rows
        case codeBlock
        case panels
        case primaryResultValue
        case primaryResultLabel
    }

    public init(
        headerValue: String,
        notice: String? = nil,
        swatchHex: String? = nil,
        rows: [Row] = [],
        codeBlock: String? = nil,
        panels: [ComparisonPanel] = [],
        primaryResultValue: String? = nil,
        primaryResultLabel: String? = nil
    ) {
        self.headerValue = headerValue
        self.notice = notice
        self.swatchHex = swatchHex
        self.rows = rows
        self.codeBlock = codeBlock
        self.panels = panels
        self.primaryResultValue = primaryResultValue
        self.primaryResultLabel = primaryResultLabel
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.headerValue = try c.decode(String.self, forKey: .headerValue)
        self.notice = try c.decodeIfPresent(String.self, forKey: .notice)
        self.swatchHex = try c.decodeIfPresent(String.self, forKey: .swatchHex)
        self.rows = try c.decodeIfPresent([Row].self, forKey: .rows) ?? []
        self.codeBlock = try c.decodeIfPresent(String.self, forKey: .codeBlock)
        self.panels = try c.decodeIfPresent([ComparisonPanel].self, forKey: .panels) ?? []
        self.primaryResultValue = try c.decodeIfPresent(String.self, forKey: .primaryResultValue)
        self.primaryResultLabel = try c.decodeIfPresent(String.self, forKey: .primaryResultLabel)
    }

    public func encodedBody() -> String {
        guard let data = try? JSONEncoder().encode(self),
              let json = String(data: data, encoding: .utf8) else {
            return headerValue
        }
        return Self.wirePrefix + json
    }

    public static func decode(from body: String) -> DetectorCardPayload? {
        guard body.hasPrefix(wirePrefix) else { return nil }
        let json = String(body.dropFirst(wirePrefix.count))
        guard let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(DetectorCardPayload.self, from: data)
    }
}

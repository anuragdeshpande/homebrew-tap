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

    public let headerValue: String
    public let notice: String?
    public let swatchHex: String?
    public let rows: [Row]
    public let codeBlock: String?

    public init(
        headerValue: String,
        notice: String? = nil,
        swatchHex: String? = nil,
        rows: [Row] = [],
        codeBlock: String? = nil
    ) {
        self.headerValue = headerValue
        self.notice = notice
        self.swatchHex = swatchHex
        self.rows = rows
        self.codeBlock = codeBlock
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

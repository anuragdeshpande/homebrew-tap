import Foundation

/// Validation constants and rules for Extension Action Intents shared across macOS, Windows,
/// MacroPad, Meridian, and the CLI.
public enum ActionIntentValidation {
    public static let maxIntentsPerExtension = 64
    public static let maxPayloadBytes = 262_144
    public static let maxSparklinePoints = 64
    public static let maxResultItems = 256
    public static let defaultInvokeTimeoutSeconds: TimeInterval = 10.0

    public static func isValidIntentId(_ id: String) -> Bool {
        let bytes = Array(id.utf8)
        guard bytes.count >= 2, bytes.count <= 64, !id.contains("..") else { return false }
        guard let first = bytes.first, isLowerAlphaNum(first) else { return false }
        return bytes.dropFirst().allSatisfy { b in
            isLowerAlphaNum(b) || b == 46 || b == 95 || b == 45
        }
    }

    public static func isValidExtensionId(_ id: String) -> Bool {
        let bytes = Array(id.utf8)
        guard bytes.count >= 2, bytes.count <= 128, !id.contains("..") else { return false }
        return bytes.allSatisfy { b in
            (b >= 97 && b <= 122) || (b >= 65 && b <= 90) || (b >= 48 && b <= 57) || b == 46 || b == 95 || b == 45
        }
    }

    private static func isLowerAlphaNum(_ byte: UInt8) -> Bool {
        (byte >= 97 && byte <= 122) || (byte >= 48 && byte <= 57)
    }
}

public enum ActionIntentKind: String, Codable, Equatable, Hashable, Sendable {
    case trigger
    case query
    case liveTile = "live_tile"

    public var defaultGroupTitle: String {
        switch self {
        case .liveTile: return "Live Monitors"
        case .query: return "Queries"
        case .trigger: return "Actions"
        }
    }
}

public enum ActionIntentTarget: String, Codable, Equatable, Hashable, Sendable {
    case macropad
    case meridianCommand = "meridian_command"
    case meridianWidget = "meridian_widget"
    case cli
}

public struct ExtensionActionIntent: Codable, Equatable, Hashable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let group: String?
    public let keywords: [String]
    public let icon: String?
    public let accentHex: String?
    public let kind: ActionIntentKind
    public let targets: [ActionIntentTarget]
    public let defaultEnabled: Bool
    public let defaultWidgetSize: String?
    public let refreshHintSecs: Int?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, group, keywords, icon, kind, targets
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case defaultEnabled = "default_enabled", camelDefaultEnabled = "defaultEnabled"
        case defaultWidgetSize = "default_widget_size", camelDefaultWidgetSize = "defaultWidgetSize"
        case refreshHintSecs = "refresh_hint_secs", camelRefreshHintSecs = "refreshHintSecs"
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        group: String? = nil,
        keywords: [String] = [],
        icon: String? = nil,
        accentHex: String? = nil,
        kind: ActionIntentKind,
        targets: [ActionIntentTarget],
        defaultEnabled: Bool = true,
        defaultWidgetSize: String? = nil,
        refreshHintSecs: Int? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.group = group
        self.keywords = keywords
        self.icon = icon
        self.accentHex = accentHex
        self.kind = kind
        self.targets = targets
        self.defaultEnabled = defaultEnabled
        self.defaultWidgetSize = defaultWidgetSize
        self.refreshHintSecs = refreshHintSecs
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        group = try c.decodeIfPresent(String.self, forKey: .group)
        keywords = try c.decodeIfPresent([String].self, forKey: .keywords) ?? []
        icon = try c.decodeIfPresent(String.self, forKey: .icon)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
        kind = try c.decode(ActionIntentKind.self, forKey: .kind)
        targets = try c.decodeIfPresent([ActionIntentTarget].self, forKey: .targets) ?? []
        defaultEnabled = try c.decodeIfPresent(Bool.self, forKey: .defaultEnabled)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelDefaultEnabled)
            ?? true
        defaultWidgetSize = try c.decodeIfPresent(String.self, forKey: .defaultWidgetSize)
            ?? c.decodeIfPresent(String.self, forKey: .camelDefaultWidgetSize)
        refreshHintSecs = try c.decodeIfPresent(Int.self, forKey: .refreshHintSecs)
            ?? c.decodeIfPresent(Int.self, forKey: .camelRefreshHintSecs)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(group, forKey: .group)
        try c.encode(keywords, forKey: .keywords)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        try c.encode(kind, forKey: .kind)
        try c.encode(targets, forKey: .targets)
        try c.encode(defaultEnabled, forKey: .defaultEnabled)
        try c.encodeIfPresent(defaultWidgetSize, forKey: .defaultWidgetSize)
        try c.encodeIfPresent(refreshHintSecs, forKey: .refreshHintSecs)
    }

    public var isValid: Bool {
        ActionIntentValidation.isValidIntentId(id)
            && !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !targets.isEmpty
    }

    public var isMeridianEligible: Bool {
        targets.contains(.meridianCommand) || targets.contains(.meridianWidget)
    }

    public var isMacropadEligible: Bool {
        targets.contains(.macropad) && kind == .liveTile
    }
}

public enum IntentWidgetTone: String, Codable, Equatable, Hashable, Sendable {
    case neutral, success, warning, danger
}

public struct IntentWidgetGaugeItem: Codable, Equatable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let value: Double
    public let displayValue: String
    public let tone: IntentWidgetTone?

    enum CodingKeys: String, CodingKey {
        case id, label, value, tone
        case displayValue = "display_value", camelDisplayValue = "displayValue"
    }

    public init(id: String, label: String, value: Double, displayValue: String, tone: IntentWidgetTone? = nil) {
        self.id = id
        self.label = label
        self.value = value
        self.displayValue = displayValue
        self.tone = tone
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        label = try c.decode(String.self, forKey: .label)
        value = try c.decode(Double.self, forKey: .value)
        displayValue = try c.decodeIfPresent(String.self, forKey: .displayValue)
            ?? c.decode(String.self, forKey: .camelDisplayValue)
        tone = try c.decodeIfPresent(IntentWidgetTone.self, forKey: .tone)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(label, forKey: .label)
        try c.encode(value, forKey: .value)
        try c.encode(displayValue, forKey: .displayValue)
        try c.encodeIfPresent(tone, forKey: .tone)
    }
}

public struct IntentWidgetStatItem: Codable, Equatable, Hashable, Sendable {
    public let id: String
    public let label: String
    public let value: String
    public let sublabel: String?
    public let tone: IntentWidgetTone?

    public init(id: String, label: String, value: String, sublabel: String? = nil, tone: IntentWidgetTone? = nil) {
        self.id = id
        self.label = label
        self.value = value
        self.sublabel = sublabel
        self.tone = tone
    }
}

public struct IntentWidgetListItem: Codable, Equatable, Hashable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let accessory: String?
    public let icon: String?
    public let copyText: String?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, accessory, icon
        case copyText = "copy_text", camelCopyText = "copyText"
    }

    public init(id: String, title: String, subtitle: String? = nil, accessory: String? = nil, icon: String? = nil, copyText: String? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.accessory = accessory
        self.icon = icon
        self.copyText = copyText
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        accessory = try c.decodeIfPresent(String.self, forKey: .accessory)
        icon = try c.decodeIfPresent(String.self, forKey: .icon)
        copyText = try c.decodeIfPresent(String.self, forKey: .copyText)
            ?? c.decodeIfPresent(String.self, forKey: .camelCopyText)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(accessory, forKey: .accessory)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(copyText, forKey: .copyText)
    }
}

public enum ActionIntentWidgetPayload: Codable, Equatable, Hashable, Sendable {
    case charts(title: String, icon: String?, value: String, subtitle: String?, points: [Double])
    case gauges(title: String, icon: String?, items: [IntentWidgetGaugeItem])
    case stats(title: String, icon: String?, items: [IntentWidgetStatItem])
    case list(title: String, icon: String?, layout: String?, items: [IntentWidgetListItem], emptyText: String?)
    case status(title: String, subtitle: String, detail: String?, icon: String?, tone: IntentWidgetTone?)

    enum CodingKeys: String, CodingKey {
        case kind, title, icon, value, subtitle, points, items, layout, detail, tone
        case emptyText = "empty_text", camelEmptyText = "emptyText"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(String.self, forKey: .kind)
        switch kind {
        case "charts":
            self = .charts(
                title: try c.decode(String.self, forKey: .title),
                icon: try c.decodeIfPresent(String.self, forKey: .icon),
                value: try c.decode(String.self, forKey: .value),
                subtitle: try c.decodeIfPresent(String.self, forKey: .subtitle),
                points: try c.decodeIfPresent([Double].self, forKey: .points) ?? []
            )
        case "gauges":
            self = .gauges(
                title: try c.decode(String.self, forKey: .title),
                icon: try c.decodeIfPresent(String.self, forKey: .icon),
                items: try c.decodeIfPresent([IntentWidgetGaugeItem].self, forKey: .items) ?? []
            )
        case "stats":
            self = .stats(
                title: try c.decode(String.self, forKey: .title),
                icon: try c.decodeIfPresent(String.self, forKey: .icon),
                items: try c.decodeIfPresent([IntentWidgetStatItem].self, forKey: .items) ?? []
            )
        case "list":
            self = .list(
                title: try c.decode(String.self, forKey: .title),
                icon: try c.decodeIfPresent(String.self, forKey: .icon),
                layout: try c.decodeIfPresent(String.self, forKey: .layout),
                items: try c.decodeIfPresent([IntentWidgetListItem].self, forKey: .items) ?? [],
                emptyText: try c.decodeIfPresent(String.self, forKey: .emptyText)
                    ?? c.decodeIfPresent(String.self, forKey: .camelEmptyText)
            )
        default:
            self = .status(
                title: try c.decode(String.self, forKey: .title),
                subtitle: try c.decodeIfPresent(String.self, forKey: .subtitle) ?? "",
                detail: try c.decodeIfPresent(String.self, forKey: .detail),
                icon: try c.decodeIfPresent(String.self, forKey: .icon),
                tone: try c.decodeIfPresent(IntentWidgetTone.self, forKey: .tone)
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .charts(let title, let icon, let value, let subtitle, let points):
            try c.encode("charts", forKey: .kind)
            try c.encode(title, forKey: .title)
            try c.encodeIfPresent(icon, forKey: .icon)
            try c.encode(value, forKey: .value)
            try c.encodeIfPresent(subtitle, forKey: .subtitle)
            try c.encode(points, forKey: .points)
        case .gauges(let title, let icon, let items):
            try c.encode("gauges", forKey: .kind)
            try c.encode(title, forKey: .title)
            try c.encodeIfPresent(icon, forKey: .icon)
            try c.encode(items, forKey: .items)
        case .stats(let title, let icon, let items):
            try c.encode("stats", forKey: .kind)
            try c.encode(title, forKey: .title)
            try c.encodeIfPresent(icon, forKey: .icon)
            try c.encode(items, forKey: .items)
        case .list(let title, let icon, let layout, let items, let emptyText):
            try c.encode("list", forKey: .kind)
            try c.encode(title, forKey: .title)
            try c.encodeIfPresent(icon, forKey: .icon)
            try c.encodeIfPresent(layout, forKey: .layout)
            try c.encode(items, forKey: .items)
            try c.encodeIfPresent(emptyText, forKey: .emptyText)
        case .status(let title, let subtitle, let detail, let icon, let tone):
            try c.encode("status", forKey: .kind)
            try c.encode(title, forKey: .title)
            try c.encode(subtitle, forKey: .subtitle)
            try c.encodeIfPresent(detail, forKey: .detail)
            try c.encodeIfPresent(icon, forKey: .icon)
            try c.encodeIfPresent(tone, forKey: .tone)
        }
    }
}

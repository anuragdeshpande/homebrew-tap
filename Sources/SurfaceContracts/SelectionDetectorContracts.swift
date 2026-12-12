import Foundation

/// Trigger matching mode for user-defined Selection HUD custom triggers (#90).
public enum SelectionMatchTriggerMode: String, Codable, CaseIterable, Sendable {
    case regex
    case contains
    case prefix
    case suffix
    case validatorScript
}

/// User-defined auto-detect trigger attached to a custom Selection HUD option.
public struct SelectionMatchTrigger: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var icon: String
    public var mode: SelectionMatchTriggerMode
    public var pattern: String
    public var actionId: String
    public var isEnabled: Bool
    public var priority: Int

    public init(
        id: String,
        title: String,
        icon: String = "bolt.fill",
        mode: SelectionMatchTriggerMode,
        pattern: String,
        actionId: String,
        isEnabled: Bool = true,
        priority: Int = 980
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.mode = mode
        self.pattern = pattern
        self.actionId = actionId
        self.isEnabled = isEnabled
        self.priority = priority
    }
}

/// Metadata for a built-in Selection HUD auto-detector.
public struct SelectionDetectorInfo: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var icon: String
    public var isEnabled: Bool
    public var priority: Int
    public var description: String
    public var defaultPattern: String
    public var customPattern: String?

    public init(
        id: String,
        title: String,
        icon: String,
        isEnabled: Bool,
        priority: Int,
        description: String = "",
        defaultPattern: String = "",
        customPattern: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.isEnabled = isEnabled
        self.priority = priority
        self.description = description
        self.defaultPattern = defaultPattern
        self.customPattern = customPattern
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case title
        case icon
        case isEnabled
        case priority
        case description
        case defaultPattern
        case customPattern
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.icon = try container.decode(String.self, forKey: .icon)
        self.isEnabled = try container.decode(Bool.self, forKey: .isEnabled)
        self.priority = try container.decode(Int.self, forKey: .priority)
        self.description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.defaultPattern = try container.decodeIfPresent(String.self, forKey: .defaultPattern) ?? ""
        self.customPattern = try container.decodeIfPresent(String.self, forKey: .customPattern)
    }
}

/// Platform-neutral icon tokens resolved by the host Selection Surface into native OS app icons.
public enum SelectionAppIconTokens {
    public static let defaultBrowser = "appicon:default-browser"
    public static let finder = "appicon:finder"
    public static let pathPrefix = "appicon:path:"

    public static func fileHandler(forPath path: String) -> String {
        "\(pathPrefix)\(path)"
    }

    public static func isAppIconToken(_ icon: String) -> Bool {
        icon.hasPrefix("appicon:")
    }

    public static func fallbackSymbolName(forToken token: String) -> String {
        if token == defaultBrowser { return "safari" }
        if token == finder { return "folder" }
        if token.hasPrefix(pathPrefix) { return "doc" }
        return token
    }
}

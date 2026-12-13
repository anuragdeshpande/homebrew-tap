import Foundation

public struct SDUIPermissionBadge: Codable, Equatable, Sendable {
    public let kind: String
    public let reason: String

    public init(kind: String, reason: String) {
        self.kind = kind
        self.reason = reason
    }
}

public struct SDUIExtensionHeaderNode: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let tintColor: String
    public let isEnabled: Bool
    public let actionID: String
    public let requiredPermissions: [SDUIPermissionBadge]

    enum CodingKeys: String, CodingKey {
        case type, id, title, subtitle
        case iconName = "icon_name"
        case tintColor = "tint_color"
        case isEnabled = "is_enabled"
        case actionID = "action_id"
        case requiredPermissions = "required_permissions"
    }

    public init(
        id: String,
        title: String,
        subtitle: String,
        iconName: String,
        tintColor: String = "neutral",
        isEnabled: Bool,
        actionID: String,
        requiredPermissions: [SDUIPermissionBadge] = []
    ) {
        self.type = "extension_header"
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.tintColor = tintColor
        self.isEnabled = isEnabled
        self.actionID = actionID
        self.requiredPermissions = requiredPermissions
    }
}

public struct SDUIPickerOption: Codable, Equatable, Sendable {
    public let id: String
    public let label: String

    public init(id: String, label: String) {
        self.id = id
        self.label = label
    }
}

public struct SDUIToggleRow: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let label: String
    public let subtitle: String?
    public let icon: String?
    public let isOn: Bool
    public let actionID: String
    public let infoText: String?
    public let isDisabled: Bool

    enum CodingKeys: String, CodingKey {
        case type, id, label, subtitle, icon
        case isOn = "is_on"
        case actionID = "action_id"
        case infoText = "info_text"
        case isDisabled = "is_disabled"
    }

    public init(
        id: String,
        label: String,
        subtitle: String? = nil,
        icon: String? = nil,
        isOn: Bool,
        actionID: String,
        infoText: String? = nil,
        isDisabled: Bool = false
    ) {
        self.type = "toggle"
        self.id = id
        self.label = label
        self.subtitle = subtitle
        self.icon = icon
        self.isOn = isOn
        self.actionID = actionID
        self.infoText = infoText
        self.isDisabled = isDisabled
    }
}

public struct SDUIPickerRow: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let label: String
    public let subtitle: String?
    public let icon: String?
    public let selectedID: String
    public let options: [SDUIPickerOption]
    public let pickerStyle: String
    public let actionID: String
    public let infoText: String?
    public let isDisabled: Bool

    enum CodingKeys: String, CodingKey {
        case type, id, label, subtitle, icon, options
        case selectedID = "selected_id"
        case pickerStyle = "picker_style"
        case actionID = "action_id"
        case infoText = "info_text"
        case isDisabled = "is_disabled"
    }

    public init(
        id: String,
        label: String,
        subtitle: String? = nil,
        icon: String? = nil,
        selectedID: String,
        options: [SDUIPickerOption],
        pickerStyle: String = "menu",
        actionID: String,
        infoText: String? = nil,
        isDisabled: Bool = false
    ) {
        self.type = "picker"
        self.id = id
        self.label = label
        self.subtitle = subtitle
        self.icon = icon
        self.selectedID = selectedID
        self.options = options
        self.pickerStyle = pickerStyle
        self.actionID = actionID
        self.infoText = infoText
        self.isDisabled = isDisabled
    }
}

public struct SDUICreditsCard: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let repositoryName: String
    public let repositoryURL: String
    public let author: String
    public let license: String
    public let attributionsActionID: String?

    enum CodingKeys: String, CodingKey {
        case type, id, author, license
        case repositoryName = "repository_name"
        case repositoryURL = "repository_url"
        case attributionsActionID = "attributions_action_id"
    }

    public init(
        id: String = "credits_card",
        repositoryName: String,
        repositoryURL: String,
        author: String,
        license: String,
        attributionsActionID: String? = nil
    ) {
        self.type = "credits_card"
        self.id = id
        self.repositoryName = repositoryName
        self.repositoryURL = repositoryURL
        self.author = author
        self.license = license
        self.attributionsActionID = attributionsActionID
    }
}

public enum SDUISettingsChild: Codable, Equatable, Sendable {
    case header(SDUIExtensionHeaderNode)
    case section(SDUISection)
    case toggle(SDUIToggleRow)
    case picker(SDUIPickerRow)
    case credits(SDUICreditsCard)

    public func encode(to encoder: Encoder) throws {
        switch self {
        case .header(let value): try value.encode(to: encoder)
        case .section(let value): try value.encode(to: encoder)
        case .toggle(let value): try value.encode(to: encoder)
        case .picker(let value): try value.encode(to: encoder)
        case .credits(let value): try value.encode(to: encoder)
        }
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: TypeKey.self)
        let typeName = try container.decode(String.self, forKey: .type)
        switch typeName {
        case "extension_header": self = .header(try SDUIExtensionHeaderNode(from: decoder))
        case "section": self = .section(try SDUISection(from: decoder))
        case "toggle": self = .toggle(try SDUIToggleRow(from: decoder))
        case "picker": self = .picker(try SDUIPickerRow(from: decoder))
        case "credits_card": self = .credits(try SDUICreditsCard(from: decoder))
        default:
            throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "Unknown node type \(typeName)")
        }
    }

    private enum TypeKey: String, CodingKey { case type }
}

public struct SDUISection: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let title: String?
    public let subtitle: String?
    public let footer: String?
    public let children: [SDUISettingsChild]

    public init(
        id: String,
        title: String? = nil,
        subtitle: String? = nil,
        footer: String? = nil,
        children: [SDUISettingsChild]
    ) {
        self.type = "section"
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.footer = footer
        self.children = children
    }
}

public struct SDUISettingsPage: Codable, Equatable, Sendable {
    public let type: String
    public let id: String
    public let axis: String
    public let alignment: String
    public let spacing: Double
    public let children: [SDUISettingsChild]

    public init(id: String, spacing: Double = 12, children: [SDUISettingsChild]) {
        self.type = "container"
        self.id = id
        self.axis = "vertical"
        self.alignment = "leading"
        self.spacing = spacing
        self.children = children
    }
}

public struct SDUIDockWidgetSpec: Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let iconName: String
    public let badgeText: String?

    enum CodingKeys: String, CodingKey {
        case id, title
        case iconName = "icon_name"
        case badgeText = "badge_text"
    }

    public init(id: String, title: String, iconName: String, badgeText: String? = nil) {
        self.id = id
        self.title = title
        self.iconName = iconName
        self.badgeText = badgeText
    }
}

public struct SDUISelectionActionSpec: Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let icon: String
    public let actionID: String

    enum CodingKeys: String, CodingKey {
        case id, title, icon
        case actionID = "action_id"
    }

    public init(id: String, title: String, icon: String, actionID: String) {
        self.id = id
        self.title = title
        self.icon = icon
        self.actionID = actionID
    }
}

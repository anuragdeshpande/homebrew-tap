import Foundation

public enum ExtensionSDUIAxis: String, Codable, Sendable {
    case vertical
    case horizontal
}

public enum ExtensionSDUIAlignment: String, Codable, Sendable {
    case leading
    case center
    case trailing
}

public enum ExtensionSDUITextStyle: String, Codable, Sendable {
    case body
    case title
    case headline
    case subheadline
    case caption
    case secondary
    case monospaced
}

public enum ExtensionSDUIButtonStyle: String, Codable, Sendable {
    case `default`
    case prominent
    case iconOnly = "icon_only"
    case destructive
    case secondary
    case bordered
    case plain
}

public enum ExtensionSDUILivingQRTheme: String, Codable, CaseIterable, Sendable {
    case cherryBlossom = "cherry_blossom"
    case coconutBeach = "coconut_beach"
    case classic = "classic"

    public init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self))?.lowercased() ?? "cherry_blossom"
        switch raw {
        case "coconut_beach", "coconutbeach", "coconut", "beach":
            self = .coconutBeach
        case "classic", "qr":
            self = .classic
        default:
            self = .cherryBlossom
        }
    }
}

public struct ExtensionSDUIImageSource: Codable, Equatable, Sendable {
    public let kind: String
    public let name: String?
    public let url: String?
    public let dataUrl: String?
    public let path: String?

    enum CodingKeys: String, CodingKey {
        case kind
        case name
        case url
        case dataUrl = "data_url"
        case path
    }

    public init(kind: String, name: String? = nil, url: String? = nil, dataUrl: String? = nil, path: String? = nil) {
        self.kind = kind
        self.name = name
        self.url = url
        self.dataUrl = dataUrl
        self.path = path
    }
}

public struct ExtensionSDUIPickerOption: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let icon: String?
    public let badge: String?
    public let isDisabled: Bool
    public let children: [ExtensionSDUIPickerOption]

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case label
        case subtitle
        case icon
        case badge
        case isDisabled = "is_disabled"
        case children
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        badge: String? = nil,
        isDisabled: Bool = false,
        children: [ExtensionSDUIPickerOption] = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.badge = badge
        self.isDisabled = isDisabled
        self.children = children
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        if let title = try container.decodeIfPresent(String.self, forKey: .title) {
            self.title = title
        } else {
            self.title = try container.decodeIfPresent(String.self, forKey: .label) ?? id
        }
        self.subtitle = try container.decodeIfPresent(String.self, forKey: .subtitle)
        self.icon = try container.decodeIfPresent(String.self, forKey: .icon)
        self.badge = try container.decodeIfPresent(String.self, forKey: .badge)
        self.isDisabled = try container.decodeIfPresent(Bool.self, forKey: .isDisabled) ?? false
        self.children = try container.decodeIfPresent([ExtensionSDUIPickerOption].self, forKey: .children) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encodeIfPresent(subtitle, forKey: .subtitle)
        try container.encodeIfPresent(icon, forKey: .icon)
        try container.encodeIfPresent(badge, forKey: .badge)
        if isDisabled {
            try container.encode(isDisabled, forKey: .isDisabled)
        }
        if !children.isEmpty {
            try container.encode(children, forKey: .children)
        }
    }
}

public enum ExtensionSDUIFormField: Codable, Equatable, Sendable {
    case textField(id: String, label: String, placeholder: String?, isSecure: Bool, isRequired: Bool)
    case toggle(id: String, label: String, isOn: Bool)
    case picker(id: String, label: String, options: [ExtensionSDUIPickerOption], selectedId: String)
    case datePicker(id: String, label: String, timestampSeconds: Int64?)

    enum CodingKeys: String, CodingKey {
        case type
        case id
        case label
        case placeholder
        case isSecure = "is_secure"
        case isRequired = "is_required"
        case isOn = "is_on"
        case camelIsOn = "isOn"
        case options
        case selectedId = "selected_id"
        case timestampSeconds = "timestamp_seconds"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        let id = try container.decode(String.self, forKey: .id)
        let label = try container.decode(String.self, forKey: .label)
        switch type {
        case "textField":
            let placeholder = try container.decodeIfPresent(String.self, forKey: .placeholder)
            let isSecure = try container.decodeIfPresent(Bool.self, forKey: .isSecure) ?? false
            let isRequired = try container.decodeIfPresent(Bool.self, forKey: .isRequired) ?? false
            self = .textField(id: id, label: label, placeholder: placeholder, isSecure: isSecure, isRequired: isRequired)
        case "toggle":
            let isOn = try container.decodeIfPresent(Bool.self, forKey: .isOn)
                ?? container.decodeIfPresent(Bool.self, forKey: .camelIsOn)
                ?? false
            self = .toggle(id: id, label: label, isOn: isOn)
        case "picker":
            let options = try container.decodeIfPresent([ExtensionSDUIPickerOption].self, forKey: .options) ?? []
            let selectedId = try container.decodeIfPresent(String.self, forKey: .selectedId) ?? ""
            self = .picker(id: id, label: label, options: options, selectedId: selectedId)
        case "datePicker":
            let timestampSeconds = try container.decodeIfPresent(Int64.self, forKey: .timestampSeconds)
            self = .datePicker(id: id, label: label, timestampSeconds: timestampSeconds)
        default:
            throw DecodingError.dataCorruptedError(forKey: .type, in: container, debugDescription: "Unknown field type: \(type)")
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .textField(let id, let label, let placeholder, let isSecure, let isRequired):
            try container.encode("textField", forKey: .type)
            try container.encode(id, forKey: .id)
            try container.encode(label, forKey: .label)
            try container.encodeIfPresent(placeholder, forKey: .placeholder)
            try container.encode(isSecure, forKey: .isSecure)
            try container.encode(isRequired, forKey: .isRequired)
        case .toggle(let id, let label, let isOn):
            try container.encode("toggle", forKey: .type)
            try container.encode(id, forKey: .id)
            try container.encode(label, forKey: .label)
            try container.encode(isOn, forKey: .isOn)
        case .picker(let id, let label, let options, let selectedId):
            try container.encode("picker", forKey: .type)
            try container.encode(id, forKey: .id)
            try container.encode(label, forKey: .label)
            try container.encode(options, forKey: .options)
            try container.encode(selectedId, forKey: .selectedId)
        case .datePicker(let id, let label, let timestampSeconds):
            try container.encode("datePicker", forKey: .type)
            try container.encode(id, forKey: .id)
            try container.encode(label, forKey: .label)
            try container.encodeIfPresent(timestampSeconds, forKey: .timestampSeconds)
        }
    }
}

public enum ExtensionSDUICallSpeaker: String, Codable, Equatable, Sendable {
    case local
    case remote
    case both
    case idle
}

public enum ExtensionSDUIWaveformColorMode: Codable, Equatable, Sendable {
    case solid(color: String)
    case gradient(primaryColor: String, secondaryColor: String)
    case callSplit(
        localSpeakerColor: String,
        remoteCallerColor: String,
        activeSpeaker: ExtensionSDUICallSpeaker,
        blendInactive: Double
    )

    enum CodingKeys: String, CodingKey {
        case kind
        case color
        case primaryColor = "primary_color"
        case secondaryColor = "secondary_color"
        case localSpeakerColor = "local_speaker_color"
        case remoteCallerColor = "remote_caller_color"
        case activeSpeaker = "active_speaker"
        case blendInactive = "blend_inactive"
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try container.decodeIfPresent(String.self, forKey: .kind) ?? "solid"
        switch kind {
        case "gradient":
            let primary = try container.decodeIfPresent(String.self, forKey: .primaryColor) ?? "#38BDF8"
            let secondary = try container.decodeIfPresent(String.self, forKey: .secondaryColor) ?? "#818CF8"
            self = .gradient(primaryColor: primary, secondaryColor: secondary)
        case "call_split":
            let local = try container.decodeIfPresent(String.self, forKey: .localSpeakerColor) ?? "#34D399"
            let remote = try container.decodeIfPresent(String.self, forKey: .remoteCallerColor) ?? "#60A5FA"
            let speaker = try container.decodeIfPresent(ExtensionSDUICallSpeaker.self, forKey: .activeSpeaker) ?? .both
            let blend = try container.decodeIfPresent(Double.self, forKey: .blendInactive) ?? 0.35
            self = .callSplit(
                localSpeakerColor: local,
                remoteCallerColor: remote,
                activeSpeaker: speaker,
                blendInactive: blend
            )
        default:
            let color = try container.decodeIfPresent(String.self, forKey: .color) ?? "#007AFF"
            self = .solid(color: color)
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .solid(let color):
            try container.encode("solid", forKey: .kind)
            try container.encode(color, forKey: .color)
        case .gradient(let primaryColor, let secondaryColor):
            try container.encode("gradient", forKey: .kind)
            try container.encode(primaryColor, forKey: .primaryColor)
            try container.encode(secondaryColor, forKey: .secondaryColor)
        case .callSplit(let localSpeakerColor, let remoteCallerColor, let activeSpeaker, let blendInactive):
            try container.encode("call_split", forKey: .kind)
            try container.encode(localSpeakerColor, forKey: .localSpeakerColor)
            try container.encode(remoteCallerColor, forKey: .remoteCallerColor)
            try container.encode(activeSpeaker, forKey: .activeSpeaker)
            try container.encode(blendInactive, forKey: .blendInactive)
        }
    }
}

public struct ExtensionSDUIPhotoGridItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let thumbnailPath: String
    public let dragFilePath: String?
    public let title: String?
    public let actionId: String?
    public let downloadActionId: String?

    enum CodingKeys: String, CodingKey {
        case id
        case thumbnailPath = "thumbnail_path"
        case camelThumbnailPath = "thumbnailPath"
        case dragFilePath = "drag_file_path"
        case camelDragFilePath = "dragFilePath"
        case title
        case actionId = "action_id"
        case camelActionId = "actionId"
        case downloadActionId = "download_action_id"
        case camelDownloadActionId = "downloadActionId"
    }

    public init(
        id: String,
        thumbnailPath: String,
        dragFilePath: String? = nil,
        title: String? = nil,
        actionId: String? = nil,
        downloadActionId: String? = nil
    ) {
        self.id = id
        self.thumbnailPath = thumbnailPath
        self.dragFilePath = dragFilePath
        self.title = title
        self.actionId = actionId
        self.downloadActionId = downloadActionId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        thumbnailPath = try c.decodeIfPresent(String.self, forKey: .thumbnailPath)
            ?? c.decodeIfPresent(String.self, forKey: .camelThumbnailPath)
            ?? ""
        dragFilePath = try c.decodeIfPresent(String.self, forKey: .dragFilePath)
            ?? c.decodeIfPresent(String.self, forKey: .camelDragFilePath)
        title = try c.decodeIfPresent(String.self, forKey: .title)
        actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
        downloadActionId = try c.decodeIfPresent(String.self, forKey: .downloadActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelDownloadActionId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(thumbnailPath, forKey: .thumbnailPath)
        try c.encodeIfPresent(dragFilePath, forKey: .dragFilePath)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encodeIfPresent(actionId, forKey: .actionId)
        try c.encodeIfPresent(downloadActionId, forKey: .downloadActionId)
    }
}

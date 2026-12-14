import Foundation

/// Generic, device-agnostic overlay surface spec emitted by an extension via `set_keymap_overlay`
/// to display any `ExtensionSDUIKeyMapPayload` interactively on screen.
public struct ExtensionKeyMapOverlaySpec: Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let iconName: String?
    public let breadcrumb: [String]
    public let canGoBack: Bool
    public let backActionId: String?
    public let dismissActionId: String?
    public let keyMap: ExtensionSDUIKeyMapPayload
    public let placement: String?
    public let pinned: Bool
    public let physicalWidthMM: Double?
    public let physicalHeightMM: Double?
    public let popoverEdge: String?
    public let titlePlacement: String?
    public let batteryPercent: Int?
    public let isCharging: Bool?

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, breadcrumb, placement, pinned
        case iconName = "icon_name"
        case camelIconName = "iconName"
        case canGoBack = "can_go_back"
        case camelCanGoBack = "canGoBack"
        case backActionId = "back_action_id"
        case camelBackActionId = "backActionId"
        case dismissActionId = "dismiss_action_id"
        case camelDismissActionId = "dismissActionId"
        case keyMap = "key_map"
        case camelKeyMap = "keyMap"
        case physicalWidthMM = "physical_width_mm"
        case camelPhysicalWidthMM = "physicalWidthMM"
        case physicalHeightMM = "physical_height_mm"
        case camelPhysicalHeightMM = "physicalHeightMM"
        case popoverEdge = "popover_edge"
        case camelPopoverEdge = "popoverEdge"
        case titlePlacement = "title_placement"
        case camelTitlePlacement = "titlePlacement"
        case batteryPercent = "battery_percent"
        case camelBatteryPercent = "batteryPercent"
        case isCharging = "is_charging"
        case camelIsCharging = "isCharging"
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        iconName: String? = nil,
        breadcrumb: [String] = [],
        canGoBack: Bool = false,
        backActionId: String? = nil,
        dismissActionId: String? = nil,
        keyMap: ExtensionSDUIKeyMapPayload,
        placement: String? = nil,
        pinned: Bool = false,
        physicalWidthMM: Double? = nil,
        physicalHeightMM: Double? = nil,
        popoverEdge: String? = nil,
        titlePlacement: String? = nil,
        batteryPercent: Int? = nil,
        isCharging: Bool? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.breadcrumb = breadcrumb
        self.canGoBack = canGoBack
        self.backActionId = backActionId
        self.dismissActionId = dismissActionId
        self.keyMap = keyMap
        self.placement = placement
        self.pinned = pinned
        self.physicalWidthMM = physicalWidthMM
        self.physicalHeightMM = physicalHeightMM
        self.popoverEdge = popoverEdge
        self.titlePlacement = titlePlacement
        self.batteryPercent = batteryPercent
        self.isCharging = isCharging
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? id
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        iconName = try c.decodeIfPresent(String.self, forKey: .iconName)
            ?? c.decodeIfPresent(String.self, forKey: .camelIconName)
        breadcrumb = try c.decodeIfPresent([String].self, forKey: .breadcrumb) ?? []
        canGoBack = try c.decodeIfPresent(Bool.self, forKey: .canGoBack)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanGoBack)
            ?? false
        backActionId = try c.decodeIfPresent(String.self, forKey: .backActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelBackActionId)
        dismissActionId = try c.decodeIfPresent(String.self, forKey: .dismissActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelDismissActionId)
        if let snake = try c.decodeIfPresent(ExtensionSDUIKeyMapPayload.self, forKey: .keyMap) {
            keyMap = snake
        } else {
            keyMap = try c.decode(ExtensionSDUIKeyMapPayload.self, forKey: .camelKeyMap)
        }
        placement = try c.decodeIfPresent(String.self, forKey: .placement)
        pinned = try c.decodeIfPresent(Bool.self, forKey: .pinned) ?? false
        physicalWidthMM = try c.decodeIfPresent(Double.self, forKey: .physicalWidthMM)
            ?? c.decodeIfPresent(Double.self, forKey: .camelPhysicalWidthMM)
        physicalHeightMM = try c.decodeIfPresent(Double.self, forKey: .physicalHeightMM)
            ?? c.decodeIfPresent(Double.self, forKey: .camelPhysicalHeightMM)
        popoverEdge = try c.decodeIfPresent(String.self, forKey: .popoverEdge)
            ?? c.decodeIfPresent(String.self, forKey: .camelPopoverEdge)
        titlePlacement = try c.decodeIfPresent(String.self, forKey: .titlePlacement)
            ?? c.decodeIfPresent(String.self, forKey: .camelTitlePlacement)
        batteryPercent = try c.decodeIfPresent(Int.self, forKey: .batteryPercent)
            ?? c.decodeIfPresent(Int.self, forKey: .camelBatteryPercent)
        isCharging = try c.decodeIfPresent(Bool.self, forKey: .isCharging)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsCharging)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(iconName, forKey: .iconName)
        if !breadcrumb.isEmpty { try c.encode(breadcrumb, forKey: .breadcrumb) }
        if canGoBack { try c.encode(canGoBack, forKey: .canGoBack) }
        try c.encodeIfPresent(backActionId, forKey: .backActionId)
        try c.encodeIfPresent(dismissActionId, forKey: .dismissActionId)
        try c.encode(keyMap, forKey: .keyMap)
        try c.encodeIfPresent(placement, forKey: .placement)
        if pinned { try c.encode(pinned, forKey: .pinned) }
        try c.encodeIfPresent(physicalWidthMM, forKey: .physicalWidthMM)
        try c.encodeIfPresent(physicalHeightMM, forKey: .physicalHeightMM)
        try c.encodeIfPresent(popoverEdge, forKey: .popoverEdge)
        try c.encodeIfPresent(titlePlacement, forKey: .titlePlacement)
        try c.encodeIfPresent(batteryPercent, forKey: .batteryPercent)
        try c.encodeIfPresent(isCharging, forKey: .isCharging)
    }
}

/// Radial Ring target declared by an extension via `set_ring_targets`.
public struct ExtensionRingTargetSpec: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let icon: String?
    public let hotkey: String?

    public init(id: String, title: String, icon: String? = nil, hotkey: String? = nil) {
        self.id = id
        self.title = title
        self.icon = icon
        self.hotkey = hotkey
    }
}

import Foundation

/// Physical control category for generic interactive device maps.
public enum ExtensionSDUIKeyMapControlKind: String, Codable, Equatable, Sendable {
    case button
    case rotaryEncoder = "rotary_encoder"
    case touchSurface = "touch_surface"

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        switch raw {
        case "button": self = .button
        case "rotary_encoder", "rotaryEncoder": self = .rotaryEncoder
        case "touch_surface", "touchSurface": self = .touchSurface
        default: self = .button
        }
    }
}

/// Visual shape for a control rendered inside `interactive_key_map`.
public enum ExtensionSDUIKeyMapControlShape: String, Codable, Equatable, Sendable {
    case roundedRect = "rounded_rect"
    case circle
    case ring
    case strip

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        switch raw {
        case "rounded_rect", "roundedRect": self = .roundedRect
        case "circle": self = .circle
        case "ring": self = .ring
        case "strip": self = .strip
        default: self = .roundedRect
        }
    }
}

/// Tabbed section displayed inside a contextual key-binding popover anchored to a control.
public struct ExtensionSDUIKeyMapPopoverTab: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let icon: String?
    public let nodes: [ExtensionSDUINode]

    public init(
        id: String,
        title: String,
        icon: String? = nil,
        nodes: [ExtensionSDUINode]
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.nodes = nodes
    }
}

/// Normalized 0.0–1.0 control item rendered inside an `interactive_key_map` canvas.
public struct ExtensionSDUIKeyMapControl: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let label: String
    public let sublabel: String?
    public let kind: ExtensionSDUIKeyMapControlKind
    public let shape: ExtensionSDUIKeyMapControlShape
    public let x: Double
    public let y: Double
    public let width: Double
    public let height: Double
    public let isSelected: Bool
    public let isActive: Bool
    public let badge: String?
    public let actionId: String?
    public let iconName: String?
    public let isFolder: Bool
    public let hasTactileDot: Bool
    public let popoverClearActionId: String?
    public let popoverClearTooltip: String?
    public let doubleClickActionId: String?
    public let activeDirection: String?
    public let rotationDegrees: Double?
    public let popoverTitle: String?
    public let popoverTabs: [ExtensionSDUIKeyMapPopoverTab]?
    public let previewRgbB64: String?
    public let previewSizePx: Int?

    enum CodingKeys: String, CodingKey {
        case id, label, sublabel, kind, shape, x, y, width, height, badge
        case isSelected = "is_selected"
        case camelIsSelected = "isSelected"
        case isActive = "is_active"
        case camelIsActive = "isActive"
        case actionId = "action_id"
        case camelActionId = "actionId"
        case iconName = "icon_name"
        case camelIconName = "iconName"
        case isFolder = "is_folder"
        case camelIsFolder = "isFolder"
        case hasTactileDot = "has_tactile_dot"
        case camelHasTactileDot = "hasTactileDot"
        case popoverClearActionId = "popover_clear_action_id"
        case camelPopoverClearActionId = "popoverClearActionId"
        case popoverClearTooltip = "popover_clear_tooltip"
        case camelPopoverClearTooltip = "popoverClearTooltip"
        case doubleClickActionId = "double_click_action_id"
        case camelDoubleClickActionId = "doubleClickActionId"
        case activeDirection = "active_direction"
        case camelActiveDirection = "activeDirection"
        case rotationDegrees = "rotation_degrees"
        case camelRotationDegrees = "rotationDegrees"
        case popoverTitle = "popover_title"
        case camelPopoverTitle = "popoverTitle"
        case popoverTabs = "popover_tabs"
        case camelPopoverTabs = "popoverTabs"
        case previewRgbB64 = "preview_rgb_b64"
        case camelPreviewRgbB64 = "previewRgbB64"
        case previewSizePx = "preview_size_px"
        case camelPreviewSizePx = "previewSizePx"
    }

    public init(
        id: String,
        label: String,
        sublabel: String? = nil,
        kind: ExtensionSDUIKeyMapControlKind = .button,
        shape: ExtensionSDUIKeyMapControlShape = .roundedRect,
        x: Double,
        y: Double,
        width: Double,
        height: Double,
        isSelected: Bool = false,
        isActive: Bool = false,
        badge: String? = nil,
        actionId: String? = nil,
        iconName: String? = nil,
        isFolder: Bool = false,
        hasTactileDot: Bool = false,
        popoverClearActionId: String? = nil,
        popoverClearTooltip: String? = nil,
        doubleClickActionId: String? = nil,
        activeDirection: String? = nil,
        rotationDegrees: Double? = nil,
        popoverTitle: String? = nil,
        popoverTabs: [ExtensionSDUIKeyMapPopoverTab]? = nil,
        previewRgbB64: String? = nil,
        previewSizePx: Int? = nil
    ) {
        self.id = id
        self.label = label
        self.sublabel = sublabel
        self.kind = kind
        self.shape = shape
        self.x = x
        self.y = y
        self.width = width
        self.height = height
        self.isSelected = isSelected
        self.isActive = isActive
        self.badge = badge
        self.actionId = actionId
        self.iconName = iconName
        self.isFolder = isFolder
        self.hasTactileDot = hasTactileDot
        self.popoverClearActionId = popoverClearActionId
        self.popoverClearTooltip = popoverClearTooltip
        self.doubleClickActionId = doubleClickActionId
        self.activeDirection = activeDirection
        self.rotationDegrees = rotationDegrees
        self.popoverTitle = popoverTitle
        self.popoverTabs = popoverTabs
        self.previewRgbB64 = previewRgbB64
        self.previewSizePx = previewSizePx
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        label = try c.decodeIfPresent(String.self, forKey: .label) ?? id
        sublabel = try c.decodeIfPresent(String.self, forKey: .sublabel)
        kind = try c.decodeIfPresent(ExtensionSDUIKeyMapControlKind.self, forKey: .kind) ?? .button
        shape = try c.decodeIfPresent(ExtensionSDUIKeyMapControlShape.self, forKey: .shape) ?? .roundedRect
        x = try c.decodeIfPresent(Double.self, forKey: .x) ?? 0.0
        y = try c.decodeIfPresent(Double.self, forKey: .y) ?? 0.0
        width = try c.decodeIfPresent(Double.self, forKey: .width) ?? 0.1
        height = try c.decodeIfPresent(Double.self, forKey: .height) ?? 0.1
        isSelected = try c.decodeIfPresent(Bool.self, forKey: .isSelected)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsSelected)
            ?? false
        isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsActive)
            ?? false
        badge = try c.decodeIfPresent(String.self, forKey: .badge)
        actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
        iconName = try c.decodeIfPresent(String.self, forKey: .iconName)
            ?? c.decodeIfPresent(String.self, forKey: .camelIconName)
        isFolder = try c.decodeIfPresent(Bool.self, forKey: .isFolder)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsFolder)
            ?? false
        hasTactileDot = try c.decodeIfPresent(Bool.self, forKey: .hasTactileDot)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelHasTactileDot)
            ?? false
        popoverClearActionId = try c.decodeIfPresent(String.self, forKey: .popoverClearActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelPopoverClearActionId)
        popoverClearTooltip = try c.decodeIfPresent(String.self, forKey: .popoverClearTooltip)
            ?? c.decodeIfPresent(String.self, forKey: .camelPopoverClearTooltip)
        doubleClickActionId = try c.decodeIfPresent(String.self, forKey: .doubleClickActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelDoubleClickActionId)
        activeDirection = try c.decodeIfPresent(String.self, forKey: .activeDirection)
            ?? c.decodeIfPresent(String.self, forKey: .camelActiveDirection)
        rotationDegrees = try c.decodeIfPresent(Double.self, forKey: .rotationDegrees)
            ?? c.decodeIfPresent(Double.self, forKey: .camelRotationDegrees)
        popoverTitle = try c.decodeIfPresent(String.self, forKey: .popoverTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelPopoverTitle)
        popoverTabs = try c.decodeIfPresent([ExtensionSDUIKeyMapPopoverTab].self, forKey: .popoverTabs)
            ?? c.decodeIfPresent([ExtensionSDUIKeyMapPopoverTab].self, forKey: .camelPopoverTabs)
        previewRgbB64 = try c.decodeIfPresent(String.self, forKey: .previewRgbB64)
            ?? c.decodeIfPresent(String.self, forKey: .camelPreviewRgbB64)
        previewSizePx = try c.decodeIfPresent(Int.self, forKey: .previewSizePx)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPreviewSizePx)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(label, forKey: .label)
        try c.encodeIfPresent(sublabel, forKey: .sublabel)
        try c.encode(kind, forKey: .kind)
        try c.encode(shape, forKey: .shape)
        try c.encode(x, forKey: .x)
        try c.encode(y, forKey: .y)
        try c.encode(width, forKey: .width)
        try c.encode(height, forKey: .height)
        if isSelected { try c.encode(isSelected, forKey: .isSelected) }
        if isActive { try c.encode(isActive, forKey: .isActive) }
        try c.encodeIfPresent(badge, forKey: .badge)
        try c.encodeIfPresent(actionId, forKey: .actionId)
        try c.encodeIfPresent(iconName, forKey: .iconName)
        if isFolder { try c.encode(isFolder, forKey: .isFolder) }
        if hasTactileDot { try c.encode(hasTactileDot, forKey: .hasTactileDot) }
        try c.encodeIfPresent(popoverClearActionId, forKey: .popoverClearActionId)
        try c.encodeIfPresent(popoverClearTooltip, forKey: .popoverClearTooltip)
        try c.encodeIfPresent(doubleClickActionId, forKey: .doubleClickActionId)
        try c.encodeIfPresent(activeDirection, forKey: .activeDirection)
        try c.encodeIfPresent(rotationDegrees, forKey: .rotationDegrees)
        try c.encodeIfPresent(popoverTitle, forKey: .popoverTitle)
        try c.encodeIfPresent(popoverTabs, forKey: .popoverTabs)
        try c.encodeIfPresent(previewRgbB64, forKey: .previewRgbB64)
        try c.encodeIfPresent(previewSizePx, forKey: .previewSizePx)
    }
}

/// Multi-page strip metadata rendered alongside an editor `interactive_key_map`.
public struct ExtensionSDUIKeyMapPager: Codable, Equatable, Sendable {
    public let currentPage: Int
    public let pageCount: Int
    public let pageTitles: [String]
    public let selectPageActionPrefix: String?
    public let prevPageActionId: String?
    public let nextPageActionId: String?
    public let reorderPageActionPrefix: String?

    enum CodingKeys: String, CodingKey {
        case currentPage = "current_page"
        case camelCurrentPage = "currentPage"
        case pageCount = "page_count"
        case camelPageCount = "pageCount"
        case pageTitles = "page_titles"
        case camelPageTitles = "pageTitles"
        case selectPageActionPrefix = "select_page_action_prefix"
        case camelSelectPageActionPrefix = "selectPageActionPrefix"
        case prevPageActionId = "prev_page_action_id"
        case camelPrevPageActionId = "prevPageActionId"
        case nextPageActionId = "next_page_action_id"
        case camelNextPageActionId = "nextPageActionId"
        case reorderPageActionPrefix = "reorder_page_action_prefix"
        case camelReorderPageActionPrefix = "reorderPageActionPrefix"
    }

    public init(
        currentPage: Int,
        pageCount: Int,
        pageTitles: [String] = [],
        selectPageActionPrefix: String? = nil,
        prevPageActionId: String? = nil,
        nextPageActionId: String? = nil,
        reorderPageActionPrefix: String? = nil
    ) {
        self.currentPage = currentPage
        self.pageCount = pageCount
        self.pageTitles = pageTitles
        self.selectPageActionPrefix = selectPageActionPrefix
        self.prevPageActionId = prevPageActionId
        self.nextPageActionId = nextPageActionId
        self.reorderPageActionPrefix = reorderPageActionPrefix
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        currentPage = try c.decodeIfPresent(Int.self, forKey: .currentPage)
            ?? c.decodeIfPresent(Int.self, forKey: .camelCurrentPage)
            ?? 0
        pageCount = try c.decodeIfPresent(Int.self, forKey: .pageCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPageCount)
            ?? 1
        pageTitles = try c.decodeIfPresent([String].self, forKey: .pageTitles)
            ?? c.decodeIfPresent([String].self, forKey: .camelPageTitles)
            ?? []
        selectPageActionPrefix = try c.decodeIfPresent(String.self, forKey: .selectPageActionPrefix)
            ?? c.decodeIfPresent(String.self, forKey: .camelSelectPageActionPrefix)
        prevPageActionId = try c.decodeIfPresent(String.self, forKey: .prevPageActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelPrevPageActionId)
        nextPageActionId = try c.decodeIfPresent(String.self, forKey: .nextPageActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelNextPageActionId)
        reorderPageActionPrefix = try c.decodeIfPresent(String.self, forKey: .reorderPageActionPrefix)
            ?? c.decodeIfPresent(String.self, forKey: .camelReorderPageActionPrefix)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(currentPage, forKey: .currentPage)
        try c.encode(pageCount, forKey: .pageCount)
        try c.encode(pageTitles, forKey: .pageTitles)
        try c.encodeIfPresent(selectPageActionPrefix, forKey: .selectPageActionPrefix)
        try c.encodeIfPresent(prevPageActionId, forKey: .prevPageActionId)
        try c.encodeIfPresent(nextPageActionId, forKey: .nextPageActionId)
        try c.encodeIfPresent(reorderPageActionPrefix, forKey: .reorderPageActionPrefix)
    }
}

/// Generic visual hardware layout node rendering clickable buttons, dials, and touch strips.
public struct ExtensionSDUIKeyMapPayload: Codable, Equatable, Sendable {
    public let title: String?
    public let subtitle: String?
    public let chassisStyle: String?
    public let aspectRatio: Double
    public let orientationDegrees: Int
    public let showAllLabels: Bool
    public let appearanceKey: String?
    public let navigationContextKey: String?
    public let pager: ExtensionSDUIKeyMapPager?
    public let batteryPercent: Int?
    public let isCharging: Bool?
    public let controls: [ExtensionSDUIKeyMapControl]

    enum CodingKeys: String, CodingKey {
        case title, subtitle, pager, controls
        case chassisStyle = "chassis_style"
        case camelChassisStyle = "chassisStyle"
        case aspectRatio = "aspect_ratio"
        case camelAspectRatio = "aspectRatio"
        case orientationDegrees = "orientation_degrees"
        case camelOrientationDegrees = "orientationDegrees"
        case showAllLabels = "show_all_labels"
        case camelShowAllLabels = "showAllLabels"
        case appearanceKey = "appearance_key"
        case camelAppearanceKey = "appearanceKey"
        case navigationContextKey = "navigation_context_key"
        case camelNavigationContextKey = "navigationContextKey"
        case batteryPercent = "battery_percent"
        case camelBatteryPercent = "batteryPercent"
        case isCharging = "is_charging"
        case camelIsCharging = "isCharging"
    }

    public init(
        title: String? = nil,
        subtitle: String? = nil,
        chassisStyle: String? = nil,
        aspectRatio: Double = 2.0,
        orientationDegrees: Int = 0,
        showAllLabels: Bool = true,
        appearanceKey: String? = nil,
        navigationContextKey: String? = nil,
        pager: ExtensionSDUIKeyMapPager? = nil,
        batteryPercent: Int? = nil,
        isCharging: Bool? = nil,
        controls: [ExtensionSDUIKeyMapControl]
    ) {
        self.title = title
        self.subtitle = subtitle
        self.chassisStyle = chassisStyle
        self.aspectRatio = aspectRatio
        self.orientationDegrees = orientationDegrees
        self.showAllLabels = showAllLabels
        self.appearanceKey = appearanceKey
        self.navigationContextKey = navigationContextKey
        self.pager = pager
        self.batteryPercent = batteryPercent
        self.isCharging = isCharging
        self.controls = controls
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(String.self, forKey: .title)
        subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        chassisStyle = try c.decodeIfPresent(String.self, forKey: .chassisStyle)
            ?? c.decodeIfPresent(String.self, forKey: .camelChassisStyle)
        aspectRatio = try c.decodeIfPresent(Double.self, forKey: .aspectRatio)
            ?? c.decodeIfPresent(Double.self, forKey: .camelAspectRatio)
            ?? 2.0
        orientationDegrees = try c.decodeIfPresent(Int.self, forKey: .orientationDegrees)
            ?? c.decodeIfPresent(Int.self, forKey: .camelOrientationDegrees)
            ?? 0
        showAllLabels = try c.decodeIfPresent(Bool.self, forKey: .showAllLabels)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelShowAllLabels)
            ?? true
        appearanceKey = try c.decodeIfPresent(String.self, forKey: .appearanceKey)
            ?? c.decodeIfPresent(String.self, forKey: .camelAppearanceKey)
        navigationContextKey = try c.decodeIfPresent(String.self, forKey: .navigationContextKey)
            ?? c.decodeIfPresent(String.self, forKey: .camelNavigationContextKey)
        pager = try c.decodeIfPresent(ExtensionSDUIKeyMapPager.self, forKey: .pager)
        batteryPercent = try c.decodeIfPresent(Int.self, forKey: .batteryPercent)
            ?? c.decodeIfPresent(Int.self, forKey: .camelBatteryPercent)
        isCharging = try c.decodeIfPresent(Bool.self, forKey: .isCharging)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsCharging)
        controls = try c.decodeIfPresent([ExtensionSDUIKeyMapControl].self, forKey: .controls) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(chassisStyle, forKey: .chassisStyle)
        try c.encode(aspectRatio, forKey: .aspectRatio)
        try c.encode(orientationDegrees, forKey: .orientationDegrees)
        try c.encode(showAllLabels, forKey: .showAllLabels)
        try c.encodeIfPresent(appearanceKey, forKey: .appearanceKey)
        try c.encodeIfPresent(navigationContextKey, forKey: .navigationContextKey)
        try c.encodeIfPresent(pager, forKey: .pager)
        try c.encodeIfPresent(batteryPercent, forKey: .batteryPercent)
        try c.encodeIfPresent(isCharging, forKey: .isCharging)
        try c.encode(controls, forKey: .controls)
    }
}

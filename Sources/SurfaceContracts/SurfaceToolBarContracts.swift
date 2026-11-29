import Foundation

/// A single interactive tool button rendered inside a Surface HUD tool bar or Dock Widget tool slot.
public struct ExtensionSDUIToolSlotItem: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let icon: String
    public let label: String
    public let actionId: String
    public let isActive: Bool
    public let isDestructive: Bool
    public let isDisabled: Bool
    public let activeTintHex: String?
    public let badgeText: String?

    enum CodingKeys: String, CodingKey {
        case id
        case icon
        case label
        case actionId = "action_id"
        case camelActionId = "actionId"
        case isActive = "is_active"
        case camelIsActive = "isActive"
        case isDestructive = "is_destructive"
        case camelIsDestructive = "isDestructive"
        case isDisabled = "is_disabled"
        case camelIsDisabled = "isDisabled"
        case activeTintHex = "active_tint_hex"
        case camelActiveTintHex = "activeTintHex"
        case badgeText = "badge_text"
        case camelBadgeText = "badgeText"
    }

    public init(
        id: String,
        icon: String,
        label: String,
        actionId: String,
        isActive: Bool = false,
        isDestructive: Bool = false,
        isDisabled: Bool = false,
        activeTintHex: String? = nil,
        badgeText: String? = nil
    ) {
        self.id = id
        self.icon = icon
        self.label = label
        self.actionId = actionId
        self.isActive = isActive
        self.isDestructive = isDestructive
        self.isDisabled = isDisabled
        self.activeTintHex = activeTintHex
        self.badgeText = badgeText
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.icon = try c.decode(String.self, forKey: .icon)
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? id
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
            ?? id
        self.isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsActive)
            ?? false
        self.isDestructive = try c.decodeIfPresent(Bool.self, forKey: .isDestructive)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsDestructive)
            ?? false
        self.isDisabled = try c.decodeIfPresent(Bool.self, forKey: .isDisabled)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsDisabled)
            ?? false
        self.activeTintHex = try c.decodeIfPresent(String.self, forKey: .activeTintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelActiveTintHex)
        self.badgeText = try c.decodeIfPresent(String.self, forKey: .badgeText)
            ?? c.decodeIfPresent(String.self, forKey: .camelBadgeText)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(icon, forKey: .icon)
        try c.encode(label, forKey: .label)
        try c.encode(actionId, forKey: .actionId)
        if isActive { try c.encode(isActive, forKey: .isActive) }
        if isDestructive { try c.encode(isDestructive, forKey: .isDestructive) }
        if isDisabled { try c.encode(isDisabled, forKey: .isDisabled) }
        try c.encodeIfPresent(activeTintHex, forKey: .activeTintHex)
        try c.encodeIfPresent(badgeText, forKey: .badgeText)
    }
}

/// Payload for `ExtensionSDUINode.toolBar` — renders a centered row of interactive Liquid Glass
/// tool buttons inside the unified Surface partial-expansion drawer (Notch, Island, Pill) or a Dock Widget.
public struct ExtensionSDUIToolBarPayload: Codable, Equatable, Hashable, Sendable {
    public let items: [ExtensionSDUIToolSlotItem]
    public let subtitle: String?
    public let bannerText: String?
    public let bannerIcon: String?
    public let bannerTone: String?
    public let layoutStyle: String?

    enum CodingKeys: String, CodingKey {
        case items
        case subtitle
        case bannerText = "banner_text"
        case camelBannerText = "bannerText"
        case bannerIcon = "banner_icon"
        case camelBannerIcon = "bannerIcon"
        case bannerTone = "banner_tone"
        case camelBannerTone = "bannerTone"
        case layoutStyle = "layout_style"
        case camelLayoutStyle = "layoutStyle"
    }

    public init(
        items: [ExtensionSDUIToolSlotItem],
        subtitle: String? = nil,
        bannerText: String? = nil,
        bannerIcon: String? = nil,
        bannerTone: String? = nil,
        layoutStyle: String? = nil
    ) {
        self.items = items
        self.subtitle = subtitle
        self.bannerText = bannerText
        self.bannerIcon = bannerIcon
        self.bannerTone = bannerTone
        self.layoutStyle = layoutStyle
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.items = try c.decodeIfPresent([ExtensionSDUIToolSlotItem].self, forKey: .items) ?? []
        self.subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        self.bannerText = try c.decodeIfPresent(String.self, forKey: .bannerText)
            ?? c.decodeIfPresent(String.self, forKey: .camelBannerText)
        self.bannerIcon = try c.decodeIfPresent(String.self, forKey: .bannerIcon)
            ?? c.decodeIfPresent(String.self, forKey: .camelBannerIcon)
        self.bannerTone = try c.decodeIfPresent(String.self, forKey: .bannerTone)
            ?? c.decodeIfPresent(String.self, forKey: .camelBannerTone)
        self.layoutStyle = try c.decodeIfPresent(String.self, forKey: .layoutStyle)
            ?? c.decodeIfPresent(String.self, forKey: .camelLayoutStyle)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(items, forKey: .items)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encodeIfPresent(bannerText, forKey: .bannerText)
        try c.encodeIfPresent(bannerIcon, forKey: .bannerIcon)
        try c.encodeIfPresent(bannerTone, forKey: .bannerTone)
        try c.encodeIfPresent(layoutStyle, forKey: .layoutStyle)
    }
}

/// Payload for `ExtensionSDUINode.liveTimer` — renders a host-ticked elapsed timer anchored to a
/// Unix epoch timestamp so ongoing sessions tick smoothly without 1Hz IPC chatter.
public struct ExtensionSDUILiveTimerPayload: Codable, Equatable, Hashable, Sendable {
    public let startedAtEpochSeconds: Double
    public let icon: String?
    public let tintHex: String?
    public let showsHoursWhenZero: Bool
    public let endsAtEpochSeconds: Double?
    public let fontSize: Double?

    enum CodingKeys: String, CodingKey {
        case startedAtEpochSeconds = "started_at_epoch_seconds"
        case camelStartedAtEpochSeconds = "startedAtEpochSeconds"
        case icon
        case tintHex = "tint_hex"
        case camelTintHex = "tintHex"
        case showsHoursWhenZero = "shows_hours_when_zero"
        case camelShowsHoursWhenZero = "showsHoursWhenZero"
        case endsAtEpochSeconds = "ends_at_epoch_seconds"
        case camelEndsAtEpochSeconds = "endsAtEpochSeconds"
        case fontSize = "font_size"
        case camelFontSize = "fontSize"
    }

    public init(
        startedAtEpochSeconds: Double,
        icon: String? = nil,
        tintHex: String? = nil,
        showsHoursWhenZero: Bool = false,
        endsAtEpochSeconds: Double? = nil,
        fontSize: Double? = nil
    ) {
        self.startedAtEpochSeconds = startedAtEpochSeconds
        self.icon = icon
        self.tintHex = tintHex
        self.showsHoursWhenZero = showsHoursWhenZero
        self.endsAtEpochSeconds = endsAtEpochSeconds
        self.fontSize = fontSize
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.startedAtEpochSeconds = try c.decodeIfPresent(Double.self, forKey: .startedAtEpochSeconds)
            ?? c.decodeIfPresent(Double.self, forKey: .camelStartedAtEpochSeconds)
            ?? Date().timeIntervalSince1970
        self.icon = try c.decodeIfPresent(String.self, forKey: .icon)
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
        self.showsHoursWhenZero = try c.decodeIfPresent(Bool.self, forKey: .showsHoursWhenZero)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelShowsHoursWhenZero)
            ?? false
        self.endsAtEpochSeconds = try c.decodeIfPresent(Double.self, forKey: .endsAtEpochSeconds)
            ?? c.decodeIfPresent(Double.self, forKey: .camelEndsAtEpochSeconds)
        self.fontSize = try c.decodeIfPresent(Double.self, forKey: .fontSize)
            ?? c.decodeIfPresent(Double.self, forKey: .camelFontSize)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(startedAtEpochSeconds, forKey: .startedAtEpochSeconds)
        try c.encodeIfPresent(icon, forKey: .icon)
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
        if showsHoursWhenZero {
            try c.encode(showsHoursWhenZero, forKey: .showsHoursWhenZero)
        }
        try c.encodeIfPresent(endsAtEpochSeconds, forKey: .endsAtEpochSeconds)
        try c.encodeIfPresent(fontSize, forKey: .fontSize)
    }
}

/// Payload for `ExtensionSDUINode.waveformTile` — renders an animated audio waveform at explicit
/// dimensions, optionally styled as a rounded-square artwork tile with a bottom-right app/icon subscript badge.
public struct ExtensionSDUIWaveformTilePayload: Codable, Equatable, Sendable {
    public let bars: [Double]
    public let colorMode: ExtensionSDUIWaveformColorMode
    public let barWidth: Double?
    public let barSpacing: Double
    public let cornerRadius: Double
    public let animated: Bool
    public let width: Double?
    public let height: Double?
    public let backgroundTintHex: String?
    public let tileCornerRadius: Double?
    public let badgeIcon: ExtensionSDUIImageSource?
    public let badgeSize: Double?
    public let overlayTimer: ExtensionSDUILiveTimerPayload?

    enum CodingKeys: String, CodingKey {
        case bars
        case colorMode = "color_mode"
        case camelColorMode = "colorMode"
        case barWidth = "bar_width"
        case camelBarWidth = "barWidth"
        case barSpacing = "bar_spacing"
        case camelBarSpacing = "barSpacing"
        case cornerRadius = "corner_radius"
        case camelCornerRadius = "cornerRadius"
        case animated
        case width
        case height
        case backgroundTintHex = "background_tint_hex"
        case camelBackgroundTintHex = "backgroundTintHex"
        case tileCornerRadius = "tile_corner_radius"
        case camelTileCornerRadius = "tileCornerRadius"
        case badgeIcon = "badge_icon"
        case camelBadgeIcon = "badgeIcon"
        case badgeSize = "badge_size"
        case camelBadgeSize = "badgeSize"
        case overlayTimer = "overlay_timer"
        case camelOverlayTimer = "overlayTimer"
    }

    public init(
        bars: [Double],
        colorMode: ExtensionSDUIWaveformColorMode = .solid(color: "#4AF569"),
        barWidth: Double? = nil,
        barSpacing: Double = 1.6,
        cornerRadius: Double = 1.0,
        animated: Bool = true,
        width: Double? = nil,
        height: Double? = nil,
        backgroundTintHex: String? = nil,
        tileCornerRadius: Double? = nil,
        badgeIcon: ExtensionSDUIImageSource? = nil,
        badgeSize: Double? = nil,
        overlayTimer: ExtensionSDUILiveTimerPayload? = nil
    ) {
        self.bars = bars
        self.colorMode = colorMode
        self.barWidth = barWidth
        self.barSpacing = barSpacing
        self.cornerRadius = cornerRadius
        self.animated = animated
        self.width = width
        self.height = height
        self.backgroundTintHex = backgroundTintHex
        self.tileCornerRadius = tileCornerRadius
        self.badgeIcon = badgeIcon
        self.badgeSize = badgeSize
        self.overlayTimer = overlayTimer
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.bars = try c.decodeIfPresent([Double].self, forKey: .bars) ?? []
        self.colorMode = try c.decodeIfPresent(ExtensionSDUIWaveformColorMode.self, forKey: .colorMode)
            ?? c.decodeIfPresent(ExtensionSDUIWaveformColorMode.self, forKey: .camelColorMode)
            ?? .solid(color: "#4AF569")
        self.barWidth = try c.decodeIfPresent(Double.self, forKey: .barWidth)
            ?? c.decodeIfPresent(Double.self, forKey: .camelBarWidth)
        self.barSpacing = try c.decodeIfPresent(Double.self, forKey: .barSpacing)
            ?? c.decodeIfPresent(Double.self, forKey: .camelBarSpacing)
            ?? 1.6
        self.cornerRadius = try c.decodeIfPresent(Double.self, forKey: .cornerRadius)
            ?? c.decodeIfPresent(Double.self, forKey: .camelCornerRadius)
            ?? 1.0
        self.animated = try c.decodeIfPresent(Bool.self, forKey: .animated) ?? true
        self.width = try c.decodeIfPresent(Double.self, forKey: .width)
        self.height = try c.decodeIfPresent(Double.self, forKey: .height)
        self.backgroundTintHex = try c.decodeIfPresent(String.self, forKey: .backgroundTintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelBackgroundTintHex)
        self.tileCornerRadius = try c.decodeIfPresent(Double.self, forKey: .tileCornerRadius)
            ?? c.decodeIfPresent(Double.self, forKey: .camelTileCornerRadius)
        self.badgeIcon = try c.decodeIfPresent(ExtensionSDUIImageSource.self, forKey: .badgeIcon)
            ?? c.decodeIfPresent(ExtensionSDUIImageSource.self, forKey: .camelBadgeIcon)
        self.badgeSize = try c.decodeIfPresent(Double.self, forKey: .badgeSize)
            ?? c.decodeIfPresent(Double.self, forKey: .camelBadgeSize)
        self.overlayTimer = try c.decodeIfPresent(ExtensionSDUILiveTimerPayload.self, forKey: .overlayTimer)
            ?? c.decodeIfPresent(ExtensionSDUILiveTimerPayload.self, forKey: .camelOverlayTimer)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(bars, forKey: .bars)
        try c.encode(colorMode, forKey: .colorMode)
        try c.encodeIfPresent(barWidth, forKey: .barWidth)
        try c.encode(barSpacing, forKey: .barSpacing)
        try c.encode(cornerRadius, forKey: .cornerRadius)
        try c.encode(animated, forKey: .animated)
        try c.encodeIfPresent(width, forKey: .width)
        try c.encodeIfPresent(height, forKey: .height)
        try c.encodeIfPresent(backgroundTintHex, forKey: .backgroundTintHex)
        try c.encodeIfPresent(tileCornerRadius, forKey: .tileCornerRadius)
        try c.encodeIfPresent(badgeIcon, forKey: .badgeIcon)
        try c.encodeIfPresent(badgeSize, forKey: .badgeSize)
        try c.encodeIfPresent(overlayTimer, forKey: .overlayTimer)
    }
}

/// A single customizable tool item inside `ExtensionSDUINode.toolBarComposer`.
public struct ExtensionSDUIToolBarComposerItem: Codable, Equatable, Hashable, Identifiable, Sendable {
    public let id: String
    public let icon: String
    public let label: String
    public var isVisible: Bool
    public let isDestructive: Bool

    enum CodingKeys: String, CodingKey {
        case id, icon, label
        case isVisible = "is_visible"
        case camelIsVisible = "isVisible"
        case isDestructive = "is_destructive"
        case camelIsDestructive = "isDestructive"
    }

    public init(
        id: String,
        icon: String,
        label: String,
        isVisible: Bool = true,
        isDestructive: Bool = false
    ) {
        self.id = id
        self.icon = icon
        self.label = label
        self.isVisible = isVisible
        self.isDestructive = isDestructive
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.icon = try c.decode(String.self, forKey: .icon)
        self.label = try c.decodeIfPresent(String.self, forKey: .label) ?? id
        self.isVisible = try c.decodeIfPresent(Bool.self, forKey: .isVisible)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsVisible)
            ?? true
        self.isDestructive = try c.decodeIfPresent(Bool.self, forKey: .isDestructive)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsDestructive)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(icon, forKey: .icon)
        try c.encode(label, forKey: .label)
        try c.encode(isVisible, forKey: .isVisible)
        if isDestructive {
            try c.encode(isDestructive, forKey: .isDestructive)
        }
    }
}

/// Payload for `ExtensionSDUINode.toolBarComposer` — interactive drag-and-drop glass pill composer
/// allowing users to reorder, hide, and re-add Surface HUD tool buttons in Settings.
public struct ExtensionSDUIToolBarComposerPayload: Codable, Equatable, Hashable, Sendable {
    public let title: String?
    public let hint: String?
    public let actionId: String
    public let items: [ExtensionSDUIToolBarComposerItem]
    public let isDisabled: Bool

    enum CodingKeys: String, CodingKey {
        case title, hint, items
        case actionId = "action_id"
        case camelActionId = "actionId"
        case isDisabled = "is_disabled"
        case camelIsDisabled = "isDisabled"
    }

    public init(
        title: String? = nil,
        hint: String? = nil,
        actionId: String,
        items: [ExtensionSDUIToolBarComposerItem],
        isDisabled: Bool = false
    ) {
        self.title = title
        self.hint = hint
        self.actionId = actionId
        self.items = items
        self.isDisabled = isDisabled
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try c.decodeIfPresent(String.self, forKey: .title)
        self.hint = try c.decodeIfPresent(String.self, forKey: .hint)
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
            ?? "tool_bar_composer"
        self.items = try c.decodeIfPresent([ExtensionSDUIToolBarComposerItem].self, forKey: .items) ?? []
        self.isDisabled = try c.decodeIfPresent(Bool.self, forKey: .isDisabled)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsDisabled)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encodeIfPresent(hint, forKey: .hint)
        try c.encode(actionId, forKey: .actionId)
        try c.encode(items, forKey: .items)
        if isDisabled {
            try c.encode(isDisabled, forKey: .isDisabled)
        }
    }
}

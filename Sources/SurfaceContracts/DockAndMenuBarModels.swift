import Foundation

public enum DockPreviewSize: String, Codable, CaseIterable, Sendable {
    case small
    case medium
    case large

    public var title: String {
        switch self {
        case .small: return "Small"
        case .medium: return "Medium"
        case .large: return "Large"
        }
    }

    public var subtitle: String {
        switch self {
        case .small: return "Compact preview card (50% smaller than medium)."
        case .medium: return "Balanced default window preview card."
        case .large: return "Expanded high-detail preview card (50% larger than medium)."
        }
    }

    public var scaleFactor: Double {
        switch self {
        case .small: return 0.5
        case .medium: return 1.0
        case .large: return 1.5
        }
    }

    /// Returns the effective preview size after stepping down one level for every 6 windows
    /// above the first 6 (clamped at `.small`), without mutating the user's configured default.
    public func effectiveSize(forWindowCount windowCount: Int) -> DockPreviewSize {
        guard windowCount > 6 else { return self }
        let stepsDown = (windowCount - 1) / 6
        let ordered: [DockPreviewSize] = [.large, .medium, .small]
        guard let startIndex = ordered.firstIndex(of: self) else { return .small }
        let targetIndex = min(ordered.count - 1, startIndex + stepsDown)
        return ordered[targetIndex]
    }

    /// Scales the visible window budget proportionally when the card size steps down, so the
    /// popover retains its footprint and fits more windows on screen without extra scrolling.
    public static func effectiveMaxVisibleWindows(
        configuredSize: DockPreviewSize,
        configuredMaxVisible: Int,
        windowCount: Int
    ) -> Int {
        let baseMax = max(1, configuredMaxVisible)
        let effective = configuredSize.effectiveSize(forWindowCount: windowCount)
        guard effective != configuredSize else { return baseMax }
        let ratio = configuredSize.scaleFactor / effective.scaleFactor
        return max(baseMax, Int((Double(baseMax) * ratio).rounded(.down)))
    }

    /// Computes vertical-grid column and row limits that scale proportionally with `effectiveSize`.
    public static func effectiveGridLimits(
        configuredSize: DockPreviewSize,
        configuredMaxVisible: Int,
        windowCount: Int
    ) -> (maxColumns: Int, maxVisibleRows: Int) {
        let baseMax = max(1, configuredMaxVisible)
        let effective = configuredSize.effectiveSize(forWindowCount: windowCount)
        let ratio = configuredSize.scaleFactor / effective.scaleFactor
        let baseCols = max(1, min(3, baseMax))
        let baseRows = max(1, Int(ceil(Double(baseMax) / Double(baseCols))))
        let maxCols = max(baseCols, Int((Double(baseCols) * ratio).rounded(.down)))
        let maxRows = max(baseRows, Int((Double(baseRows) * ratio).rounded(.down)))
        return (maxCols, maxRows)
    }
}

public enum DockPreviewScrollDirection: String, Codable, CaseIterable, Sendable {
    case horizontal
    case vertical

    public var title: String {
        switch self {
        case .horizontal: return "Horizontal Scroll"
        case .vertical: return "Vertical Grid"
        }
    }

    public var subtitle: String {
        switch self {
        case .horizontal: return "Displays windows in a single horizontal scrolling strip."
        case .vertical: return "Arranges windows in a multi-column vertical scrolling grid."
        }
    }
}

public struct DockPreviewContent: Codable, Equatable, Sendable {
    public static let hoverDelayRange = 0...1000
    public static let dismissDelayRange = 0...1000
    public static let animationDurationRange = 0...500
    public static let defaultHoverDelayMilliseconds = 120
    public static let defaultDismissDelayMilliseconds = 80
    public static let defaultAnimationDurationMilliseconds = 280

    public var isEnabled: Bool
    public var previewSize: DockPreviewSize
    public var maxVisibleWindows: Int
    public var scrollDirection: DockPreviewScrollDirection
    public var titleMarqueeEnabled: Bool
    public var hoverDelayMilliseconds: Int
    public var dismissDelayMilliseconds: Int
    public var animationDurationMilliseconds: Int
    public var isPresented: Bool
    public var activeAppName: String?
    public var activeBundleIdentifier: String?
    public var windowCount: Int
    public var isLabelHovered: Bool
    public var boundWidgetId: String?
    public var activeContentMode: DockPreviewContentMode
    public var activeDynamicTintHex: String?

    public init(
        isEnabled: Bool = true,
        previewSize: DockPreviewSize = .medium,
        maxVisibleWindows: Int = 4,
        scrollDirection: DockPreviewScrollDirection = .horizontal,
        titleMarqueeEnabled: Bool = false,
        hoverDelayMilliseconds: Int = Self.defaultHoverDelayMilliseconds,
        dismissDelayMilliseconds: Int = Self.defaultDismissDelayMilliseconds,
        animationDurationMilliseconds: Int = Self.defaultAnimationDurationMilliseconds,
        isPresented: Bool = false,
        activeAppName: String? = nil,
        activeBundleIdentifier: String? = nil,
        windowCount: Int = 0,
        isLabelHovered: Bool = false,
        boundWidgetId: String? = nil,
        activeContentMode: DockPreviewContentMode = .windows,
        activeDynamicTintHex: String? = nil
    ) {
        self.isEnabled = isEnabled
        self.previewSize = previewSize
        self.maxVisibleWindows = min(6, max(1, maxVisibleWindows))
        self.scrollDirection = scrollDirection
        self.titleMarqueeEnabled = titleMarqueeEnabled
        self.hoverDelayMilliseconds = min(Self.hoverDelayRange.upperBound, max(Self.hoverDelayRange.lowerBound, hoverDelayMilliseconds))
        self.dismissDelayMilliseconds = min(Self.dismissDelayRange.upperBound, max(Self.dismissDelayRange.lowerBound, dismissDelayMilliseconds))
        self.animationDurationMilliseconds = min(Self.animationDurationRange.upperBound, max(Self.animationDurationRange.lowerBound, animationDurationMilliseconds))
        self.isPresented = isPresented
        self.activeAppName = activeAppName
        self.activeBundleIdentifier = activeBundleIdentifier
        self.windowCount = max(0, windowCount)
        self.isLabelHovered = isLabelHovered
        self.boundWidgetId = boundWidgetId
        self.activeContentMode = activeContentMode
        self.activeDynamicTintHex = activeDynamicTintHex
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled, previewSize, maxVisibleWindows, scrollDirection, titleMarqueeEnabled
        case hoverDelayMilliseconds, dismissDelayMilliseconds, animationDurationMilliseconds
        case isPresented, activeAppName, activeBundleIdentifier, windowCount, isLabelHovered
        case boundWidgetId, activeContentMode, activeDynamicTintHex
    }

    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            isEnabled: try values.decode(Bool.self, forKey: .isEnabled),
            previewSize: try values.decode(DockPreviewSize.self, forKey: .previewSize),
            maxVisibleWindows: try values.decode(Int.self, forKey: .maxVisibleWindows),
            scrollDirection: try values.decode(DockPreviewScrollDirection.self, forKey: .scrollDirection),
            titleMarqueeEnabled: try values.decode(Bool.self, forKey: .titleMarqueeEnabled),
            hoverDelayMilliseconds: try values.decodeIfPresent(Int.self, forKey: .hoverDelayMilliseconds)
                ?? Self.defaultHoverDelayMilliseconds,
            dismissDelayMilliseconds: try values.decodeIfPresent(Int.self, forKey: .dismissDelayMilliseconds)
                ?? Self.defaultDismissDelayMilliseconds,
            animationDurationMilliseconds: try values.decodeIfPresent(Int.self, forKey: .animationDurationMilliseconds)
                ?? Self.defaultAnimationDurationMilliseconds,
            isPresented: try values.decode(Bool.self, forKey: .isPresented),
            activeAppName: try values.decodeIfPresent(String.self, forKey: .activeAppName),
            activeBundleIdentifier: try values.decodeIfPresent(String.self, forKey: .activeBundleIdentifier),
            windowCount: try values.decode(Int.self, forKey: .windowCount),
            isLabelHovered: try values.decode(Bool.self, forKey: .isLabelHovered),
            boundWidgetId: try values.decodeIfPresent(String.self, forKey: .boundWidgetId),
            activeContentMode: try values.decodeIfPresent(DockPreviewContentMode.self, forKey: .activeContentMode) ?? .windows,
            activeDynamicTintHex: try values.decodeIfPresent(String.self, forKey: .activeDynamicTintHex)
        )
    }
}

public enum DockPosition: String, Codable, CaseIterable, Sendable {
    case bottom
    case left
    case right

    public var title: String {
        switch self {
        case .bottom: return "Bottom"
        case .left: return "Left"
        case .right: return "Right"
        }
    }
}

public enum DockAnimationDelay: String, Codable, CaseIterable, Sendable {
    case none
    case little
    case `default`
    case aLot

    public var delaySeconds: Double {
        switch self {
        case .none: return 0.0
        case .little: return 0.15
        case .default: return 0.5
        case .aLot: return 1.0
        }
    }

    public static func from(seconds: Double) -> DockAnimationDelay {
        if seconds <= 0.05 { return .none }
        if seconds <= 0.25 { return .little }
        if seconds <= 0.75 { return .default }
        return .aLot
    }
}

public enum DockAnimationSpeed: String, Codable, CaseIterable, Sendable {
    case instant
    case fast
    case `default`
    case slow

    public var speedModifier: Double {
        switch self {
        case .instant: return 0.0
        case .fast: return 0.15
        case .default: return 0.5
        case .slow: return 1.0
        }
    }

    public static func from(modifier: Double) -> DockAnimationSpeed {
        if modifier <= 0.05 { return .instant }
        if modifier <= 0.25 { return .fast }
        if modifier <= 0.75 { return .default }
        return .slow
    }
}

public struct DockPreferences: Codable, Equatable, Sendable {
    public var autohide: Bool
    public var position: DockPosition
    public var animationDelay: DockAnimationDelay
    public var animationSpeed: DockAnimationSpeed

    public init(
        autohide: Bool = true,
        position: DockPosition = .bottom,
        animationDelay: DockAnimationDelay = .none,
        animationSpeed: DockAnimationSpeed = .instant
    ) {
        self.autohide = autohide
        self.position = position
        self.animationDelay = animationDelay
        self.animationSpeed = animationSpeed
    }
}

public struct MenuBarContent: Codable, Equatable, Sendable {
    public var isAdaptiveEnabled: Bool
    public var isVerticalFlipEnabled: Bool
    public var isTransparencyAllowed: Bool
    public var opacity: Double
    public var isWingsEnabled: Bool
    public var wingOverlap: Double
    public var topEdgeTolerance: Double
    public var seamBleed: Double
    public var isScreenCornersRounded: Bool
    public var screenCornerRadius: Double
    public var isColorCalibrationEnabled: Bool
    public var teamsMaterial: String
    public var protectionIndicator: ProtectionOverrideIndicatorConfig
    public var iconManager: MenuBarIconManagerConfig

    public init(
        isAdaptiveEnabled: Bool = true,
        isVerticalFlipEnabled: Bool = false,
        isTransparencyAllowed: Bool = false,
        opacity: Double = 1.0,
        isWingsEnabled: Bool = true,
        wingOverlap: Double = 3.5,
        topEdgeTolerance: Double = 6.0,
        seamBleed: Double = 2.0,
        isScreenCornersRounded: Bool = false,
        screenCornerRadius: Double = 16.0,
        isColorCalibrationEnabled: Bool = true,
        teamsMaterial: String = "underWindowBackground",
        protectionIndicator: ProtectionOverrideIndicatorConfig = ProtectionOverrideIndicatorConfig(),
        iconManager: MenuBarIconManagerConfig = MenuBarIconManagerConfig()
    ) {
        self.isAdaptiveEnabled = isAdaptiveEnabled
        self.isVerticalFlipEnabled = isVerticalFlipEnabled
        self.isTransparencyAllowed = isTransparencyAllowed
        self.opacity = max(0.0, min(1.0, opacity))
        self.isWingsEnabled = isWingsEnabled
        self.wingOverlap = max(-1.5, min(8.5, wingOverlap))
        self.topEdgeTolerance = max(1.0, min(20.0, topEdgeTolerance))
        self.seamBleed = max(0.0, min(5.0, seamBleed))
        self.isScreenCornersRounded = isScreenCornersRounded
        self.screenCornerRadius = max(6.0, min(32.0, screenCornerRadius))
        self.isColorCalibrationEnabled = isColorCalibrationEnabled
        self.teamsMaterial = teamsMaterial.isEmpty ? "underWindowBackground" : teamsMaterial
        self.protectionIndicator = protectionIndicator
        self.iconManager = iconManager
    }

    private enum CodingKeys: String, CodingKey {
        case isAdaptiveEnabled
        case isVerticalFlipEnabled
        case isTransparencyAllowed
        case opacity
        case isWingsEnabled
        case wingOverlap
        case topEdgeTolerance
        case seamBleed
        case isScreenCornersRounded
        case screenCornerRadius
        case isColorCalibrationEnabled
        case teamsMaterial
        case protectionIndicator
        case iconManager
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isAdaptiveEnabled = try container.decodeIfPresent(Bool.self, forKey: .isAdaptiveEnabled) ?? true
        self.isVerticalFlipEnabled = try container.decodeIfPresent(Bool.self, forKey: .isVerticalFlipEnabled) ?? false
        self.isTransparencyAllowed = try container.decodeIfPresent(Bool.self, forKey: .isTransparencyAllowed) ?? false
        let rawOpacity = try container.decodeIfPresent(Double.self, forKey: .opacity) ?? 1.0
        self.opacity = max(0.0, min(1.0, rawOpacity))
        self.isWingsEnabled = try container.decodeIfPresent(Bool.self, forKey: .isWingsEnabled) ?? true
        let rawWingOverlap = try container.decodeIfPresent(Double.self, forKey: .wingOverlap) ?? 3.5
        self.wingOverlap = max(-1.5, min(8.5, rawWingOverlap))
        let rawTolerance = try container.decodeIfPresent(Double.self, forKey: .topEdgeTolerance) ?? 6.0
        self.topEdgeTolerance = max(1.0, min(20.0, rawTolerance))
        let rawBleed = try container.decodeIfPresent(Double.self, forKey: .seamBleed) ?? 2.0
        self.seamBleed = max(0.0, min(5.0, rawBleed))
        self.isScreenCornersRounded = try container.decodeIfPresent(Bool.self, forKey: .isScreenCornersRounded) ?? false
        let rawRadius = try container.decodeIfPresent(Double.self, forKey: .screenCornerRadius) ?? 16.0
        self.screenCornerRadius = max(6.0, min(32.0, rawRadius))
        self.isColorCalibrationEnabled = try container.decodeIfPresent(Bool.self, forKey: .isColorCalibrationEnabled) ?? true
        self.teamsMaterial = try container.decodeIfPresent(String.self, forKey: .teamsMaterial) ?? "underWindowBackground"
        self.protectionIndicator = try container.decodeIfPresent(ProtectionOverrideIndicatorConfig.self, forKey: .protectionIndicator) ?? ProtectionOverrideIndicatorConfig()
        self.iconManager = try container.decodeIfPresent(MenuBarIconManagerConfig.self, forKey: .iconManager) ?? MenuBarIconManagerConfig()
    }
}

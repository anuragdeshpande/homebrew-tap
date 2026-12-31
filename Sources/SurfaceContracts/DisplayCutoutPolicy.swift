import Foundation

/// Classifies the physical top-edge camera cutout present on a display.
public enum DisplayCutoutKind: String, Codable, CaseIterable, Sendable {
    case none
    case physicalNotch
    case punchHole

    /// True when the display has a physical top cutout (notch or punch-hole) and rounded display corners.
    public var hasTopCutout: Bool {
        switch self {
        case .none:
            return false
        case .physicalNotch, .punchHole:
            return true
        }
    }

    /// Concise user-facing hardware label shown in Connected Displays settings.
    public var displayLabel: String {
        switch self {
        case .none:
            return "Standard"
        case .physicalNotch:
            return "Notched"
        case .punchHole:
            return "Punch Hole"
        }
    }
}

/// Platform-neutral display cutout signals fed into `DisplayCutoutClassifier`.
public struct DisplayCutoutMetrics: Codable, Equatable, Sendable {
    public let isBuiltIn: Bool
    public let safeAreaTop: Double
    public let hasAuxiliaryTopAreas: Bool
    public let cutoutSpanWidth: Double?
    public let isMultiTouch: Bool
    public let hasExternalMultiTouchScreen: Bool

    public init(
        isBuiltIn: Bool,
        safeAreaTop: Double,
        hasAuxiliaryTopAreas: Bool,
        cutoutSpanWidth: Double?,
        isMultiTouch: Bool = false,
        hasExternalMultiTouchScreen: Bool = false
    ) {
        self.isBuiltIn = isBuiltIn
        self.safeAreaTop = safeAreaTop
        self.hasAuxiliaryTopAreas = hasAuxiliaryTopAreas
        self.cutoutSpanWidth = cutoutSpanWidth
        self.isMultiTouch = isMultiTouch
        self.hasExternalMultiTouchScreen = hasExternalMultiTouchScreen
    }

    /// Width-to-height ratio of the top cutout span when both measurements are positive.
    public var cutoutAspectRatio: Double? {
        guard let span = cutoutSpanWidth, span > 0 else { return nil }
        return span / max(safeAreaTop, 1.0)
    }
}

/// Per-screen diagnostic payload exposed via CLI telemetry and `display.cutoutInfo`.
public struct DisplayScreenCutoutDiagnostic: Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let isMain: Bool
    public let isBuiltIn: Bool
    public let safeAreaTop: Double
    public let cutoutSpanWidth: Double?
    public let cutoutAspectRatio: Double?
    public let isMultiTouch: Bool
    public let displayCutoutKind: DisplayCutoutKind

    public init(
        id: String,
        name: String,
        isMain: Bool,
        isBuiltIn: Bool,
        safeAreaTop: Double,
        cutoutSpanWidth: Double?,
        cutoutAspectRatio: Double?,
        isMultiTouch: Bool,
        displayCutoutKind: DisplayCutoutKind
    ) {
        self.id = id
        self.name = name
        self.isMain = isMain
        self.isBuiltIn = isBuiltIn
        self.safeAreaTop = safeAreaTop
        self.cutoutSpanWidth = cutoutSpanWidth
        self.cutoutAspectRatio = cutoutAspectRatio
        self.isMultiTouch = isMultiTouch
        self.displayCutoutKind = displayCutoutKind
    }
}

/// Pure classifier distinguishing classic MacBook notches from PROLED punch-hole / Dynamic Island displays.
public enum DisplayCutoutClassifier {
    /// Narrower spans indicate a punch-hole / pill camera housing rather than a classic wide notch.
    public static let minimumNotchWidthPt: Double = 120.0

    /// Classic MacBook notches span ~5.0–6.0x their height; punch-hole cutouts are significantly narrower.
    public static let minimumNotchAspectRatio: Double = 4.0

    public static func classify(_ metrics: DisplayCutoutMetrics) -> DisplayCutoutKind {
        guard metrics.isBuiltIn else { return .none }

        // Guard against macOS TN3212 Sidecar multi-touch spillover onto non-touch MacBooks.
        let trustedBuiltInTouch = metrics.isMultiTouch && !metrics.hasExternalMultiTouchScreen

        guard metrics.safeAreaTop > 0, metrics.hasAuxiliaryTopAreas else {
            return trustedBuiltInTouch ? .punchHole : .none
        }

        if trustedBuiltInTouch {
            return .punchHole
        }

        if let span = metrics.cutoutSpanWidth, span > 0 {
            let aspectRatio = span / max(metrics.safeAreaTop, 1.0)
            if span < minimumNotchWidthPt || aspectRatio < minimumNotchAspectRatio {
                return .punchHole
            }
            return .physicalNotch
        }

        return .physicalNotch
    }
}

/// Availability status for a single `ArchipelagoSurfaceStyle` on a given display cutout class.
public struct SurfaceStyleAvailability: Codable, Equatable, Sendable {
    public let style: ArchipelagoSurfaceStyle
    public let isEnabled: Bool
    public let unavailableMessage: String?

    public init(style: ArchipelagoSurfaceStyle, isEnabled: Bool, unavailableMessage: String? = nil) {
        self.style = style
        self.isEnabled = isEnabled
        self.unavailableMessage = unavailableMessage
    }
}

/// Single source of truth for surface style defaults, restrictions, and stale preference migration.
public enum SurfaceStyleAvailabilityPolicy {
    public static func defaultStyle(for cutoutKind: DisplayCutoutKind) -> ArchipelagoSurfaceStyle {
        switch cutoutKind {
        case .physicalNotch:
            return .notch
        case .punchHole:
            return .pill
        case .none:
            return .island
        }
    }

    public static func availability(
        for style: ArchipelagoSurfaceStyle,
        cutoutKind: DisplayCutoutKind
    ) -> SurfaceStyleAvailability {
        switch cutoutKind {
        case .physicalNotch:
            switch style {
            case .notch:
                return SurfaceStyleAvailability(style: style, isEnabled: true)
            case .island:
                return SurfaceStyleAvailability(
                    style: style,
                    isEnabled: false,
                    unavailableMessage: "Only available for external monitors or cutout-free displays"
                )
            case .pill:
                return SurfaceStyleAvailability(
                    style: style,
                    isEnabled: false,
                    unavailableMessage: "Only available for external monitors or MacBooks with a punch hole"
                )
            }
        case .punchHole:
            switch style {
            case .pill:
                return SurfaceStyleAvailability(style: style, isEnabled: true)
            case .notch:
                return SurfaceStyleAvailability(
                    style: style,
                    isEnabled: false,
                    unavailableMessage: "Unavailable on MacBooks with a punch hole display"
                )
            case .island:
                return SurfaceStyleAvailability(
                    style: style,
                    isEnabled: false,
                    unavailableMessage: "Unavailable on MacBooks with a punch hole display"
                )
            }
        case .none:
            return SurfaceStyleAvailability(style: style, isEnabled: true)
        }
    }

    public static func allAvailabilities(for cutoutKind: DisplayCutoutKind) -> [SurfaceStyleAvailability] {
        ArchipelagoSurfaceStyle.allCases.map { availability(for: $0, cutoutKind: cutoutKind) }
    }

    public static func isSupported(_ style: ArchipelagoSurfaceStyle, cutoutKind: DisplayCutoutKind) -> Bool {
        availability(for: style, cutoutKind: cutoutKind).isEnabled
    }

    public static func allowedStyles(for cutoutKind: DisplayCutoutKind) -> [ArchipelagoSurfaceStyle] {
        ArchipelagoSurfaceStyle.allCases.filter { isSupported($0, cutoutKind: cutoutKind) }
    }

    /// Resolves the launch surface style, migrating a stale `.notch` preference on PROLED `.punchHole` displays.
    public static func resolveLaunchStyle(
        savedStyle: ArchipelagoSurfaceStyle?,
        cutoutKind: DisplayCutoutKind
    ) -> ArchipelagoSurfaceStyle {
        guard let savedStyle else {
            return defaultStyle(for: cutoutKind)
        }
        if cutoutKind == .punchHole && savedStyle == .notch {
            return .pill
        }
        return savedStyle
    }
}

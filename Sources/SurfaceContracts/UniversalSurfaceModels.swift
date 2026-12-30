import Foundation

public enum SurfaceKind: String, Codable, CaseIterable, Sendable {
    case island
    case notchWings
    case shelf
    case ring
    case selectionHUD
}

public enum ArchipelagoTheme: String, Codable, CaseIterable, Sendable {
    case dynamicGlass = "dynamicGlass"
    case black = "black"

    /// Canonical display alias for the unified Glass theme.
    public static let glass: ArchipelagoTheme = .dynamicGlass
    /// Backward-compatibility alias migrating legacy `.liquidGlass` callers to unified `Glass`.
    public static let liquidGlass: ArchipelagoTheme = .dynamicGlass

    public var title: String {
        switch self {
        case .dynamicGlass: return "Glass"
        case .black: return "Black"
        }
    }

    public init?(rawValue: String) {
        switch rawValue {
        case "dynamicGlass", "glass", "liquidGlass":
            self = .dynamicGlass
        case "black":
            self = .black
        default:
            return nil
        }
    }

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self)
        self = ArchipelagoTheme(rawValue: raw) ?? .dynamicGlass
    }
}

/// Identifies an individual Archipelago surface whose material theme can override the global theme.
public enum ArchipelagoSurfaceThemeTarget: String, Codable, CaseIterable, Sendable {
    case primary = "primary"
    case radialRing = "radialRing"
    case selectionHUD = "selectionHUD"
    case voiceTranscribe = "voiceTranscribe"
    case dockWidget = "dockWidget"
    case dockPreview = "dockPreview"
    case extensionSurface = "extensionSurface"
    case menuBarOverflow = "menuBarOverflow"

    public var title: String {
        switch self {
        case .primary: return "Primary Surface (Notch / Island / Pill)"
        case .radialRing: return "Radial Ring"
        case .selectionHUD: return "Text Selection Popover"
        case .voiceTranscribe: return "Voice Transcription Bubble"
        case .dockWidget: return "Dock Widget"
        case .dockPreview: return "Dock Preview"
        case .extensionSurface: return "Extension Surface"
        case .menuBarOverflow: return "Menu Bar Overflow Popover"
        }
    }
}

public enum ArchipelagoAppIconLocation: String, Codable, CaseIterable, Sendable {
    case menuBar = "menuBar"
    case dock = "dock"

    public var title: String {
        switch self {
        case .menuBar: return "Menu Bar"
        case .dock: return "Dock"
        }
    }
}

public enum ArchipelagoSurfaceStyle: String, Codable, CaseIterable, Sendable {
    case island
    case notch
    case pill

    public var title: String {
        switch self {
        case .island: return "Dynamic Island"
        case .notch: return "Notch"
        case .pill: return "Pill (Punch Hole)"
        }
    }

    public var subtitle: String {
        switch self {
        case .island: return "Floating island capsule centered on the display."
        case .notch: return "Bezel notch with interactive wings and physical hugger."
        case .pill: return "Floating punch hole cutout with bilateral wings and customizable dimensions."
        }
    }
}

public enum SurfaceDisplayTargetMode: String, Codable, CaseIterable, Sendable {
    case followPointer
    case allDisplays
    case mainDisplayOnly

    public var title: String {
        switch self {
        case .followPointer: return "Follow Pointer"
        case .allDisplays: return "All Displays"
        case .mainDisplayOnly: return "Main Display"
        }
    }

    public var subtitle: String {
        switch self {
        case .followPointer: return "Surface moves dynamically to whichever display contains the pointer."
        case .allDisplays: return "Renders resting surfaces on every connected display. Clicking a surface activates it while others stay at rest."
        case .mainDisplayOnly: return "Renders surface strictly on the primary display."
        }
    }
}

public enum WingGlassFinish: String, Codable, CaseIterable, Sendable {
    case horizontalGradient
    case verticalGradient
    case solidBlack

    public var title: String {
        switch self {
        case .horizontalGradient: return "Horizontal"
        case .verticalGradient: return "Vertical"
        case .solidBlack: return "Solid Black"
        }
    }

    public var subtitle: String {
        switch self {
        case .horizontalGradient: return "Smooth horizontal gradient blending from outer glass into dead zone black."
        case .verticalGradient: return "Vertical glass gradient starting below the top display edge."
        case .solidBlack: return "Solid matte black finish across the wings and dead zone."
        }
    }
}

public struct PillCutoutContent: Codable, Equatable, Sendable {
    public var topOffset: Double
    public var deadZoneWidth: Double
    public var deadZoneHeight: Double

    public init(
        topOffset: Double = 12.0,
        deadZoneWidth: Double = 80.0,
        deadZoneHeight: Double = 32.0
    ) {
        self.topOffset = topOffset
        self.deadZoneWidth = deadZoneWidth
        self.deadZoneHeight = deadZoneHeight
    }
}

public enum ArchipelagoFrostMode: String, Codable, CaseIterable, Sendable {
    case systemDefault
    case custom

    public var title: String {
        switch self {
        case .systemDefault: return "System Default"
        case .custom: return "Custom"
        }
    }
}

public enum ArchipelagoLiquidGlassTintMode: String, Codable, CaseIterable, Sendable {
    case systemDefault
    case custom

    public var title: String {
        switch self {
        case .systemDefault: return "Default"
        case .custom: return "Custom"
        }
    }
}

public enum ArchipelagoGlassStyle: String, Codable, CaseIterable, Sendable {
    case clear
    case regular

    public var title: String {
        switch self {
        case .clear: return "Clear"
        case .regular: return "Regular"
        }
    }

    public var subtitle: String {
        switch self {
        case .clear: return "Maximum transparency, full luminance, and vivid specular highlights matching the macOS Dock."
        case .regular: return "Adaptive frosted darkening optimized for text-dense popovers over busy wallpapers."
        }
    }
}

public enum ArchipelagoGlassColorTintPreset: String, Codable, CaseIterable, Sendable {
    case none
    case accent
    case indigo
    case blue
    case cyan
    case emerald
    case amber
    case rose
    case violet
    case custom

    public var title: String {
        switch self {
        case .none: return "None"
        case .accent: return "Accent"
        case .indigo: return "Indigo"
        case .blue: return "Blue"
        case .cyan: return "Cyan"
        case .emerald: return "Emerald"
        case .amber: return "Amber"
        case .rose: return "Rose"
        case .violet: return "Violet"
        case .custom: return "Custom"
        }
    }

    public var presetHex: String? {
        switch self {
        case .none, .accent, .custom: return nil
        case .indigo: return "#5856D6"
        case .blue: return "#0A84FF"
        case .cyan: return "#32ADE6"
        case .emerald: return "#30D158"
        case .amber: return "#FF9F0A"
        case .rose: return "#FF375F"
        case .violet: return "#BF5AF2"
        }
    }
}

public enum SurfaceInactiveHideMode: String, Codable, CaseIterable, Sendable {
    case minimal
    case complete

    public var title: String {
        switch self {
        case .minimal: return "Minimal Bar"
        case .complete: return "Complete Hide"
        }
    }
}

/// Visual layout style for concurrent multi-notification coexistence when Notch mode is active.
public enum NotchMultiNotificationStyle: String, Codable, CaseIterable, Sendable {
    case seamlessWingDock
    case underNotchQueue

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch raw {
        case Self.underNotchQueue.rawValue:
            self = .underNotchQueue
        default:
            // Legacy "floatingPill" and unknown values migrate cleanly to seamlessWingDock.
            self = .seamlessWingDock
        }
    }

    public var title: String {
        switch self {
        case .seamlessWingDock: return "Seamless Wing Dock"
        case .underNotchQueue: return "Under-Notch Queue"
        }
    }

    public var subtitle: String {
        switch self {
        case .seamlessWingDock:
            return "Continuous notch contour with balanced notification docks on both wings."
        case .underNotchQueue:
            return "Slim bottom strip beneath the notch chin with zero menu bar footprint."
        }
    }
}

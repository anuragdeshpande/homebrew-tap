import Foundation

/// Canonical Archipelago surface target supported by PreviewKit across Settings,
/// Store listings, Onboarding, What's New Bento tiles, and the Developer Workbench.
public enum PreviewSurfaceKind: String, CaseIterable, Codable, Identifiable, Sendable {
    case notification
    case radialRing
    case dockPreview
    case dockWidget
    case selectionHUD
    case caretTonePill
    case voiceWaveform
    case menuBarVisualizer

    public var id: String { rawValue }

    public var title: String {
        switch self {
        case .notification: return "Notification Surface"
        case .radialRing: return "Radial Ring"
        case .dockPreview: return "Dock Previews"
        case .dockWidget: return "Dock Widgets"
        case .selectionHUD: return "Selection HUD"
        case .caretTonePill: return "Caret Tone Pill"
        case .voiceWaveform: return "Voice Waveform"
        case .menuBarVisualizer: return "Menu Bar Visualizer"
        }
    }

    public var iconName: String {
        switch self {
        case .notification: return "bell.badge.fill"
        case .radialRing: return "circle.hexagongrid.fill"
        case .dockPreview: return "dock.rectangle"
        case .dockWidget: return "rectangle.grid.2x2.fill"
        case .selectionHUD: return "text.cursor"
        case .caretTonePill: return "pencil.and.outline"
        case .voiceWaveform: return "waveform.and.mic"
        case .menuBarVisualizer: return "menubar.rectangle"
        }
    }

    /// Maps each preview kind to the user's configured `ArchipelagoSurfaceThemeTarget`
    /// so Store, Bento, and Settings previews automatically mirror the user's real surface profile.
    public var themeTarget: ArchipelagoSurfaceThemeTarget {
        switch self {
        case .notification, .menuBarVisualizer:
            return .primary
        case .radialRing:
            return .radialRing
        case .dockPreview:
            return .dockPreview
        case .dockWidget:
            return .dockWidget
        case .selectionHUD, .caretTonePill:
            return .selectionHUD
        case .voiceWaveform:
            return .voiceTranscribe
        }
    }
}

/// Isolated metadata forwarded from `SurfacePreviewSpec` into `UniversalSurfaceEngine.configureForPreview`
/// so previews accurately render hover details, slider progress, and hoverless/persistent flags
/// without leaking global `ExtensionHostManager` state.
public struct SurfacePreviewOverridePayload: Codable, Equatable, Sendable {
    public let hoverDetailIcon: String
    public let hoverDetailValue: String
    public let sliderProgress: Double?
    public let isHoverless: Bool
    public let isPersistent: Bool

    public init(
        hoverDetailIcon: String = "info.circle.fill",
        hoverDetailValue: String = "",
        sliderProgress: Double? = nil,
        isHoverless: Bool = false,
        isPersistent: Bool = false
    ) {
        self.hoverDetailIcon = hoverDetailIcon
        self.hoverDetailValue = hoverDetailValue
        self.sliderProgress = sliderProgress
        self.isHoverless = isHoverless
        self.isPersistent = isPersistent
    }
}

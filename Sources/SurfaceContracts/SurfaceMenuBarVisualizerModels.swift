import Foundation

/// Visual presentation style for the Menu Bar Music Visualizer.
public enum MenuBarVisualizerStyle: String, Codable, CaseIterable, Equatable, Sendable {
    case bars
    case waves

    public var displayName: String {
        switch self {
        case .bars: return "Bars"
        case .waves: return "Waves"
        }
    }
}

/// Color strategy for the Menu Bar Music Visualizer.
public enum MenuBarVisualizerColorMode: String, Codable, CaseIterable, Equatable, Sendable {
    case rainbow
    case palette
    case artwork
    case solid

    public var displayName: String {
        switch self {
        case .rainbow: return "Rainbow"
        case .palette: return "Palette"
        case .artwork: return "Artwork"
        case .solid: return "Solid"
        }
    }
}

/// Determines when the Menu Bar Music Visualizer activates and listens to system audio.
public enum MenuBarVisualizerTriggerMode: String, Codable, CaseIterable, Equatable, Sendable {
    /// Activates whenever any live system sound is playing (music, video, games, etc.)
    /// and gently fades out during silence.
    case anyAudio
    /// Activates only while MediaRemote reports an active Now Playing playback session.
    case mediaRemoteOnly

    public var displayName: String {
        switch self {
        case .anyAudio: return "Any System Sound"
        case .mediaRemoteOnly: return "Now Playing Only"
        }
    }
}

/// Screen edge where a music visualizer strip can be rendered.
public enum VisualizerScreenEdge: String, Codable, CaseIterable, Hashable, Sendable {
    case top
    case bottom
    case left
    case right

    public var displayName: String {
        switch self {
        case .top: return "Top"
        case .bottom: return "Bottom"
        case .left: return "Left"
        case .right: return "Right"
        }
    }

    public var shaderOrientationIndex: Float {
        switch self {
        case .top: return 0.0
        case .bottom: return 1.0
        case .left: return 2.0
        case .right: return 3.0
        }
    }

    public var isVerticalEdge: Bool {
        self == .left || self == .right
    }
}

/// User-selectable target frame rate for the screen-edge visualizer.
/// Defaults to `.fps60`; `.monitor` adapts dynamically to the display's native refresh rate
/// (e.g. 60 Hz external or 120 Hz ProMotion).
public enum MenuBarVisualizerFrameRate: String, Codable, CaseIterable, Identifiable, Equatable, Sendable {
    case fps24 = "24"
    case fps30 = "30"
    case fps60 = "60"
    case fps90 = "90"
    case monitor = "monitor"

    public var id: String { rawValue }

    public var displayName: String {
        switch self {
        case .fps24: return "24 fps"
        case .fps30: return "30 fps"
        case .fps60: return "60 fps"
        case .fps90: return "90 fps"
        case .monitor: return "Monitor"
        }
    }

    public var shortBadge: String {
        switch self {
        case .fps24: return "24"
        case .fps30: return "30"
        case .fps60: return "60"
        case .fps90: return "90"
        case .monitor: return "Monitor"
        }
    }

    public func resolvedHz(monitorRefreshHz: Double = 60.0) -> Double {
        let clampedMonitor = min(120.0, max(24.0, monitorRefreshHz.isFinite ? monitorRefreshHz : 60.0))
        switch self {
        case .fps24: return 24.0
        case .fps30: return 30.0
        case .fps60: return 60.0
        case .fps90: return 90.0
        case .monitor: return clampedMonitor
        }
    }

    /// Approximate CPU% and Power buffer added to Performance Monitor thresholds when this
    /// frame rate is actively rendering, so user-approved smoothness is not flagged as a spike.
    public func approvedResourceBuffer(
        activeEdgeCount: Int,
        monitorRefreshHz: Double = 60.0
    ) -> (cpuPercent: Double, batteryScore: Double) {
        let base: Double
        switch self {
        case .fps24, .fps30:
            base = 0.0
        case .fps60:
            base = 4.0
        case .fps90:
            base = 8.0
        case .monitor:
            let hz = resolvedHz(monitorRefreshHz: monitorRefreshHz)
            if hz <= 35.0 {
                base = 0.0
            } else if hz <= 65.0 {
                base = 4.0
            } else if hz <= 95.0 {
                base = 8.0
            } else {
                base = 12.0
            }
        }
        guard base > 0 else { return (0.0, 0.0) }
        let edgeScale = 1.0 + 0.25 * Double(max(0, activeEdgeCount - 1))
        let buffered = min(24.0, (base * edgeScale).rounded())
        return (cpuPercent: buffered, batteryScore: buffered)
    }

    public func resourceDisclosure(monitorRefreshHz: Double = 60.0) -> String {
        let hz = Int(resolvedHz(monitorRefreshHz: monitorRefreshHz).rounded())
        let buf = approvedResourceBuffer(activeEdgeCount: 1, monitorRefreshHz: monitorRefreshHz)
        let suffix = buf.cpuPercent > 0
            ? String(format: " Adds ~+%.0f%% CPU / Power buffer in Performance Monitor while active.", buf.cpuPercent)
            : " Uses minimal CPU & battery (no extra spike buffer needed)."
        switch self {
        case .fps24:
            return "Eco cinematic motion (24 Hz).\(suffix)"
        case .fps30:
            return "Balanced low-power motion (30 Hz).\(suffix)"
        case .fps60:
            return "Smooth default motion (60 Hz).\(suffix)"
        case .fps90:
            return "High-refresh motion (90 Hz). Consumes more CPU & battery.\(suffix)"
        case .monitor:
            return "Matches your display refresh rate (\(hz) Hz). Higher refresh displays consume more CPU & battery.\(suffix)"
        }
    }
}

/// Persistent configuration for the Menu Bar Music Visualizer feature nested under
/// the Music & Media (`music`) system event.
public struct MenuBarVisualizerConfig: Codable, Equatable, Sendable {
    public var isEnabled: Bool
    public var style: MenuBarVisualizerStyle
    public var colorMode: MenuBarVisualizerColorMode
    public var triggerMode: MenuBarVisualizerTriggerMode

    // Screen Edges & Depth
    public var enabledEdges: Set<VisualizerScreenEdge>
    public var edgeDepthPt: Double
    public var perEdgeDepthEnabled: Bool
    public var topEdgeDepthPt: Double
    public var bottomEdgeDepthPt: Double
    public var leftEdgeDepthPt: Double
    public var rightEdgeDepthPt: Double

    // Master & Bars
    public var opacity: Double
    public var sensitivity: Double
    public var barThicknessPt: Double
    public var barGapPt: Double

    // Waves granular settings
    public var waveCount: Int
    public var waveEdgeSoftness: Double
    public var waveOpacity: Double
    public var wavePeaks: Int
    public var waveSpectrumMix: Double

    // Color & Palette settings
    public var colorFlowEnabled: Bool
    public var colorFlowDegreesPerSecond: Double
    public var solidColorHex: String
    public var paletteHexStops: [String]

    // Trail settings
    public var peakTrailsEnabled: Bool
    public var trailLengthSeconds: Double

    // Glow settings
    public var glowEnabled: Bool
    public var glowIntensity: Double
    public var glowRadiusPt: Double

    // Display placement & frame rate
    public var showOnAllDisplays: Bool
    public var frameRate: MenuBarVisualizerFrameRate

    public static let defaultEnabledEdges: Set<VisualizerScreenEdge> = [.top]
    public static let defaultEdgeDepthPt: Double = 32.0
    public static let defaultOpacity: Double = 1.0
    public static let defaultSensitivity: Double = 1.0
    public static let defaultBarThicknessPt: Double = 2.0
    public static let defaultBarGapPt: Double = 1.0
    public static let defaultWaveCount: Int = 4
    public static let defaultWaveEdgeSoftness: Double = 0.0
    public static let defaultWaveOpacity: Double = 0.80
    public static let defaultWavePeaks: Int = 20
    public static let defaultWaveSpectrumMix: Double = 0.50
    public static let defaultColorFlowDegreesPerSecond: Double = 12.0
    public static let defaultSolidColorHex: String = "#FF7A2F"
    public static let defaultTrailLengthSeconds: Double = 0.18
    public static let defaultGlowIntensity: Double = 2.0
    public static let defaultGlowRadiusPt: Double = 24.0
    public static let defaultFrameRate: MenuBarVisualizerFrameRate = .fps60

    public static let referencePaletteHexStops: [String] = [
        "#FF6F62",
        "#FF699C",
        "#E97EFB",
        "#FF874A",
        "#F8DC7A",
        "#5967FF",
        "#7D8FFF",
        "#86E7FF"
    ]

    public static let `default` = MenuBarVisualizerConfig()

    public init(
        isEnabled: Bool = false,
        style: MenuBarVisualizerStyle = .bars,
        colorMode: MenuBarVisualizerColorMode = .rainbow,
        triggerMode: MenuBarVisualizerTriggerMode = .anyAudio,
        enabledEdges: Set<VisualizerScreenEdge> = MenuBarVisualizerConfig.defaultEnabledEdges,
        edgeDepthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        perEdgeDepthEnabled: Bool = false,
        topEdgeDepthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        bottomEdgeDepthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        leftEdgeDepthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        rightEdgeDepthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        opacity: Double = MenuBarVisualizerConfig.defaultOpacity,
        sensitivity: Double = MenuBarVisualizerConfig.defaultSensitivity,
        barThicknessPt: Double = MenuBarVisualizerConfig.defaultBarThicknessPt,
        barGapPt: Double = MenuBarVisualizerConfig.defaultBarGapPt,
        waveCount: Int = MenuBarVisualizerConfig.defaultWaveCount,
        waveEdgeSoftness: Double = MenuBarVisualizerConfig.defaultWaveEdgeSoftness,
        waveOpacity: Double = MenuBarVisualizerConfig.defaultWaveOpacity,
        wavePeaks: Int = MenuBarVisualizerConfig.defaultWavePeaks,
        waveSpectrumMix: Double = MenuBarVisualizerConfig.defaultWaveSpectrumMix,
        colorFlowEnabled: Bool = true,
        colorFlowDegreesPerSecond: Double = MenuBarVisualizerConfig.defaultColorFlowDegreesPerSecond,
        solidColorHex: String = MenuBarVisualizerConfig.defaultSolidColorHex,
        paletteHexStops: [String] = MenuBarVisualizerConfig.referencePaletteHexStops,
        peakTrailsEnabled: Bool = true,
        trailLengthSeconds: Double = MenuBarVisualizerConfig.defaultTrailLengthSeconds,
        glowEnabled: Bool = true,
        glowIntensity: Double = MenuBarVisualizerConfig.defaultGlowIntensity,
        glowRadiusPt: Double = MenuBarVisualizerConfig.defaultGlowRadiusPt,
        showOnAllDisplays: Bool = true,
        frameRate: MenuBarVisualizerFrameRate = MenuBarVisualizerConfig.defaultFrameRate
    ) {
        self.isEnabled = isEnabled
        self.style = style
        self.colorMode = colorMode
        self.triggerMode = triggerMode
        self.enabledEdges = enabledEdges
        self.edgeDepthPt = min(64.0, max(16.0, edgeDepthPt))
        self.perEdgeDepthEnabled = perEdgeDepthEnabled
        self.topEdgeDepthPt = min(64.0, max(16.0, topEdgeDepthPt))
        self.bottomEdgeDepthPt = min(64.0, max(16.0, bottomEdgeDepthPt))
        self.leftEdgeDepthPt = min(64.0, max(16.0, leftEdgeDepthPt))
        self.rightEdgeDepthPt = min(64.0, max(16.0, rightEdgeDepthPt))
        self.opacity = min(1.0, max(0.15, opacity))
        self.sensitivity = min(2.0, max(0.4, sensitivity))
        self.barThicknessPt = min(12.0, max(1.0, barThicknessPt))
        self.barGapPt = min(8.0, max(0.5, barGapPt))
        self.waveCount = min(8, max(1, waveCount))
        self.waveEdgeSoftness = min(12.0, max(0.0, waveEdgeSoftness))
        self.waveOpacity = min(1.0, max(0.2, waveOpacity))
        self.wavePeaks = min(40, max(4, wavePeaks))
        self.waveSpectrumMix = min(1.0, max(0.0, waveSpectrumMix))
        self.colorFlowEnabled = colorFlowEnabled
        self.colorFlowDegreesPerSecond = min(60.0, max(0.0, colorFlowDegreesPerSecond))
        self.solidColorHex = solidColorHex
        self.paletteHexStops = paletteHexStops.isEmpty ? Self.referencePaletteHexStops : Array(paletteHexStops.prefix(12))
        self.peakTrailsEnabled = peakTrailsEnabled
        self.trailLengthSeconds = min(0.80, max(0.05, trailLengthSeconds))
        self.glowEnabled = glowEnabled
        self.glowIntensity = min(2.5, max(0.2, glowIntensity))
        self.glowRadiusPt = min(32.0, max(4.0, glowRadiusPt))
        self.showOnAllDisplays = showOnAllDisplays
        self.frameRate = frameRate
    }

    // Backward-compatible decoding for configs saved prior to granular properties.
    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            isEnabled: try c.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? false,
            style: try c.decodeIfPresent(MenuBarVisualizerStyle.self, forKey: .style) ?? .bars,
            colorMode: try c.decodeIfPresent(MenuBarVisualizerColorMode.self, forKey: .colorMode) ?? .rainbow,
            triggerMode: try c.decodeIfPresent(MenuBarVisualizerTriggerMode.self, forKey: .triggerMode) ?? .anyAudio,
            enabledEdges: try c.decodeIfPresent(Set<VisualizerScreenEdge>.self, forKey: .enabledEdges) ?? Self.defaultEnabledEdges,
            edgeDepthPt: try c.decodeIfPresent(Double.self, forKey: .edgeDepthPt) ?? Self.defaultEdgeDepthPt,
            perEdgeDepthEnabled: try c.decodeIfPresent(Bool.self, forKey: .perEdgeDepthEnabled) ?? false,
            topEdgeDepthPt: try c.decodeIfPresent(Double.self, forKey: .topEdgeDepthPt) ?? Self.defaultEdgeDepthPt,
            bottomEdgeDepthPt: try c.decodeIfPresent(Double.self, forKey: .bottomEdgeDepthPt) ?? Self.defaultEdgeDepthPt,
            leftEdgeDepthPt: try c.decodeIfPresent(Double.self, forKey: .leftEdgeDepthPt) ?? Self.defaultEdgeDepthPt,
            rightEdgeDepthPt: try c.decodeIfPresent(Double.self, forKey: .rightEdgeDepthPt) ?? Self.defaultEdgeDepthPt,
            opacity: try c.decodeIfPresent(Double.self, forKey: .opacity) ?? Self.defaultOpacity,
            sensitivity: try c.decodeIfPresent(Double.self, forKey: .sensitivity) ?? Self.defaultSensitivity,
            barThicknessPt: try c.decodeIfPresent(Double.self, forKey: .barThicknessPt) ?? Self.defaultBarThicknessPt,
            barGapPt: try c.decodeIfPresent(Double.self, forKey: .barGapPt) ?? Self.defaultBarGapPt,
            waveCount: try c.decodeIfPresent(Int.self, forKey: .waveCount) ?? Self.defaultWaveCount,
            waveEdgeSoftness: try c.decodeIfPresent(Double.self, forKey: .waveEdgeSoftness) ?? Self.defaultWaveEdgeSoftness,
            waveOpacity: try c.decodeIfPresent(Double.self, forKey: .waveOpacity) ?? Self.defaultWaveOpacity,
            wavePeaks: try c.decodeIfPresent(Int.self, forKey: .wavePeaks) ?? Self.defaultWavePeaks,
            waveSpectrumMix: try c.decodeIfPresent(Double.self, forKey: .waveSpectrumMix) ?? Self.defaultWaveSpectrumMix,
            colorFlowEnabled: try c.decodeIfPresent(Bool.self, forKey: .colorFlowEnabled) ?? true,
            colorFlowDegreesPerSecond: try c.decodeIfPresent(Double.self, forKey: .colorFlowDegreesPerSecond) ?? Self.defaultColorFlowDegreesPerSecond,
            solidColorHex: try c.decodeIfPresent(String.self, forKey: .solidColorHex) ?? Self.defaultSolidColorHex,
            paletteHexStops: try c.decodeIfPresent([String].self, forKey: .paletteHexStops) ?? Self.referencePaletteHexStops,
            peakTrailsEnabled: try c.decodeIfPresent(Bool.self, forKey: .peakTrailsEnabled) ?? true,
            trailLengthSeconds: try c.decodeIfPresent(Double.self, forKey: .trailLengthSeconds) ?? Self.defaultTrailLengthSeconds,
            glowEnabled: try c.decodeIfPresent(Bool.self, forKey: .glowEnabled) ?? true,
            glowIntensity: try c.decodeIfPresent(Double.self, forKey: .glowIntensity) ?? Self.defaultGlowIntensity,
            glowRadiusPt: try c.decodeIfPresent(Double.self, forKey: .glowRadiusPt) ?? Self.defaultGlowRadiusPt,
            showOnAllDisplays: try c.decodeIfPresent(Bool.self, forKey: .showOnAllDisplays) ?? true,
            frameRate: try c.decodeIfPresent(MenuBarVisualizerFrameRate.self, forKey: .frameRate) ?? Self.defaultFrameRate
        )
    }

    public func clamped() -> MenuBarVisualizerConfig {
        MenuBarVisualizerConfig(
            isEnabled: isEnabled,
            style: style,
            colorMode: colorMode,
            triggerMode: triggerMode,
            enabledEdges: enabledEdges,
            edgeDepthPt: edgeDepthPt,
            perEdgeDepthEnabled: perEdgeDepthEnabled,
            topEdgeDepthPt: topEdgeDepthPt,
            bottomEdgeDepthPt: bottomEdgeDepthPt,
            leftEdgeDepthPt: leftEdgeDepthPt,
            rightEdgeDepthPt: rightEdgeDepthPt,
            opacity: opacity,
            sensitivity: sensitivity,
            barThicknessPt: barThicknessPt,
            barGapPt: barGapPt,
            waveCount: waveCount,
            waveEdgeSoftness: waveEdgeSoftness,
            waveOpacity: waveOpacity,
            wavePeaks: wavePeaks,
            waveSpectrumMix: waveSpectrumMix,
            colorFlowEnabled: colorFlowEnabled,
            colorFlowDegreesPerSecond: colorFlowDegreesPerSecond,
            solidColorHex: solidColorHex,
            paletteHexStops: paletteHexStops,
            peakTrailsEnabled: peakTrailsEnabled,
            trailLengthSeconds: trailLengthSeconds,
            glowEnabled: glowEnabled,
            glowIntensity: glowIntensity,
            glowRadiusPt: glowRadiusPt,
            showOnAllDisplays: showOnAllDisplays,
            frameRate: frameRate
        )
    }

    /// Effective strip depth in points for a specific screen edge.
    public func depthPt(for edge: VisualizerScreenEdge) -> Double {
        guard perEdgeDepthEnabled else { return edgeDepthPt }
        switch edge {
        case .top: return topEdgeDepthPt
        case .bottom: return bottomEdgeDepthPt
        case .left: return leftEdgeDepthPt
        case .right: return rightEdgeDepthPt
        }
    }

    /// Parses any hex color string (e.g. `#FF6F62`) into normalized RGB `(r, g, b)` components.
    public static func parseHexRGB(_ hex: String) -> (red: Double, green: Double, blue: Double) {
        let cleaned = hex
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "#", with: "")
        guard cleaned.count == 6, let value = UInt32(cleaned, radix: 16) else {
            return (1.0, 0.48, 0.18)
        }
        let r = Double((value >> 16) & 0xFF) / 255.0
        let g = Double((value >> 8) & 0xFF) / 255.0
        let b = Double(value & 0xFF) / 255.0
        return (r, g, b)
    }

    public var solidColorRGB: (red: Double, green: Double, blue: Double) {
        Self.parseHexRGB(solidColorHex)
    }
}

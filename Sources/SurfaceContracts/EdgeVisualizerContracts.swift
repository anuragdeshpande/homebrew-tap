import Foundation

/// Signal source driving a specific edge within an `EdgeVisualizerLease`.
public enum EdgeVisualizerSignalSource: Codable, Equatable, Hashable, Sendable {
    /// Host stereo-mix system audio output (default for Music & Media).
    case systemAudio
    /// Discrete audio channel from multi-channel system audio (e.g., 0=FL, 1=FR, 2=C, 3=LFE, 4=SL, 5=SR).
    case audioChannel(index: Int)
    /// Host live microphone input (e.g., local speaker in a Meetings/Calls extension).
    case microphone
    /// Real-time normalized band values pushed directly by the owning extension via IPC.
    case customBands
    /// Deterministic musical demo spectrum (used for Settings live preview and E2E verification).
    case syntheticDemo

    public var kindIdentifier: String {
        switch self {
        case .systemAudio: return "systemAudio"
        case .audioChannel(let idx): return "audioChannel:\(idx)"
        case .microphone: return "microphone"
        case .customBands: return "customBands"
        case .syntheticDemo: return "syntheticDemo"
        }
    }

    public static func parse(_ raw: String) -> EdgeVisualizerSignalSource? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.hasPrefix("audioChannel:"),
           let idx = Int(trimmed.dropFirst("audioChannel:".count)),
           idx >= 0 {
            return .audioChannel(index: idx)
        }
        switch trimmed.lowercased() {
        case "systemaudio", "system": return .systemAudio
        case "microphone", "mic": return .microphone
        case "custombands", "custom": return .customBands
        case "syntheticdemo", "demo", "synthetic": return .syntheticDemo
        default: return nil
        }
    }
}

/// Per-edge rendering and signal specification inside an `EdgeVisualizerLease`.
/// Any omitted visual override inherits from the parent lease's `appearance`.
public struct EdgeVisualizerEdgeSpec: Codable, Equatable, Sendable {
    public var edge: VisualizerScreenEdge
    public var depthPt: Double
    public var signalSource: EdgeVisualizerSignalSource
    public var styleOverride: MenuBarVisualizerStyle?
    public var colorModeOverride: MenuBarVisualizerColorMode?
    public var solidColorHexOverride: String?
    public var paletteHexStopsOverride: [String]?
    public var opacityOverride: Double?
    public var sensitivityOverride: Double?

    public init(
        edge: VisualizerScreenEdge,
        depthPt: Double = MenuBarVisualizerConfig.defaultEdgeDepthPt,
        signalSource: EdgeVisualizerSignalSource = .systemAudio,
        styleOverride: MenuBarVisualizerStyle? = nil,
        colorModeOverride: MenuBarVisualizerColorMode? = nil,
        solidColorHexOverride: String? = nil,
        paletteHexStopsOverride: [String]? = nil,
        opacityOverride: Double? = nil,
        sensitivityOverride: Double? = nil
    ) {
        self.edge = edge
        self.depthPt = min(64.0, max(16.0, depthPt))
        self.signalSource = signalSource
        self.styleOverride = styleOverride
        self.colorModeOverride = colorModeOverride
        self.solidColorHexOverride = solidColorHexOverride
        self.paletteHexStopsOverride = paletteHexStopsOverride
        self.opacityOverride = opacityOverride.map { min(1.0, max(0.15, $0)) }
        self.sensitivityOverride = sensitivityOverride.map { min(2.0, max(0.4, $0)) }
    }

    /// Produces a fully resolved `MenuBarVisualizerConfig` for rendering this edge,
    /// applying any per-edge overrides onto the lease's base appearance.
    public func resolvedConfig(base: MenuBarVisualizerConfig, activeEdges: Set<VisualizerScreenEdge>) -> MenuBarVisualizerConfig {
        var cfg = base
        cfg.isEnabled = true
        cfg.enabledEdges = activeEdges
        cfg.edgeDepthPt = depthPt
        if let styleOverride { cfg.style = styleOverride }
        if let colorModeOverride { cfg.colorMode = colorModeOverride }
        if let solidColorHexOverride, !solidColorHexOverride.isEmpty { cfg.solidColorHex = solidColorHexOverride }
        if let paletteHexStopsOverride, !paletteHexStopsOverride.isEmpty { cfg.paletteHexStops = paletteHexStopsOverride }
        if let opacityOverride { cfg.opacity = opacityOverride }
        if let sensitivityOverride { cfg.sensitivity = sensitivityOverride }
        return cfg.clamped()
    }
}

/// Declarative lease submitted by a built-in feature or out-of-process extension to claim
/// one or more screen edges on the shared `EdgeVisualizerBroker`.
public struct EdgeVisualizerLease: Codable, Equatable, Sendable, Identifiable {
    public var id: String
    public var ownerId: String
    public var priority: Int
    public var edges: [EdgeVisualizerEdgeSpec]
    public var appearance: MenuBarVisualizerConfig
    public var showOnAllDisplays: Bool
    /// When true, the edge fades in on active audio/band signal and fades to 0% GPU on silence.
    public var requireLiveSignal: Bool
    /// Optional accent RGB used when an edge's color mode is `.artwork`.
    public var accentColorOverride: SurfaceMediaAccentColor?

    public static let musicSystemEventPriority = 100
    public static let extensionDefaultPriority = 150
    public static let surroundPlayerPriority = 180
    public static let callsExtensionPriority = 200
    public static let previewSimulationPriority = 500

    public init(
        id: String,
        ownerId: String,
        priority: Int = EdgeVisualizerLease.extensionDefaultPriority,
        edges: [EdgeVisualizerEdgeSpec],
        appearance: MenuBarVisualizerConfig = .default,
        showOnAllDisplays: Bool = true,
        requireLiveSignal: Bool = true,
        accentColorOverride: SurfaceMediaAccentColor? = nil
    ) {
        self.id = id
        self.ownerId = ownerId
        self.priority = priority
        self.edges = edges
        self.appearance = appearance.clamped()
        self.showOnAllDisplays = showOnAllDisplays
        self.requireLiveSignal = requireLiveSignal
        self.accentColorOverride = accentColorOverride
    }
}

/// Winning lease + edge specification for a single screen edge after priority arbitration.
public struct EdgeVisualizerResolvedEdge: Equatable, Sendable {
    public let leaseId: String
    public let ownerId: String
    public let priority: Int
    public let edgeSpec: EdgeVisualizerEdgeSpec
    public let baseAppearance: MenuBarVisualizerConfig
    public let showOnAllDisplays: Bool
    public let requireLiveSignal: Bool
    public let accentColorOverride: SurfaceMediaAccentColor?

    public init(
        leaseId: String,
        ownerId: String,
        priority: Int,
        edgeSpec: EdgeVisualizerEdgeSpec,
        baseAppearance: MenuBarVisualizerConfig,
        showOnAllDisplays: Bool,
        requireLiveSignal: Bool,
        accentColorOverride: SurfaceMediaAccentColor?
    ) {
        self.leaseId = leaseId
        self.ownerId = ownerId
        self.priority = priority
        self.edgeSpec = edgeSpec
        self.baseAppearance = baseAppearance
        self.showOnAllDisplays = showOnAllDisplays
        self.requireLiveSignal = requireLiveSignal
        self.accentColorOverride = accentColorOverride
    }
}

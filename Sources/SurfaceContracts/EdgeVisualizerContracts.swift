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

    enum CodingKeys: String, CodingKey {
        case edge
        case depthPt, snakeDepthPt = "depth_pt"
        case signalSource, snakeSignalSource = "signal_source"
        case styleOverride, snakeStyleOverride = "style_override"
        case colorModeOverride, snakeColorModeOverride = "color_mode_override"
        case solidColorHexOverride, snakeSolidColorHexOverride = "solid_color_hex_override"
        case paletteHexStopsOverride, snakePaletteHexStopsOverride = "palette_hex_stops_override"
        case opacityOverride, snakeOpacityOverride = "opacity_override"
        case sensitivityOverride, snakeSensitivityOverride = "sensitivity_override"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let edge = try c.decode(VisualizerScreenEdge.self, forKey: .edge)
        let depthPt = try c.decodeIfPresent(Double.self, forKey: .depthPt)
            ?? c.decodeIfPresent(Double.self, forKey: .snakeDepthPt)
            ?? MenuBarVisualizerConfig.defaultEdgeDepthPt
        let signalSource = try c.decodeIfPresent(EdgeVisualizerSignalSource.self, forKey: .signalSource)
            ?? c.decodeIfPresent(EdgeVisualizerSignalSource.self, forKey: .snakeSignalSource)
            ?? .systemAudio
        let styleOverride = try c.decodeIfPresent(MenuBarVisualizerStyle.self, forKey: .styleOverride)
            ?? c.decodeIfPresent(MenuBarVisualizerStyle.self, forKey: .snakeStyleOverride)
        let colorModeOverride = try c.decodeIfPresent(MenuBarVisualizerColorMode.self, forKey: .colorModeOverride)
            ?? c.decodeIfPresent(MenuBarVisualizerColorMode.self, forKey: .snakeColorModeOverride)
        let solidColorHexOverride = try c.decodeIfPresent(String.self, forKey: .solidColorHexOverride)
            ?? c.decodeIfPresent(String.self, forKey: .snakeSolidColorHexOverride)
        let paletteHexStopsOverride = try c.decodeIfPresent([String].self, forKey: .paletteHexStopsOverride)
            ?? c.decodeIfPresent([String].self, forKey: .snakePaletteHexStopsOverride)
        let opacityOverride = try c.decodeIfPresent(Double.self, forKey: .opacityOverride)
            ?? c.decodeIfPresent(Double.self, forKey: .snakeOpacityOverride)
        let sensitivityOverride = try c.decodeIfPresent(Double.self, forKey: .sensitivityOverride)
            ?? c.decodeIfPresent(Double.self, forKey: .snakeSensitivityOverride)
        self.init(
            edge: edge,
            depthPt: depthPt,
            signalSource: signalSource,
            styleOverride: styleOverride,
            colorModeOverride: colorModeOverride,
            solidColorHexOverride: solidColorHexOverride,
            paletteHexStopsOverride: paletteHexStopsOverride,
            opacityOverride: opacityOverride,
            sensitivityOverride: sensitivityOverride
        )
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(edge, forKey: .edge)
        try c.encode(depthPt, forKey: .depthPt)
        try c.encode(signalSource, forKey: .signalSource)
        try c.encodeIfPresent(styleOverride, forKey: .styleOverride)
        try c.encodeIfPresent(colorModeOverride, forKey: .colorModeOverride)
        try c.encodeIfPresent(solidColorHexOverride, forKey: .solidColorHexOverride)
        try c.encodeIfPresent(paletteHexStopsOverride, forKey: .paletteHexStopsOverride)
        try c.encodeIfPresent(opacityOverride, forKey: .opacityOverride)
        try c.encodeIfPresent(sensitivityOverride, forKey: .sensitivityOverride)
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
    /// When true, suppresses all lower-priority leases across all 4 screen edges (even non-overlapping ones).
    public var preemptsLowerPriorityLeases: Bool

    public static let musicSystemEventPriority = 100
    public static let extensionDefaultPriority = 150
    public static let surroundPlayerPriority = 180
    public static let callsExtensionPriority = 200
    public static let previewSimulationPriority = 500

    enum CodingKeys: String, CodingKey {
        case id
        case ownerId, snakeOwnerId = "owner_id"
        case priority
        case edges
        case appearance
        case showOnAllDisplays, snakeShowOnAllDisplays = "show_on_all_displays"
        case requireLiveSignal, snakeRequireLiveSignal = "require_live_signal"
        case accentColorOverride, snakeAccentColorOverride = "accent_color_override"
        case preemptsLowerPriorityLeases, snakePreemptsLowerPriorityLeases = "preempts_lower_priority_leases"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let id = try c.decode(String.self, forKey: .id)
        let ownerId = try c.decodeIfPresent(String.self, forKey: .ownerId)
            ?? c.decodeIfPresent(String.self, forKey: .snakeOwnerId)
            ?? id
        let priority = try c.decodeIfPresent(Int.self, forKey: .priority)
            ?? Self.extensionDefaultPriority
        let edges = try c.decode([EdgeVisualizerEdgeSpec].self, forKey: .edges)
        let appearance = try c.decodeIfPresent(MenuBarVisualizerConfig.self, forKey: .appearance) ?? .default
        let showOnAllDisplays = try c.decodeIfPresent(Bool.self, forKey: .showOnAllDisplays)
            ?? c.decodeIfPresent(Bool.self, forKey: .snakeShowOnAllDisplays)
            ?? true
        let requireLiveSignal = try c.decodeIfPresent(Bool.self, forKey: .requireLiveSignal)
            ?? c.decodeIfPresent(Bool.self, forKey: .snakeRequireLiveSignal)
            ?? true
        let accentColorOverride = try c.decodeIfPresent(SurfaceMediaAccentColor.self, forKey: .accentColorOverride)
            ?? c.decodeIfPresent(SurfaceMediaAccentColor.self, forKey: .snakeAccentColorOverride)
        let preemptsLowerPriorityLeases = try c.decodeIfPresent(Bool.self, forKey: .preemptsLowerPriorityLeases)
            ?? c.decodeIfPresent(Bool.self, forKey: .snakePreemptsLowerPriorityLeases)
            ?? false
        self.init(
            id: id,
            ownerId: ownerId,
            priority: priority,
            edges: edges,
            appearance: appearance,
            showOnAllDisplays: showOnAllDisplays,
            requireLiveSignal: requireLiveSignal,
            accentColorOverride: accentColorOverride,
            preemptsLowerPriorityLeases: preemptsLowerPriorityLeases
        )
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(ownerId, forKey: .ownerId)
        try c.encode(priority, forKey: .priority)
        try c.encode(edges, forKey: .edges)
        try c.encode(appearance, forKey: .appearance)
        try c.encode(showOnAllDisplays, forKey: .showOnAllDisplays)
        try c.encode(requireLiveSignal, forKey: .requireLiveSignal)
        try c.encodeIfPresent(accentColorOverride, forKey: .accentColorOverride)
        if preemptsLowerPriorityLeases {
            try c.encode(preemptsLowerPriorityLeases, forKey: .preemptsLowerPriorityLeases)
        }
    }

    public init(
        id: String,
        ownerId: String,
        priority: Int = EdgeVisualizerLease.extensionDefaultPriority,
        edges: [EdgeVisualizerEdgeSpec],
        appearance: MenuBarVisualizerConfig = .default,
        showOnAllDisplays: Bool = true,
        requireLiveSignal: Bool = true,
        accentColorOverride: SurfaceMediaAccentColor? = nil,
        preemptsLowerPriorityLeases: Bool = false
    ) {
        self.id = id
        self.ownerId = ownerId
        self.priority = priority
        self.edges = edges
        self.appearance = appearance.clamped()
        self.showOnAllDisplays = showOnAllDisplays
        self.requireLiveSignal = requireLiveSignal
        self.accentColorOverride = accentColorOverride
        self.preemptsLowerPriorityLeases = preemptsLowerPriorityLeases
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

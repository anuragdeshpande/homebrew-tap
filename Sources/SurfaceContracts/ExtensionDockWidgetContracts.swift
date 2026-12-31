import Foundation

/// Defines how a Dock Widget responds when the pointer hovers over its collapsed tile.
public enum DockWidgetHoverBehavior: String, Codable, Equatable, Sendable {
    /// Expands horizontally into the preview pill (default for all legacy widgets).
    case preview
    /// Stays square at rest with a subtle hover scale and floating pill label.
    case tooltipOnly = "tooltip_only"
    /// Automatically expands vertically after a short hover dwell.
    case expandOnHover = "expand_on_hover"

    public init(from decoder: Decoder) throws {
        let raw = (try? decoder.singleValueContainer().decode(String.self))?.lowercased() ?? "preview"
        switch raw {
        case "tooltip_only", "tooltiponly", "tooltip":
            self = .tooltipOnly
        case "expand_on_hover", "expandonhover", "expand":
            self = .expandOnHover
        default:
            self = .preview
        }
    }
}

/// Generic 3-state Dock Widget specification emitted by out-of-process extensions via `set_dock_widget` / `set_dock_widgets`.
public struct ExtensionDockWidgetSpec: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let previewWidth: Double
    public let expandedWidth: Double
    public let expandedHeight: Double
    public let defaultSquare: ExtensionSDUINode
    public let hoverExpanded: ExtensionSDUINode?
    public let verticalExpanded: ExtensionSDUINode?
    public let allowsVerticalExpansion: Bool
    public let dockIconBinding: DockIconBindingSpec?
    public let isLoading: Bool
    public let edgeToEdgeAtRest: Bool
    public let hoverBehavior: DockWidgetHoverBehavior
    public let hoverLabel: String?
    public let acceptsFileDrops: Bool
    public let tintHex: String?
    public let defaultEnabled: Bool
    public let multiView: DockWidgetMultiViewSpec?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case previewWidth = "preview_width"
        case camelPreviewWidth = "previewWidth"
        case expandedWidth = "expanded_width"
        case camelExpandedWidth = "expandedWidth"
        case expandedHeight = "expanded_height"
        case camelExpandedHeight = "expandedHeight"
        case defaultSquare = "default_square"
        case camelDefaultSquare = "defaultSquare"
        case hoverExpanded = "hover_expanded"
        case camelHoverExpanded = "hoverExpanded"
        case verticalExpanded = "vertical_expanded"
        case camelVerticalExpanded = "verticalExpanded"
        case allowsVerticalExpansion = "allows_vertical_expansion"
        case camelAllowsVerticalExpansion = "allowsVerticalExpansion"
        case dockIconBinding = "dock_icon_binding"
        case camelDockIconBinding = "dockIconBinding"
        case allowsMultipleAppBindings = "allows_multiple_app_bindings"
        case camelAllowsMultipleAppBindings = "allowsMultipleAppBindings"
        case isLoading = "is_loading"
        case camelIsLoading = "isLoading"
        case edgeToEdgeAtRest = "edge_to_edge_at_rest"
        case camelEdgeToEdgeAtRest = "edgeToEdgeAtRest"
        case hoverBehavior = "hover_behavior"
        case camelHoverBehavior = "hoverBehavior"
        case hoverLabel = "hover_label"
        case camelHoverLabel = "hoverLabel"
        case acceptsFileDrops = "accepts_file_drops"
        case camelAcceptsFileDrops = "acceptsFileDrops"
        case tintHex = "tint_hex"
        case camelTintHex = "tintHex"
        case defaultEnabled = "default_enabled"
        case camelDefaultEnabled = "defaultEnabled"
        case multiView = "multi_view"
        case camelMultiView = "multiView"
    }

    public init(
        id: String,
        title: String = "Extension Widget",
        previewWidth: Double = 320,
        expandedWidth: Double = 336,
        expandedHeight: Double = 460,
        defaultSquare: ExtensionSDUINode,
        hoverExpanded: ExtensionSDUINode? = nil,
        verticalExpanded: ExtensionSDUINode? = nil,
        allowsVerticalExpansion: Bool? = nil,
        dockIconBinding: DockIconBindingSpec? = nil,
        isLoading: Bool = false,
        edgeToEdgeAtRest: Bool = false,
        hoverBehavior: DockWidgetHoverBehavior = .preview,
        hoverLabel: String? = nil,
        acceptsFileDrops: Bool = false,
        tintHex: String? = nil,
        defaultEnabled: Bool = false,
        multiView: DockWidgetMultiViewSpec? = nil
    ) {
        self.id = id
        self.title = title
        self.previewWidth = previewWidth
        self.expandedWidth = expandedWidth
        self.expandedHeight = expandedHeight
        self.defaultSquare = defaultSquare
        self.hoverExpanded = hoverExpanded
        self.verticalExpanded = verticalExpanded
        self.allowsVerticalExpansion = allowsVerticalExpansion ?? (verticalExpanded != nil)
        self.dockIconBinding = dockIconBinding
        self.isLoading = isLoading
        self.edgeToEdgeAtRest = edgeToEdgeAtRest
        self.hoverBehavior = hoverBehavior
        self.hoverLabel = hoverLabel
        self.acceptsFileDrops = acceptsFileDrops
        self.tintHex = tintHex
        self.defaultEnabled = defaultEnabled
        self.multiView = multiView
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decodeIfPresent(String.self, forKey: .title) ?? id
        self.previewWidth = try c.decodeIfPresent(Double.self, forKey: .previewWidth)
            ?? c.decodeIfPresent(Double.self, forKey: .camelPreviewWidth)
            ?? 320
        self.expandedWidth = try c.decodeIfPresent(Double.self, forKey: .expandedWidth)
            ?? c.decodeIfPresent(Double.self, forKey: .camelExpandedWidth)
            ?? 336
        self.expandedHeight = try c.decodeIfPresent(Double.self, forKey: .expandedHeight)
            ?? c.decodeIfPresent(Double.self, forKey: .camelExpandedHeight)
            ?? 460
        self.defaultSquare = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .defaultSquare)
            ?? c.decode(ExtensionSDUINode.self, forKey: .camelDefaultSquare)
        self.hoverExpanded = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .hoverExpanded)
            ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelHoverExpanded)
        let decodedVertical = try c.decodeIfPresent(ExtensionSDUINode.self, forKey: .verticalExpanded)
            ?? c.decodeIfPresent(ExtensionSDUINode.self, forKey: .camelVerticalExpanded)
        self.verticalExpanded = decodedVertical
        self.allowsVerticalExpansion = try c.decodeIfPresent(Bool.self, forKey: .allowsVerticalExpansion)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelAllowsVerticalExpansion)
            ?? (decodedVertical != nil)
        let decodedBinding = try c.decodeIfPresent(DockIconBindingSpec.self, forKey: .dockIconBinding)
            ?? c.decodeIfPresent(DockIconBindingSpec.self, forKey: .camelDockIconBinding)
        let topLevelAllowsMultiple = try c.decodeIfPresent(Bool.self, forKey: .allowsMultipleAppBindings)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelAllowsMultipleAppBindings)
            ?? false
        if let binding = decodedBinding, topLevelAllowsMultiple, !binding.allowsMultipleAppBindings {
            self.dockIconBinding = DockIconBindingSpec(
                target: binding.target,
                placementCapability: binding.placementCapability,
                supportsDynamicTint: binding.supportsDynamicTint,
                allowsMultipleAppBindings: true
            )
        } else {
            self.dockIconBinding = decodedBinding
        }
        self.isLoading = try c.decodeIfPresent(Bool.self, forKey: .isLoading)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsLoading)
            ?? false
        self.edgeToEdgeAtRest = try c.decodeIfPresent(Bool.self, forKey: .edgeToEdgeAtRest)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelEdgeToEdgeAtRest)
            ?? false
        self.hoverBehavior = try c.decodeIfPresent(DockWidgetHoverBehavior.self, forKey: .hoverBehavior)
            ?? c.decodeIfPresent(DockWidgetHoverBehavior.self, forKey: .camelHoverBehavior)
            ?? .preview
        self.hoverLabel = try c.decodeIfPresent(String.self, forKey: .hoverLabel)
            ?? c.decodeIfPresent(String.self, forKey: .camelHoverLabel)
        self.acceptsFileDrops = try c.decodeIfPresent(Bool.self, forKey: .acceptsFileDrops)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelAcceptsFileDrops)
            ?? false
        self.tintHex = try c.decodeIfPresent(String.self, forKey: .tintHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelTintHex)
        self.defaultEnabled = try c.decodeIfPresent(Bool.self, forKey: .defaultEnabled)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelDefaultEnabled)
            ?? false
        self.multiView = try c.decodeIfPresent(DockWidgetMultiViewSpec.self, forKey: .multiView)
            ?? c.decodeIfPresent(DockWidgetMultiViewSpec.self, forKey: .camelMultiView)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(previewWidth, forKey: .previewWidth)
        try c.encode(expandedWidth, forKey: .expandedWidth)
        try c.encode(expandedHeight, forKey: .expandedHeight)
        try c.encode(defaultSquare, forKey: .defaultSquare)
        try c.encodeIfPresent(hoverExpanded, forKey: .hoverExpanded)
        try c.encodeIfPresent(verticalExpanded, forKey: .verticalExpanded)
        try c.encode(allowsVerticalExpansion, forKey: .allowsVerticalExpansion)
        try c.encodeIfPresent(dockIconBinding, forKey: .dockIconBinding)
        if isLoading {
            try c.encode(isLoading, forKey: .isLoading)
        }
        if edgeToEdgeAtRest {
            try c.encode(edgeToEdgeAtRest, forKey: .edgeToEdgeAtRest)
        }
        if hoverBehavior != .preview {
            try c.encode(hoverBehavior, forKey: .hoverBehavior)
        }
        try c.encodeIfPresent(hoverLabel, forKey: .hoverLabel)
        if acceptsFileDrops {
            try c.encode(acceptsFileDrops, forKey: .acceptsFileDrops)
        }
        try c.encodeIfPresent(tintHex, forKey: .tintHex)
        if defaultEnabled {
            try c.encode(defaultEnabled, forKey: .defaultEnabled)
        }
        try c.encodeIfPresent(multiView, forKey: .multiView)
    }
}

import Foundation

/// Metadata describing a connected or simulated multi-touch trackpad surface.
public struct TrackpadDeviceInfo: Codable, Equatable, Sendable, Identifiable {
    public var id: UInt64 { deviceId }
    public let deviceId: UInt64
    public let name: String
    public let isBuiltIn: Bool
    public let supportsActuation: Bool
    public let surfaceWidthMM: Double
    public let surfaceHeightMM: Double

    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case name
        case isBuiltIn = "is_built_in"
        case supportsActuation = "supports_actuation"
        case surfaceWidthMM = "surface_width_mm"
        case surfaceHeightMM = "surface_height_mm"
    }

    public init(
        deviceId: UInt64,
        name: String,
        isBuiltIn: Bool,
        supportsActuation: Bool,
        surfaceWidthMM: Double = 160.0,
        surfaceHeightMM: Double = 100.0
    ) {
        self.deviceId = deviceId
        self.name = name
        self.isBuiltIn = isBuiltIn
        self.supportsActuation = supportsActuation
        self.surfaceWidthMM = surfaceWidthMM
        self.surfaceHeightMM = surfaceHeightMM
    }
}

/// A single normalized touch contact reported by the host trackpad bridge.
public struct TrackpadTouchPoint: Codable, Equatable, Sendable {
    public let identifier: Int
    public let fingerId: Int
    public let state: Int
    /// Normalized X position in `[0.0, 1.0]` (left to right).
    public let x: Double
    /// Normalized Y position in `[0.0, 1.0]` (bottom to top in MultitouchSupport coords).
    public let y: Double
    public let velocityX: Double
    public let velocityY: Double
    public let majorAxis: Double
    public let minorAxis: Double
    public let size: Double
    public let density: Double
    public let angle: Double

    enum CodingKeys: String, CodingKey {
        case identifier
        case fingerId = "finger_id"
        case state, x, y
        case velocityX = "velocity_x"
        case velocityY = "velocity_y"
        case majorAxis = "major_axis"
        case minorAxis = "minor_axis"
        case size, density, angle
    }

    public init(
        identifier: Int,
        fingerId: Int = 0,
        state: Int,
        x: Double,
        y: Double,
        velocityX: Double = 0,
        velocityY: Double = 0,
        majorAxis: Double = 6.0,
        minorAxis: Double = 5.0,
        size: Double = 1.0,
        density: Double = 1.0,
        angle: Double = 0
    ) {
        self.identifier = identifier
        self.fingerId = fingerId
        self.state = state
        self.x = x
        self.y = y
        self.velocityX = velocityX
        self.velocityY = velocityY
        self.majorAxis = majorAxis
        self.minorAxis = minorAxis
        self.size = size
        self.density = density
        self.angle = angle
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        identifier = try c.decode(Int.self, forKey: .identifier)
        fingerId = try c.decodeIfPresent(Int.self, forKey: .fingerId) ?? 0
        state = try c.decode(Int.self, forKey: .state)
        x = try c.decode(Double.self, forKey: .x)
        y = try c.decode(Double.self, forKey: .y)
        velocityX = try c.decodeIfPresent(Double.self, forKey: .velocityX) ?? 0
        velocityY = try c.decodeIfPresent(Double.self, forKey: .velocityY) ?? 0
        majorAxis = try c.decodeIfPresent(Double.self, forKey: .majorAxis) ?? 6.0
        minorAxis = try c.decodeIfPresent(Double.self, forKey: .minorAxis) ?? 5.0
        size = try c.decodeIfPresent(Double.self, forKey: .size) ?? 1.0
        density = try c.decodeIfPresent(Double.self, forKey: .density) ?? 1.0
        angle = try c.decodeIfPresent(Double.self, forKey: .angle) ?? 0
    }

    /// True while the contact is actively touching the surface (`making`/`touching`/`starting`).
    public var isActiveContact: Bool {
        (1...5).contains(state)
    }
}

/// Snapshot of all contacts on a trackpad at a single instant.
public struct TrackpadTouchFrame: Codable, Equatable, Sendable {
    public let deviceId: UInt64
    public let timestamp: Double
    public let isBuiltIn: Bool
    public let touches: [TrackpadTouchPoint]
    public let simulated: Bool

    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case timestamp
        case isBuiltIn = "is_built_in"
        case touches
        case simulated
    }

    public init(
        deviceId: UInt64,
        timestamp: Double,
        isBuiltIn: Bool,
        touches: [TrackpadTouchPoint],
        simulated: Bool = false
    ) {
        self.deviceId = deviceId
        self.timestamp = timestamp
        self.isBuiltIn = isBuiltIn
        self.touches = touches
        self.simulated = simulated
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        deviceId = try c.decode(UInt64.self, forKey: .deviceId)
        timestamp = try c.decode(Double.self, forKey: .timestamp)
        isBuiltIn = try c.decodeIfPresent(Bool.self, forKey: .isBuiltIn) ?? true
        touches = try c.decodeIfPresent([TrackpadTouchPoint].self, forKey: .touches) ?? []
        simulated = try c.decodeIfPresent(Bool.self, forKey: .simulated) ?? false
    }
}

/// Edge-margin + 2D grid palm rejection mask enforced by the host event-tap filter.
public struct TrackpadPalmRejectionMask: Codable, Equatable, Sendable {
    public let deviceId: UInt64?
    public let enabled: Bool
    public let gridWidth: Int
    public let gridHeight: Int
    public let blockedCells: [Bool]
    public let leftMargin: Double
    public let rightMargin: Double
    public let topMargin: Double
    public let bottomMargin: Double
    public let maxPalmSize: Double
    public let typingGraceMs: Int

    enum CodingKeys: String, CodingKey {
        case deviceId = "device_id"
        case enabled
        case gridWidth = "grid_width"
        case gridHeight = "grid_height"
        case blockedCells = "blocked_cells"
        case leftMargin = "left_margin"
        case rightMargin = "right_margin"
        case topMargin = "top_margin"
        case bottomMargin = "bottom_margin"
        case maxPalmSize = "max_palm_size"
        case typingGraceMs = "typing_grace_ms"
    }

    public init(
        deviceId: UInt64? = nil,
        enabled: Bool = true,
        gridWidth: Int = 32,
        gridHeight: Int = 20,
        blockedCells: [Bool] = [],
        leftMargin: Double = 0.08,
        rightMargin: Double = 0.08,
        topMargin: Double = 0.0,
        bottomMargin: Double = 0.04,
        maxPalmSize: Double = 2.6,
        typingGraceMs: Int = 350
    ) {
        self.deviceId = deviceId
        self.enabled = enabled
        self.gridWidth = max(1, gridWidth)
        self.gridHeight = max(1, gridHeight)
        if blockedCells.count == self.gridWidth * self.gridHeight {
            self.blockedCells = blockedCells
        } else {
            self.blockedCells = Array(repeating: false, count: self.gridWidth * self.gridHeight)
        }
        self.leftMargin = min(max(0, leftMargin), 0.45)
        self.rightMargin = min(max(0, rightMargin), 0.45)
        self.topMargin = min(max(0, topMargin), 0.45)
        self.bottomMargin = min(max(0, bottomMargin), 0.45)
        self.maxPalmSize = max(0.5, maxPalmSize)
        self.typingGraceMs = max(0, typingGraceMs)
    }

    /// Evaluates whether a single contact coordinate falls inside a blocked edge margin or cell.
    public func isPointBlocked(x: Double, y: Double) -> Bool {
        let clampedX = min(max(0.0, x), 1.0)
        let clampedY = min(max(0.0, y), 1.0)
        if clampedX < leftMargin || clampedX > (1.0 - rightMargin) { return true }
        if clampedY < bottomMargin || clampedY > (1.0 - topMargin) { return true }
        guard blockedCells.count == gridWidth * gridHeight else { return false }
        let col = min(gridWidth - 1, max(0, Int(clampedX * Double(gridWidth))))
        // Row 0 in the UI grid is the top edge (y near 1.0).
        let row = min(gridHeight - 1, max(0, Int((1.0 - clampedY) * Double(gridHeight))))
        return blockedCells[row * gridWidth + col]
    }
}

/// Priority lane used by `HostHapticActuatorBridge` so UI ticks duck surface textures.
public enum HapticPulsePriority: String, Codable, Equatable, Sendable {
    case backgroundTexture = "background_texture"
    case uiTick = "ui_tick"
    case actionConfirm = "action_confirm"

    public var rank: Int {
        switch self {
        case .backgroundTexture: return 0
        case .uiTick: return 1
        case .actionConfirm: return 2
        }
    }
}

/// Semantic strength mapped to `MTActuator` actuation IDs and `NSHapticFeedbackManager` fallback.
public enum HapticPulseStrength: String, Codable, Equatable, Sendable, CaseIterable {
    case whisper
    case soft
    case medium
    case firm
    case sharp

    /// Verified Force Touch `MTActuator` actuation IDs (`tpad_act_plist`).
    public var actuationID: Int32 {
        switch self {
        case .whisper: return 1
        case .soft: return 3
        case .medium: return 4
        case .firm: return 5
        case .sharp: return 6
        }
    }
}

/// Target hardware selection for haptic output requests.
public enum HapticDeviceTarget: Codable, Equatable, Sendable {
    case all
    case builtInTrackpad
    case externalTrackpad
    case hapticMouse
    case device(UInt64)

    enum CodingKeys: String, CodingKey {
        case kind
        case deviceId = "device_id"
    }

    public init(from decoder: Decoder) throws {
        if let raw = try? decoder.singleValueContainer().decode(String.self) {
            switch raw {
            case "built_in_trackpad", "builtInTrackpad": self = .builtInTrackpad
            case "external_trackpad", "externalTrackpad": self = .externalTrackpad
            case "haptic_mouse", "hapticMouse": self = .hapticMouse
            default: self = .all
            }
            return
        }
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decodeIfPresent(String.self, forKey: .kind) ?? "all"
        switch kind {
        case "built_in_trackpad", "builtInTrackpad": self = .builtInTrackpad
        case "external_trackpad", "externalTrackpad": self = .externalTrackpad
        case "haptic_mouse", "hapticMouse": self = .hapticMouse
        case "device":
            let id = try c.decode(UInt64.self, forKey: .deviceId)
            self = .device(id)
        default:
            self = .all
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .all:
            try c.encode("all", forKey: .kind)
        case .builtInTrackpad:
            try c.encode("built_in_trackpad", forKey: .kind)
        case .externalTrackpad:
            try c.encode("external_trackpad", forKey: .kind)
        case .hapticMouse:
            try c.encode("haptic_mouse", forKey: .kind)
        case .device(let id):
            try c.encode("device", forKey: .kind)
            try c.encode(id, forKey: .deviceId)
        }
    }
}

/// Request sent by an extension to trigger one haptic pulse on matching hardware.
public struct HapticPulseRequest: Codable, Equatable, Sendable {
    public let strength: HapticPulseStrength
    public let delayMs: Int
    public let target: HapticDeviceTarget
    public let priority: HapticPulsePriority
    /// Optional Logitech HID++ `0x19B0` waveform ID (0...15).
    /// Canonical OpenLogi mappings: `1` = DampStateChange (confirm), `4` = SubtleCollision (hover tick).
    public let mouseWaveformId: UInt8?

    enum CodingKeys: String, CodingKey {
        case strength
        case delayMs = "delay_ms"
        case target
        case priority
        case mouseWaveformId = "mouse_waveform_id"
    }

    public init(
        strength: HapticPulseStrength = .soft,
        delayMs: Int = 0,
        target: HapticDeviceTarget = .all,
        priority: HapticPulsePriority = .uiTick,
        mouseWaveformId: UInt8? = nil
    ) {
        self.strength = strength
        self.delayMs = max(0, min(delayMs, 2000))
        self.target = target
        self.priority = priority
        self.mouseWaveformId = mouseWaveformId.map { min($0, 15) }
    }
}

/// Connected or simulated haptic output device reported by `HostHapticActuatorBridge`.
public struct HapticDeviceDescriptor: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    /// `"built_in_trackpad"`, `"external_trackpad"`, or `"haptic_mouse"`.
    public let kind: String
    public let name: String
    public let connected: Bool
    public let reachable: Bool

    public init(id: String, kind: String, name: String, connected: Bool, reachable: Bool) {
        self.id = id
        self.kind = kind
        self.name = name
        self.connected = connected
        self.reachable = reachable
    }
}

/// Accessibility element snapshot emitted by `HostCursorElementBridge`.
public struct CursorHoverElementSnapshot: Codable, Equatable, Sendable {
    public let x: Double
    public let y: Double
    public let role: String
    public let subrole: String?
    public let title: String?
    public let appBundleId: String?
    public let isInteractive: Bool
    public let frameX: Double
    public let frameY: Double
    public let frameWidth: Double
    public let frameHeight: Double
    public let cursorShape: String

    enum CodingKeys: String, CodingKey {
        case x, y, role, subrole, title
        case appBundleId = "app_bundle_id"
        case isInteractive = "is_interactive"
        case frameX = "frame_x"
        case frameY = "frame_y"
        case frameWidth = "frame_width"
        case frameHeight = "frame_height"
        case cursorShape = "cursor_shape"
    }

    public init(
        x: Double,
        y: Double,
        role: String,
        subrole: String? = nil,
        title: String? = nil,
        appBundleId: String? = nil,
        isInteractive: Bool,
        frameX: Double = 0,
        frameY: Double = 0,
        frameWidth: Double = 0,
        frameHeight: Double = 0,
        cursorShape: String = "arrow"
    ) {
        self.x = x
        self.y = y
        self.role = role
        self.subrole = subrole
        self.title = title
        self.appBundleId = appBundleId
        self.isInteractive = isInteractive
        self.frameX = frameX
        self.frameY = frameY
        self.frameWidth = frameWidth
        self.frameHeight = frameHeight
        self.cursorShape = cursorShape
    }
}

/// Native SDUI 2D heatmap + editable boolean mask grid (used for palm rejection maps & similar tools).
public struct SDUIZoneGridSpec: Codable, Equatable, Sendable {
    public let gridWidth: Int
    public let gridHeight: Int
    public let heatValues: [Double]
    public let maskCells: [Bool]
    public let editable: Bool
    public let showMargins: Bool
    public let leftMargin: Double
    public let rightMargin: Double
    public let topMargin: Double
    public let bottomMargin: Double
    public let caption: String?
    public let actionId: String
    public let calibrationPrompt: String?
    public let enableCalibrationStudio: Bool

    enum CodingKeys: String, CodingKey {
        case gridWidth = "grid_width"
        case gridHeight = "grid_height"
        case heatValues = "heat_values"
        case maskCells = "mask_cells"
        case editable
        case showMargins = "show_margins"
        case leftMargin = "left_margin"
        case rightMargin = "right_margin"
        case topMargin = "top_margin"
        case bottomMargin = "bottom_margin"
        case caption
        case actionId = "action_id"
        case calibrationPrompt = "calibration_prompt"
        case enableCalibrationStudio = "enable_calibration_studio"
    }

    public init(
        gridWidth: Int = 32,
        gridHeight: Int = 20,
        heatValues: [Double] = [],
        maskCells: [Bool] = [],
        editable: Bool = true,
        showMargins: Bool = true,
        leftMargin: Double = 0,
        rightMargin: Double = 0,
        topMargin: Double = 0,
        bottomMargin: Double = 0,
        caption: String? = nil,
        actionId: String,
        calibrationPrompt: String? = nil,
        enableCalibrationStudio: Bool = false
    ) {
        self.gridWidth = max(1, gridWidth)
        self.gridHeight = max(1, gridHeight)
        let total = self.gridWidth * self.gridHeight
        self.heatValues = heatValues.count == total ? heatValues : Array(repeating: 0.0, count: total)
        self.maskCells = maskCells.count == total ? maskCells : Array(repeating: false, count: total)
        self.editable = editable
        self.showMargins = showMargins
        self.leftMargin = min(max(0, leftMargin), 0.45)
        self.rightMargin = min(max(0, rightMargin), 0.45)
        self.topMargin = min(max(0, topMargin), 0.45)
        self.bottomMargin = min(max(0, bottomMargin), 0.45)
        self.caption = caption
        self.actionId = actionId
        self.calibrationPrompt = calibrationPrompt
        self.enableCalibrationStudio = enableCalibrationStudio
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let width = try c.decodeIfPresent(Int.self, forKey: .gridWidth) ?? 32
        let height = try c.decodeIfPresent(Int.self, forKey: .gridHeight) ?? 20
        self.init(
            gridWidth: width,
            gridHeight: height,
            heatValues: try c.decodeIfPresent([Double].self, forKey: .heatValues) ?? [],
            maskCells: try c.decodeIfPresent([Bool].self, forKey: .maskCells) ?? [],
            editable: try c.decodeIfPresent(Bool.self, forKey: .editable) ?? true,
            showMargins: try c.decodeIfPresent(Bool.self, forKey: .showMargins) ?? true,
            leftMargin: try c.decodeIfPresent(Double.self, forKey: .leftMargin) ?? 0,
            rightMargin: try c.decodeIfPresent(Double.self, forKey: .rightMargin) ?? 0,
            topMargin: try c.decodeIfPresent(Double.self, forKey: .topMargin) ?? 0,
            bottomMargin: try c.decodeIfPresent(Double.self, forKey: .bottomMargin) ?? 0,
            caption: try c.decodeIfPresent(String.self, forKey: .caption),
            actionId: try c.decode(String.self, forKey: .actionId),
            calibrationPrompt: try c.decodeIfPresent(String.self, forKey: .calibrationPrompt),
            enableCalibrationStudio: try c.decodeIfPresent(Bool.self, forKey: .enableCalibrationStudio) ?? false
        )
    }
}

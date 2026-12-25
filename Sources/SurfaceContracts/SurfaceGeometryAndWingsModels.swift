import Foundation

public struct SurfacePoint: Codable, Equatable, Sendable {
    public let x: Double
    public let y: Double

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }
}

public struct SurfaceSize: Codable, Equatable, Sendable {
    public let width: Double
    public let height: Double

    public init(width: Double, height: Double) {
        self.width = width
        self.height = height
    }
}

public struct SurfaceRect: Codable, Equatable, Sendable {
    public let origin: SurfacePoint
    public let size: SurfaceSize

    public init(origin: SurfacePoint, size: SurfaceSize) {
        self.origin = origin
        self.size = size
    }

    public init(x: Double, y: Double, width: Double, height: Double) {
        self.origin = SurfacePoint(x: x, y: y)
        self.size = SurfaceSize(width: width, height: height)
    }
}

/// Trigger that opened the surface's partial-expansion detail tier beneath the compact bar.
public enum SurfacePartialExpansionTrigger: String, Codable, Equatable, CaseIterable, Sendable {
    /// Opened by pointer hover over the surface cutout, wings, or island.
    case hover
    /// Opened automatically by an event presenting rich completion/info details (e.g. download complete, install complete).
    case eventPresentation
    /// Opened explicitly by a CLI command, keyboard action, or extension request.
    case programmatic
}

/// Configured surface expansion behavior for extension live activities (such as mirrored phone notifications).
public enum ExtensionLiveActivityPresentationMode: String, Codable, Equatable, CaseIterable, Sendable {
    /// Compact wings/island summary only; hovering reveals the detail preview.
    case minimal
    /// Automatically expands the partial detail card with notification summary and action buttons.
    case partial
    /// Automatically expands the full card with full body text, inline reply (if supported), and action buttons.
    case full
}

public enum SurfaceTransferPhase: String, Codable, Equatable, Sendable {
    case prompt
    case downloading
    case installing
    case restarting
    case trashPrompt
    case downloadCompleted
}

/// Completion state for an individual segment in a multi-item transfer progress bar.
public enum SurfaceTransferSegmentStatus: String, Codable, Equatable, Sendable {
    case pending
    case active
    case completed
    case failed
}

/// Platform-neutral descriptor for one item inside a combined segmented transfer progress bar.
public struct SurfaceTransferSegment: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let label: String
    public let iconName: String?
    public let progress: Double
    public let status: SurfaceTransferSegmentStatus

    public init(
        id: String,
        label: String,
        iconName: String? = nil,
        progress: Double = 0.0,
        status: SurfaceTransferSegmentStatus = .pending
    ) {
        self.id = id
        self.label = label
        self.iconName = iconName
        self.progress = min(1.0, max(0.0, progress))
        self.status = status
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case label
        case iconName
        case progress
        case status
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(String.self, forKey: .id)
        self.label = try container.decode(String.self, forKey: .label)
        self.iconName = try container.decodeIfPresent(String.self, forKey: .iconName)
        let rawProgress = try container.decodeIfPresent(Double.self, forKey: .progress) ?? 0.0
        self.progress = min(1.0, max(0.0, rawProgress))
        self.status = try container.decode(SurfaceTransferSegmentStatus.self, forKey: .status)
    }
}

public struct SurfaceTransferState: Codable, Equatable, Sendable {
    public let phase: SurfaceTransferPhase
    public let progress: Double?
    public let hoverText: String
    public let actionId: String?
    public let downloads: [DownloadProgressSnapshot]?
    public let segments: [SurfaceTransferSegment]?

    public init(
        phase: SurfaceTransferPhase,
        progress: Double? = nil,
        hoverText: String,
        actionId: String? = nil,
        downloads: [DownloadProgressSnapshot]? = nil,
        segments: [SurfaceTransferSegment]? = nil
    ) {
        self.phase = phase
        self.progress = progress.map { min(1.0, max(0.0, $0)) }
        self.hoverText = hoverText
        self.actionId = actionId
        self.downloads = downloads
        self.segments = segments
    }

    private enum CodingKeys: String, CodingKey {
        case phase
        case progress
        case hoverText
        case actionId
        case downloads
        case segments
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.phase = try container.decode(SurfaceTransferPhase.self, forKey: .phase)
        let rawProgress = try container.decodeIfPresent(Double.self, forKey: .progress)
        self.progress = rawProgress.map { min(1.0, max(0.0, $0)) }
        self.hoverText = try container.decode(String.self, forKey: .hoverText)
        self.actionId = try container.decodeIfPresent(String.self, forKey: .actionId)
        self.downloads = try container.decodeIfPresent([DownloadProgressSnapshot].self, forKey: .downloads)
        self.segments = try container.decodeIfPresent([SurfaceTransferSegment].self, forKey: .segments)
    }
}

public struct NotchWingsContent: Codable, Equatable, Sendable {
    public var isVisible: Bool
    public var leadingText: String?
    public var leadingIcon: String?
    public var trailingText: String?
    public var trailingIcon: String?
    public var hoverAnimationEnabled: Bool
    /// Growth level on hover: `0.0` = haptic only (no growth), `1.0` = Default (current), up to `4.0` (`+3`).
    public var hoverGrowthLevel: Double
    /// Enables tactile trackpad haptic pulses on notch hover, shelf toggle, and wing toggle.
    public var hapticFeedbackEnabled: Bool

    public init(
        isVisible: Bool = true,
        leadingText: String? = nil,
        leadingIcon: String? = nil,
        trailingText: String? = nil,
        trailingIcon: String? = nil,
        hoverAnimationEnabled: Bool = true,
        hoverGrowthLevel: Double = 1.0,
        hapticFeedbackEnabled: Bool = true
    ) {
        self.isVisible = isVisible
        self.leadingText = leadingText
        self.leadingIcon = leadingIcon
        self.trailingText = trailingText
        self.trailingIcon = trailingIcon
        self.hoverAnimationEnabled = hoverAnimationEnabled
        self.hoverGrowthLevel = min(4.0, max(0.0, hoverGrowthLevel))
        self.hapticFeedbackEnabled = hapticFeedbackEnabled
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.isVisible = try container.decodeIfPresent(Bool.self, forKey: .isVisible) ?? true
        self.leadingText = try container.decodeIfPresent(String.self, forKey: .leadingText)
        self.leadingIcon = try container.decodeIfPresent(String.self, forKey: .leadingIcon)
        self.trailingText = try container.decodeIfPresent(String.self, forKey: .trailingText)
        self.trailingIcon = try container.decodeIfPresent(String.self, forKey: .trailingIcon)
        self.hoverAnimationEnabled = try container.decodeIfPresent(Bool.self, forKey: .hoverAnimationEnabled) ?? true
        self.hoverGrowthLevel = try container.decodeIfPresent(Double.self, forKey: .hoverGrowthLevel) ?? 1.0
        self.hapticFeedbackEnabled = try container.decodeIfPresent(Bool.self, forKey: .hapticFeedbackEnabled) ?? true
    }
}

public enum ShelfEdge: String, Codable, Sendable {
    case bottom
    case top
    case left
    case right
}

public struct ShelfItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var subtitle: String?
    public var icon: String?
    public var badge: String?
    public var actionId: String?

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        icon: String? = nil,
        badge: String? = nil,
        actionId: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.icon = icon
        self.badge = badge
        self.actionId = actionId
    }
}

public struct ShelfContent: Codable, Equatable, Sendable {
    public var isOpen: Bool
    public var edge: ShelfEdge
    public var items: [ShelfItem]

    public init(
        isOpen: Bool = false,
        edge: ShelfEdge = .bottom,
        items: [ShelfItem] = []
    ) {
        self.isOpen = isOpen
        self.edge = edge
        self.items = items
    }
}

public struct RingItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public var title: String
    public var icon: String?
    public var shortcut: String?
    public var actionId: String?

    public init(
        id: String,
        title: String,
        icon: String? = nil,
        shortcut: String? = nil,
        actionId: String? = nil
    ) {
        self.id = id
        self.title = title
        self.icon = icon
        self.shortcut = shortcut
        self.actionId = actionId
    }
}

public struct RingContent: Codable, Equatable, Sendable {
    public var isOpen: Bool
    public var center: SurfacePoint?
    public var ringCount: Int
    public var leafWidth: Double
    public var showsCenterSelectorValue: Bool
    public var items: [RingItem]
    public var middleItems: [RingItem]?
    public var innerItems: [RingItem]?

    public init(
        isOpen: Bool = false,
        center: SurfacePoint? = nil,
        ringCount: Int = 1,
        leafWidth: Double = 104.0,
        showsCenterSelectorValue: Bool = true,
        items: [RingItem] = [],
        middleItems: [RingItem]? = nil,
        innerItems: [RingItem]? = nil
    ) {
        self.isOpen = isOpen
        self.center = center
        self.ringCount = min(3, max(1, ringCount))
        self.leafWidth = min(140.0, max(68.0, leafWidth))
        self.showsCenterSelectorValue = showsCenterSelectorValue
        self.items = items
        self.middleItems = middleItems
        self.innerItems = innerItems
    }
}

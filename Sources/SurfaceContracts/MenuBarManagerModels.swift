import Foundation

public enum ProtectionOverrideIndicatorMode: String, Codable, CaseIterable, Sendable {
    case none
    case menuBarIcon
    case liveActivity

    public var title: String {
        switch self {
        case .none: return "None"
        case .menuBarIcon: return "Menu Bar Icon"
        case .liveActivity: return "Live Activity"
        }
    }

    public var subtitle: String {
        switch self {
        case .none: return "Hide both the Live Activity pill and fallback menu bar icon."
        case .menuBarIcon: return "Keep Live Activities hidden and show only the compact menu bar icon."
        case .liveActivity: return "Allow macOS to show its standard Protection Override Live Activity."
        }
    }
}

public enum ProtectionOverrideAudience: String, Codable, CaseIterable, Sendable {
    case allApps
    case untrustedApps

    public var title: String {
        switch self {
        case .allApps: return "All Apps"
        case .untrustedApps: return "Untrusted Apps"
        }
    }

    public var subtitle: String {
        switch self {
        case .allApps: return "Apply the selected indicator setting to every app."
        case .untrustedApps: return "Show the indicator only for apps not in your Trusted Apps list."
        }
    }
}

public enum MenuBarIconOnScreenState: String, Codable, Equatable, Sendable {
    case hidden
    case visible
    case unavailable
}

public struct ProtectionOverrideIndicatorConfig: Codable, Equatable, Sendable {
    public var hideLiveActivity: Bool
    public var hideFallbackMenuBarIcon: Bool
    public var audience: ProtectionOverrideAudience
    public var autoTrustNewApps: Bool
    public var trustedBundleIDs: [String]

    /// True whenever at least one Protection Override suppression toggle is enabled.
    public var isEnabled: Bool {
        get { hideLiveActivity || hideFallbackMenuBarIcon }
        set {
            hideLiveActivity = newValue
            hideFallbackMenuBarIcon = newValue
        }
    }

    /// Legacy derived mode preserved for backward-compatible CLI/UI callers.
    public var mode: ProtectionOverrideIndicatorMode {
        get {
            switch (hideLiveActivity, hideFallbackMenuBarIcon) {
            case (true, true): return .none
            case (true, false): return .menuBarIcon
            case (false, true): return .none
            case (false, false): return .liveActivity
            }
        }
        set {
            switch newValue {
            case .none:
                hideLiveActivity = true
                hideFallbackMenuBarIcon = true
            case .menuBarIcon:
                hideLiveActivity = true
                hideFallbackMenuBarIcon = false
            case .liveActivity:
                hideLiveActivity = false
                hideFallbackMenuBarIcon = false
            }
        }
    }

    public init(
        hideLiveActivity: Bool = false,
        hideFallbackMenuBarIcon: Bool = false,
        audience: ProtectionOverrideAudience = .allApps,
        autoTrustNewApps: Bool = false,
        trustedBundleIDs: [String] = []
    ) {
        self.hideLiveActivity = hideLiveActivity
        self.hideFallbackMenuBarIcon = hideFallbackMenuBarIcon
        self.audience = audience
        self.autoTrustNewApps = autoTrustNewApps
        var seen = Set<String>()
        self.trustedBundleIDs = trustedBundleIDs
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }

    /// Convenience initializer preserving compatibility with legacy `isEnabled` + `mode` call sites.
    public init(
        isEnabled: Bool,
        mode: ProtectionOverrideIndicatorMode = .none,
        audience: ProtectionOverrideAudience = .allApps,
        autoTrustNewApps: Bool = false,
        trustedBundleIDs: [String] = []
    ) {
        let hideLive: Bool
        let hideIcon: Bool
        if !isEnabled {
            hideLive = false
            hideIcon = false
        } else {
            switch mode {
            case .none:
                hideLive = true
                hideIcon = true
            case .menuBarIcon:
                hideLive = true
                hideIcon = false
            case .liveActivity:
                hideLive = false
                hideIcon = false
            }
        }
        self.init(
            hideLiveActivity: hideLive,
            hideFallbackMenuBarIcon: hideIcon,
            audience: audience,
            autoTrustNewApps: autoTrustNewApps,
            trustedBundleIDs: trustedBundleIDs
        )
    }

    private enum CodingKeys: String, CodingKey {
        case hideLiveActivity
        case hideFallbackMenuBarIcon
        case isEnabled
        case mode
        case audience
        case autoTrustNewApps
        case trustedBundleIDs
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(hideLiveActivity, forKey: .hideLiveActivity)
        try container.encode(hideFallbackMenuBarIcon, forKey: .hideFallbackMenuBarIcon)
        try container.encode(isEnabled, forKey: .isEnabled)
        try container.encode(mode, forKey: .mode)
        try container.encode(audience, forKey: .audience)
        try container.encode(autoTrustNewApps, forKey: .autoTrustNewApps)
        try container.encode(trustedBundleIDs, forKey: .trustedBundleIDs)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let audience = try container.decodeIfPresent(ProtectionOverrideAudience.self, forKey: .audience) ?? .allApps
        let autoTrust = try container.decodeIfPresent(Bool.self, forKey: .autoTrustNewApps) ?? false
        let trusted = try container.decodeIfPresent([String].self, forKey: .trustedBundleIDs) ?? []

        if container.contains(.hideLiveActivity) || container.contains(.hideFallbackMenuBarIcon) {
            self.init(
                hideLiveActivity: try container.decodeIfPresent(Bool.self, forKey: .hideLiveActivity) ?? false,
                hideFallbackMenuBarIcon: try container.decodeIfPresent(Bool.self, forKey: .hideFallbackMenuBarIcon) ?? false,
                audience: audience,
                autoTrustNewApps: autoTrust,
                trustedBundleIDs: trusted
            )
        } else {
            let legacyEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? false
            let legacyMode = try container.decodeIfPresent(ProtectionOverrideIndicatorMode.self, forKey: .mode) ?? .none
            self.init(
                isEnabled: legacyEnabled,
                mode: legacyMode,
                audience: audience,
                autoTrustNewApps: autoTrust,
                trustedBundleIDs: trusted
            )
        }
    }
}

public enum MenuBarItemSection: String, Codable, CaseIterable, Sendable {
    case visible
    case collapsible
    case floating
    case hidden

    public var title: String {
        switch self {
        case .visible: return "Visible"
        case .collapsible: return "Collapsible"
        case .floating: return "Floating Drawer"
        case .hidden: return "Always Hidden"
        }
    }
}

public enum MenuBarRevealTrigger: String, Codable, CaseIterable, Sendable {
    case click
    case hover
    case both

    public var title: String {
        switch self {
        case .click: return "Click"
        case .hover: return "Hover"
        case .both: return "Click or Hover"
        }
    }
}

/// Icon styles supported for the Menu Bar Icon Manager's floating drawer toggle button,
/// including direction-aware chevron default and all Glow-style glyphs.
public enum MenuBarDividerIconStyle: String, Codable, CaseIterable, Sendable {
    case chevron
    case chevronHorizontal
    case floatingBar
    case dots
    case arrow
    case circle
    case square
    case door
    case symbol
    case custom

    public var title: String {
        switch self {
        case .chevron: return "Chevron"
        case .chevronHorizontal: return "Side Chevron"
        case .floatingBar: return "Floating Bar"
        case .dots: return "Dots"
        case .arrow: return "Arrow"
        case .circle: return "Circle"
        case .square: return "Square"
        case .door: return "Door"
        case .symbol: return "Symbol"
        case .custom: return "Custom"
        }
    }

    public func symbolName(isOpen: Bool, customSymbol: String = "sparkles") -> String {
        switch self {
        case .chevron:
            return isOpen ? "chevron.up" : "chevron.down"
        case .chevronHorizontal:
            return isOpen ? "chevron.right" : "chevron.left"
        case .floatingBar:
            return isOpen ? "ellipsis.rectangle.fill" : "ellipsis.rectangle"
        case .dots:
            return "ellipsis"
        case .arrow:
            return isOpen ? "arrowshape.right.fill" : "arrowshape.left.fill"
        case .circle:
            return isOpen ? "circle.fill" : "circle"
        case .square:
            return isOpen ? "square.fill" : "square"
        case .door:
            return isOpen ? "door.left.hand.open" : "door.left.hand.closed"
        case .symbol:
            let trimmed = customSymbol.trimmingCharacters(in: .whitespacesAndNewlines)
            return trimmed.isEmpty ? "sparkles" : trimmed
        case .custom:
            return "photo"
        }
    }
}

public struct MenuBarIconManagerConfig: Codable, Equatable, Sendable {
    public static let hoverDelayRange = 0...1000
    public static let autoRehideDelayRange = 1.0...30.0

    public var isEnabled: Bool
    public var revealTrigger: MenuBarRevealTrigger
    public var hoverDelayMilliseconds: Int
    public var autoRehideEnabled: Bool
    public var autoRehideDelaySeconds: Double
    public var showHiddenItemCountBadge: Bool
    public var showFloatingPopoverItemCount: Bool
    public var dividerIconStyle: MenuBarDividerIconStyle
    public var dividerCustomSymbolName: String
    public var dividerCustomImagePath: String?
    public var itemSections: [String: MenuBarItemSection]
    public var sectionOrder: [String: [String]]
    public var customPopoverSections: [MenuBarPopoverCustomSection]

    public init(
        isEnabled: Bool = false,
        revealTrigger: MenuBarRevealTrigger = .click,
        hoverDelayMilliseconds: Int = 250,
        autoRehideEnabled: Bool = true,
        autoRehideDelaySeconds: Double = 5.0,
        showHiddenItemCountBadge: Bool = true,
        showFloatingPopoverItemCount: Bool = true,
        dividerIconStyle: MenuBarDividerIconStyle = .chevron,
        dividerCustomSymbolName: String = "sparkles",
        dividerCustomImagePath: String? = nil,
        itemSections: [String: MenuBarItemSection] = [:],
        sectionOrder: [String: [String]] = [:],
        customPopoverSections: [MenuBarPopoverCustomSection] = []
    ) {
        self.isEnabled = isEnabled
        self.revealTrigger = revealTrigger
        self.hoverDelayMilliseconds = min(Self.hoverDelayRange.upperBound, max(Self.hoverDelayRange.lowerBound, hoverDelayMilliseconds))
        self.autoRehideEnabled = autoRehideEnabled
        self.autoRehideDelaySeconds = min(Self.autoRehideDelayRange.upperBound, max(Self.autoRehideDelayRange.lowerBound, autoRehideDelaySeconds))
        self.showHiddenItemCountBadge = showHiddenItemCountBadge
        self.showFloatingPopoverItemCount = showFloatingPopoverItemCount
        self.dividerIconStyle = dividerIconStyle
        let trimmedSymbol = dividerCustomSymbolName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.dividerCustomSymbolName = trimmedSymbol.isEmpty ? "sparkles" : trimmedSymbol
        self.dividerCustomImagePath = dividerCustomImagePath
        self.itemSections = itemSections
        self.sectionOrder = sectionOrder
        self.customPopoverSections = customPopoverSections
    }

    private enum CodingKeys: String, CodingKey {
        case isEnabled, revealTrigger, hoverDelayMilliseconds, autoRehideEnabled, autoRehideDelaySeconds
        case showHiddenItemCountBadge, showFloatingPopoverItemCount
        case dividerIconStyle, dividerCustomSymbolName, dividerCustomImagePath
        case itemSections, sectionOrder, customPopoverSections
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            isEnabled: try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? false,
            revealTrigger: try container.decodeIfPresent(MenuBarRevealTrigger.self, forKey: .revealTrigger) ?? .click,
            hoverDelayMilliseconds: try container.decodeIfPresent(Int.self, forKey: .hoverDelayMilliseconds) ?? 250,
            autoRehideEnabled: try container.decodeIfPresent(Bool.self, forKey: .autoRehideEnabled) ?? true,
            autoRehideDelaySeconds: try container.decodeIfPresent(Double.self, forKey: .autoRehideDelaySeconds) ?? 5.0,
            showHiddenItemCountBadge: try container.decodeIfPresent(Bool.self, forKey: .showHiddenItemCountBadge) ?? true,
            showFloatingPopoverItemCount: try container.decodeIfPresent(Bool.self, forKey: .showFloatingPopoverItemCount) ?? true,
            dividerIconStyle: try container.decodeIfPresent(MenuBarDividerIconStyle.self, forKey: .dividerIconStyle) ?? .chevron,
            dividerCustomSymbolName: try container.decodeIfPresent(String.self, forKey: .dividerCustomSymbolName) ?? "sparkles",
            dividerCustomImagePath: try container.decodeIfPresent(String.self, forKey: .dividerCustomImagePath),
            itemSections: try container.decodeIfPresent([String: MenuBarItemSection].self, forKey: .itemSections) ?? [:],
            sectionOrder: try container.decodeIfPresent([String: [String]].self, forKey: .sectionOrder) ?? [:],
            customPopoverSections: try container.decodeIfPresent([MenuBarPopoverCustomSection].self, forKey: .customPopoverSections) ?? []
        )
    }
}

public struct MenuBarManagedItemSnapshot: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var displayName: String
    public var bundleID: String
    public var isSystemItem: Bool
    public var section: MenuBarItemSection
    public var isCurrentlyHidden: Bool
    public var frameX: Double
    public var frameWidth: Double

    public init(
        id: String,
        displayName: String,
        bundleID: String,
        isSystemItem: Bool = false,
        section: MenuBarItemSection = .visible,
        isCurrentlyHidden: Bool = false,
        frameX: Double = 0,
        frameWidth: Double = 0
    ) {
        self.id = id
        self.displayName = displayName
        self.bundleID = bundleID
        self.isSystemItem = isSystemItem
        self.section = section
        self.isCurrentlyHidden = isCurrentlyHidden
        self.frameX = frameX
        self.frameWidth = frameWidth
    }
}

public struct MenuBarScopedAccessState: Codable, Equatable, Sendable {
    public var universalAccessGranted: Bool
    public var controlCenterGranted: Bool
    public var menuBarLayoutGranted: Bool
    public var accessibilityGranted: Bool
    public var fullDiskAccessGranted: Bool
    public var isMacOS27Supported: Bool

    public init(
        universalAccessGranted: Bool = false,
        controlCenterGranted: Bool = false,
        menuBarLayoutGranted: Bool = false,
        accessibilityGranted: Bool = false,
        fullDiskAccessGranted: Bool = false,
        isMacOS27Supported: Bool = false
    ) {
        self.universalAccessGranted = universalAccessGranted
        self.controlCenterGranted = controlCenterGranted
        self.menuBarLayoutGranted = menuBarLayoutGranted
        self.accessibilityGranted = accessibilityGranted
        self.fullDiskAccessGranted = fullDiskAccessGranted
        self.isMacOS27Supported = isMacOS27Supported
    }

    public var hasProtectionIndicatorAccess: Bool {
        universalAccessGranted && (controlCenterGranted || fullDiskAccessGranted)
    }

    public var hasIconManagerAccess: Bool {
        controlCenterGranted || fullDiskAccessGranted
    }
}

public struct MenuBarRecoveryLedger: Codable, Equatable, Sendable {
    public var hiddenAppBundleIDs: [String]
    public var savedSystemItemValues: [String: Int]
    public var savedAXVisualSupportCurrentHost: Bool?
    public var savedAXVisualSupportAnyHost: Bool?
    public var savedAXVisualSupportCurrentHostWasMissing: Bool
    public var savedAXVisualSupportAnyHostWasMissing: Bool
    public var savedHiddenLiveActivityClients: [String]
    public var addedHiddenLiveActivityClients: [String]
    public var axVisualSupportInsertedByArchipelago: Bool
    public var insertedAppBundleIDs: [String]
    public var savedAppVisibleCCValues: [String: Int]

    public init(
        hiddenAppBundleIDs: [String] = [],
        savedSystemItemValues: [String: Int] = [:],
        savedAXVisualSupportCurrentHost: Bool? = nil,
        savedAXVisualSupportAnyHost: Bool? = nil,
        savedAXVisualSupportCurrentHostWasMissing: Bool = false,
        savedAXVisualSupportAnyHostWasMissing: Bool = false,
        savedHiddenLiveActivityClients: [String] = [],
        addedHiddenLiveActivityClients: [String] = [],
        axVisualSupportInsertedByArchipelago: Bool = false,
        insertedAppBundleIDs: [String] = [],
        savedAppVisibleCCValues: [String: Int] = [:]
    ) {
        self.hiddenAppBundleIDs = hiddenAppBundleIDs
        self.savedSystemItemValues = savedSystemItemValues
        self.savedAXVisualSupportCurrentHost = savedAXVisualSupportCurrentHost
        self.savedAXVisualSupportAnyHost = savedAXVisualSupportAnyHost
        self.savedAXVisualSupportCurrentHostWasMissing = savedAXVisualSupportCurrentHostWasMissing
        self.savedAXVisualSupportAnyHostWasMissing = savedAXVisualSupportAnyHostWasMissing
        self.savedHiddenLiveActivityClients = savedHiddenLiveActivityClients
        self.addedHiddenLiveActivityClients = addedHiddenLiveActivityClients
        self.axVisualSupportInsertedByArchipelago = axVisualSupportInsertedByArchipelago
        self.insertedAppBundleIDs = insertedAppBundleIDs
        self.savedAppVisibleCCValues = savedAppVisibleCCValues
    }

    private enum CodingKeys: String, CodingKey {
        case hiddenAppBundleIDs
        case savedSystemItemValues
        case savedAXVisualSupportCurrentHost
        case savedAXVisualSupportAnyHost
        case savedAXVisualSupportCurrentHostWasMissing
        case savedAXVisualSupportAnyHostWasMissing
        case savedHiddenLiveActivityClients
        case addedHiddenLiveActivityClients
        case axVisualSupportInsertedByArchipelago
        case insertedAppBundleIDs
        case savedAppVisibleCCValues
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            hiddenAppBundleIDs: try c.decodeIfPresent([String].self, forKey: .hiddenAppBundleIDs) ?? [],
            savedSystemItemValues: try c.decodeIfPresent([String: Int].self, forKey: .savedSystemItemValues) ?? [:],
            savedAXVisualSupportCurrentHost: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportCurrentHost),
            savedAXVisualSupportAnyHost: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportAnyHost),
            savedAXVisualSupportCurrentHostWasMissing: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportCurrentHostWasMissing) ?? false,
            savedAXVisualSupportAnyHostWasMissing: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportAnyHostWasMissing) ?? false,
            savedHiddenLiveActivityClients: try c.decodeIfPresent([String].self, forKey: .savedHiddenLiveActivityClients) ?? [],
            addedHiddenLiveActivityClients: try c.decodeIfPresent([String].self, forKey: .addedHiddenLiveActivityClients) ?? [],
            axVisualSupportInsertedByArchipelago: try c.decodeIfPresent(Bool.self, forKey: .axVisualSupportInsertedByArchipelago) ?? false,
            insertedAppBundleIDs: try c.decodeIfPresent([String].self, forKey: .insertedAppBundleIDs) ?? [],
            savedAppVisibleCCValues: try c.decodeIfPresent([String: Int].self, forKey: .savedAppVisibleCCValues) ?? [:]
        )
    }

    public var hasOrphanedIconManagerState: Bool {
        !hiddenAppBundleIDs.isEmpty || !savedSystemItemValues.isEmpty || !savedAppVisibleCCValues.isEmpty
    }
}

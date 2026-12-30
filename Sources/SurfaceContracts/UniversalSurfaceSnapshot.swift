import Foundation

public struct UniversalSurfaceSnapshot: Codable, Equatable, Sendable {
    public var theme: ArchipelagoTheme
    public var globalGlassProfile: SurfaceGlassProfile
    public var surfaceThemeOverrides: [String: ArchipelagoTheme]
    public var surfaceGlassProfiles: [String: SurfaceGlassProfile]
    public var dockWidgetGlassOverrides: [String: SurfaceGlassProfile]
    public var frostMode: ArchipelagoFrostMode
    public var frostLevel: Double
    public var dynamicGlassLevel: Double
    public var dynamicGlassTintDepth: Double
    public var glassColorTintPreset: ArchipelagoGlassColorTintPreset
    public var glassColorTintHex: String
    public var liquidGlassWallpaperBleed: Bool
    public var liquidGlassTintMode: ArchipelagoLiquidGlassTintMode
    public var liquidGlassCustomTintAmount: Double
    public var liquidGlassActiveTintEnabled: Bool
    public var liquidGlassAtRestTintAmount: Double
    public var hideWhenInactive: Bool
    public var inactiveHideMode: SurfaceInactiveHideMode
    public var inactiveDismissDelay: Double
    public var appIconLocation: ArchipelagoAppIconLocation
    public var surfaceStyle: ArchipelagoSurfaceStyle
    public var notchMultiNotificationStyle: NotchMultiNotificationStyle
    public var displayTargetMode: SurfaceDisplayTargetMode
    public var wingGlassFinish: WingGlassFinish
    public var notchWings: NotchWingsContent
    public var pillCutout: PillCutoutContent
    public var dockPreview: DockPreviewContent
    public var dockPreferences: DockPreferences
    public var menuBar: MenuBarContent
    public var shelf: ShelfContent
    public var ring: RingContent
    public var selectionHUD: SelectionHUDContent
    public var revision: UInt64

    public init(
        theme: ArchipelagoTheme = SurfaceGlassProfile.defaultTheme,
        globalGlassProfile: SurfaceGlassProfile? = nil,
        surfaceThemeOverrides: [String: ArchipelagoTheme] = [:],
        surfaceGlassProfiles: [String: SurfaceGlassProfile] = [:],
        dockWidgetGlassOverrides: [String: SurfaceGlassProfile] = [:],
        frostMode: ArchipelagoFrostMode = SurfaceGlassProfile.defaultFrostMode,
        frostLevel: Double = SurfaceGlassProfile.defaultFrostLevel,
        dynamicGlassLevel: Double = SurfaceGlassProfile.defaultDynamicGlassLevel,
        dynamicGlassTintDepth: Double = SurfaceGlassProfile.defaultDynamicGlassTintDepth,
        glassColorTintPreset: ArchipelagoGlassColorTintPreset = SurfaceGlassProfile.defaultGlassColorTintPreset,
        glassColorTintHex: String = SurfaceGlassProfile.defaultGlassColorTintHex,
        liquidGlassWallpaperBleed: Bool = SurfaceGlassProfile.defaultLiquidGlassWallpaperBleed,
        liquidGlassTintMode: ArchipelagoLiquidGlassTintMode = SurfaceGlassProfile.defaultLiquidGlassTintMode,
        liquidGlassCustomTintAmount: Double = SurfaceGlassProfile.defaultLiquidGlassCustomTintAmount,
        liquidGlassActiveTintEnabled: Bool = SurfaceGlassProfile.defaultLiquidGlassActiveTintEnabled,
        liquidGlassAtRestTintAmount: Double = SurfaceGlassProfile.defaultLiquidGlassAtRestTintAmount,
        hideWhenInactive: Bool = false,
        inactiveHideMode: SurfaceInactiveHideMode = .minimal,
        inactiveDismissDelay: Double = 1.0,
        appIconLocation: ArchipelagoAppIconLocation = .menuBar,
        surfaceStyle: ArchipelagoSurfaceStyle = .island,
        notchMultiNotificationStyle: NotchMultiNotificationStyle = .seamlessWingDock,
        displayTargetMode: SurfaceDisplayTargetMode = .followPointer,
        wingGlassFinish: WingGlassFinish = .horizontalGradient,
        notchWings: NotchWingsContent = NotchWingsContent(isVisible: false),
        pillCutout: PillCutoutContent = PillCutoutContent(),
        dockPreview: DockPreviewContent = DockPreviewContent(),
        dockPreferences: DockPreferences = DockPreferences(),
        menuBar: MenuBarContent = MenuBarContent(),
        shelf: ShelfContent = ShelfContent(),
        ring: RingContent = RingContent(),
        selectionHUD: SelectionHUDContent = SelectionHUDContent(),
        revision: UInt64 = 0
    ) {
        let clampedFrost = min(1.0, max(0.0, frostLevel))
        let clampedDynamicLevel = min(1.0, max(0.0, dynamicGlassLevel))
        let clampedDynamicTint = min(1.0, max(0.0, dynamicGlassTintDepth))
        let clampedCustomTint = min(1.0, max(0.0, liquidGlassCustomTintAmount))
        let clampedAtRestTint = min(1.0, max(0.0, liquidGlassAtRestTintAmount))

        self.theme = globalGlassProfile?.theme ?? theme
        self.globalGlassProfile = globalGlassProfile ?? SurfaceGlassProfile(
            theme: theme,
            frostMode: frostMode,
            frostLevel: clampedFrost,
            dynamicGlassLevel: clampedDynamicLevel,
            dynamicGlassTintDepth: clampedDynamicTint,
            glassColorTintPreset: glassColorTintPreset,
            glassColorTintHex: glassColorTintHex,
            liquidGlassWallpaperBleed: liquidGlassWallpaperBleed,
            liquidGlassTintMode: liquidGlassTintMode,
            liquidGlassCustomTintAmount: clampedCustomTint,
            liquidGlassActiveTintEnabled: liquidGlassActiveTintEnabled,
            liquidGlassAtRestTintAmount: clampedAtRestTint
        )
        self.surfaceThemeOverrides = surfaceThemeOverrides
        self.surfaceGlassProfiles = surfaceGlassProfiles
        self.dockWidgetGlassOverrides = dockWidgetGlassOverrides
        self.frostMode = self.globalGlassProfile.frostMode
        self.frostLevel = self.globalGlassProfile.frostLevel
        self.dynamicGlassLevel = self.globalGlassProfile.dynamicGlassLevel
        self.dynamicGlassTintDepth = self.globalGlassProfile.dynamicGlassTintDepth
        self.glassColorTintPreset = self.globalGlassProfile.glassColorTintPreset
        self.glassColorTintHex = self.globalGlassProfile.glassColorTintHex
        self.liquidGlassWallpaperBleed = self.globalGlassProfile.liquidGlassWallpaperBleed
        self.liquidGlassTintMode = self.globalGlassProfile.liquidGlassTintMode
        self.liquidGlassCustomTintAmount = self.globalGlassProfile.liquidGlassCustomTintAmount
        self.liquidGlassActiveTintEnabled = self.globalGlassProfile.liquidGlassActiveTintEnabled
        self.liquidGlassAtRestTintAmount = self.globalGlassProfile.liquidGlassAtRestTintAmount
        self.hideWhenInactive = hideWhenInactive
        self.inactiveHideMode = inactiveHideMode
        self.inactiveDismissDelay = min(5.0, max(0.1, inactiveDismissDelay))
        self.appIconLocation = appIconLocation
        self.surfaceStyle = surfaceStyle
        self.notchMultiNotificationStyle = notchMultiNotificationStyle
        self.displayTargetMode = displayTargetMode
        self.wingGlassFinish = wingGlassFinish
        self.notchWings = notchWings
        self.pillCutout = pillCutout
        self.dockPreview = dockPreview
        self.dockPreferences = dockPreferences
        self.menuBar = menuBar
        self.shelf = shelf
        self.ring = ring
        self.selectionHUD = selectionHUD
        self.revision = revision
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let decodedTheme = try container.decodeIfPresent(ArchipelagoTheme.self, forKey: .theme) ?? SurfaceGlassProfile.defaultTheme
        self.surfaceThemeOverrides = try container.decodeIfPresent([String: ArchipelagoTheme].self, forKey: .surfaceThemeOverrides) ?? [:]
        self.surfaceGlassProfiles = try container.decodeIfPresent([String: SurfaceGlassProfile].self, forKey: .surfaceGlassProfiles) ?? [:]
        self.dockWidgetGlassOverrides = try container.decodeIfPresent([String: SurfaceGlassProfile].self, forKey: .dockWidgetGlassOverrides) ?? [:]
        let decodedFrostMode = try container.decodeIfPresent(ArchipelagoFrostMode.self, forKey: .frostMode) ?? SurfaceGlassProfile.defaultFrostMode
        let decodedFrostLevel = try container.decodeIfPresent(Double.self, forKey: .frostLevel) ?? SurfaceGlassProfile.defaultFrostLevel
        let decodedDynamicGlassLevel = try container.decodeIfPresent(Double.self, forKey: .dynamicGlassLevel) ?? SurfaceGlassProfile.defaultDynamicGlassLevel
        let decodedDynamicGlassTintDepth = try container.decodeIfPresent(Double.self, forKey: .dynamicGlassTintDepth) ?? SurfaceGlassProfile.defaultDynamicGlassTintDepth
        let decodedGlassColorTintPreset = try container.decodeIfPresent(ArchipelagoGlassColorTintPreset.self, forKey: .glassColorTintPreset) ?? SurfaceGlassProfile.defaultGlassColorTintPreset
        let decodedGlassColorTintHex = try container.decodeIfPresent(String.self, forKey: .glassColorTintHex) ?? SurfaceGlassProfile.defaultGlassColorTintHex
        let decodedLiquidGlassWallpaperBleed = try container.decodeIfPresent(Bool.self, forKey: .liquidGlassWallpaperBleed) ?? SurfaceGlassProfile.defaultLiquidGlassWallpaperBleed
        let decodedLiquidGlassTintMode = try container.decodeIfPresent(ArchipelagoLiquidGlassTintMode.self, forKey: .liquidGlassTintMode) ?? SurfaceGlassProfile.defaultLiquidGlassTintMode
        let decodedLiquidGlassCustomTintAmount = try container.decodeIfPresent(Double.self, forKey: .liquidGlassCustomTintAmount) ?? SurfaceGlassProfile.defaultLiquidGlassCustomTintAmount
        let decodedLiquidGlassActiveTintEnabled = try container.decodeIfPresent(Bool.self, forKey: .liquidGlassActiveTintEnabled) ?? SurfaceGlassProfile.defaultLiquidGlassActiveTintEnabled
        let decodedLiquidGlassAtRestTintAmount = try container.decodeIfPresent(Double.self, forKey: .liquidGlassAtRestTintAmount) ?? SurfaceGlassProfile.defaultLiquidGlassAtRestTintAmount

        let resolvedGlobal = try container.decodeIfPresent(SurfaceGlassProfile.self, forKey: .globalGlassProfile) ?? SurfaceGlassProfile(
            theme: decodedTheme,
            frostMode: decodedFrostMode,
            frostLevel: decodedFrostLevel,
            dynamicGlassLevel: decodedDynamicGlassLevel,
            dynamicGlassTintDepth: decodedDynamicGlassTintDepth,
            glassColorTintPreset: decodedGlassColorTintPreset,
            glassColorTintHex: decodedGlassColorTintHex,
            liquidGlassWallpaperBleed: decodedLiquidGlassWallpaperBleed,
            liquidGlassTintMode: decodedLiquidGlassTintMode,
            liquidGlassCustomTintAmount: decodedLiquidGlassCustomTintAmount,
            liquidGlassActiveTintEnabled: decodedLiquidGlassActiveTintEnabled,
            liquidGlassAtRestTintAmount: decodedLiquidGlassAtRestTintAmount
        )
        self.globalGlassProfile = resolvedGlobal
        self.theme = decodedTheme
        self.frostMode = decodedFrostMode
        self.frostLevel = decodedFrostLevel
        self.dynamicGlassLevel = decodedDynamicGlassLevel
        self.dynamicGlassTintDepth = decodedDynamicGlassTintDepth
        self.glassColorTintPreset = decodedGlassColorTintPreset
        self.glassColorTintHex = decodedGlassColorTintHex
        self.liquidGlassWallpaperBleed = decodedLiquidGlassWallpaperBleed
        self.liquidGlassTintMode = decodedLiquidGlassTintMode
        self.liquidGlassCustomTintAmount = decodedLiquidGlassCustomTintAmount
        self.liquidGlassActiveTintEnabled = decodedLiquidGlassActiveTintEnabled
        self.liquidGlassAtRestTintAmount = decodedLiquidGlassAtRestTintAmount
        self.hideWhenInactive = try container.decodeIfPresent(Bool.self, forKey: .hideWhenInactive) ?? false
        self.inactiveHideMode = try container.decodeIfPresent(SurfaceInactiveHideMode.self, forKey: .inactiveHideMode) ?? .minimal
        self.inactiveDismissDelay = try container.decodeIfPresent(Double.self, forKey: .inactiveDismissDelay) ?? 1.0
        self.appIconLocation = try container.decodeIfPresent(ArchipelagoAppIconLocation.self, forKey: .appIconLocation) ?? .menuBar
        self.surfaceStyle = try container.decodeIfPresent(ArchipelagoSurfaceStyle.self, forKey: .surfaceStyle) ?? .island
        self.notchMultiNotificationStyle = try container.decodeIfPresent(NotchMultiNotificationStyle.self, forKey: .notchMultiNotificationStyle) ?? .seamlessWingDock
        self.displayTargetMode = try container.decodeIfPresent(SurfaceDisplayTargetMode.self, forKey: .displayTargetMode) ?? .followPointer
        self.wingGlassFinish = try container.decodeIfPresent(WingGlassFinish.self, forKey: .wingGlassFinish) ?? .horizontalGradient
        self.notchWings = try container.decodeIfPresent(NotchWingsContent.self, forKey: .notchWings) ?? NotchWingsContent(isVisible: false)
        self.pillCutout = try container.decodeIfPresent(PillCutoutContent.self, forKey: .pillCutout) ?? PillCutoutContent()
        self.dockPreview = try container.decodeIfPresent(DockPreviewContent.self, forKey: .dockPreview) ?? DockPreviewContent()
        self.dockPreferences = try container.decodeIfPresent(DockPreferences.self, forKey: .dockPreferences) ?? DockPreferences()
        self.menuBar = try container.decodeIfPresent(MenuBarContent.self, forKey: .menuBar) ?? MenuBarContent()
        self.shelf = try container.decodeIfPresent(ShelfContent.self, forKey: .shelf) ?? ShelfContent()
        self.ring = try container.decodeIfPresent(RingContent.self, forKey: .ring) ?? RingContent()
        self.selectionHUD = try container.decodeIfPresent(SelectionHUDContent.self, forKey: .selectionHUD) ?? SelectionHUDContent()
        self.revision = try container.decodeIfPresent(UInt64.self, forKey: .revision) ?? 0
    }

    /// Returns the explicit override for `target`, or `nil` when following the baseline theme.
    public func themeOverride(for target: ArchipelagoSurfaceThemeTarget) -> ArchipelagoTheme? {
        surfaceGlassProfiles[target.rawValue]?.theme ?? surfaceThemeOverrides[target.rawValue]
    }

    /// Resolves the effective Theme + Dynamic & Liquid Glass profile for `target` (or a specific
    /// Dock Widget when `widgetId` is provided, inheriting the global `.dockWidget` profile when unset).
    public func effectiveGlassProfile(
        for target: ArchipelagoSurfaceThemeTarget,
        widgetId: String? = nil,
        surfaceStyle: ArchipelagoSurfaceStyle? = nil,
        hasPhysicalNotch: Bool = false
    ) -> SurfaceGlassProfile {
        let resolvedStyle = surfaceStyle ?? self.surfaceStyle
        if (target == .dockWidget || target == .extensionSurface),
           let widgetId, !widgetId.isEmpty,
           let widgetProfile = dockWidgetGlassOverrides[widgetId] {
            return widgetProfile
        }
        if let profile = surfaceGlassProfiles[target.rawValue] {
            return profile.enforcingNotchRestriction(
                target: target,
                surfaceStyle: resolvedStyle,
                hasPhysicalNotch: hasPhysicalNotch
            )
        }
        var baseline = globalGlassProfile
        if let legacyThemeOverride = surfaceThemeOverrides[target.rawValue] {
            baseline.theme = legacyThemeOverride
        }
        return baseline.enforcingNotchRestriction(
            target: target,
            surfaceStyle: resolvedStyle,
            hasPhysicalNotch: hasPhysicalNotch
        )
    }

    /// Resolves the effective theme for `target`, checking per-surface / per-widget glass profiles first
    /// and enforcing the physical-notch restriction on `.primary`.
    public func effectiveTheme(
        for target: ArchipelagoSurfaceThemeTarget,
        widgetId: String? = nil,
        surfaceStyle: ArchipelagoSurfaceStyle? = nil,
        hasPhysicalNotch: Bool = false
    ) -> ArchipelagoTheme {
        effectiveGlassProfile(
            for: target,
            widgetId: widgetId,
            surfaceStyle: surfaceStyle,
            hasPhysicalNotch: hasPhysicalNotch
        ).theme
    }
}

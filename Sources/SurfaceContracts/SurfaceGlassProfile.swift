import Foundation

/// Self-contained Theme + Dynamic & Liquid Glass appearance profile that can be owned
/// independently by each surface (`primary`, `radialRing`, `selectionHUD`, `dockWidget`, `dockPreview`)
/// or inherited and overridden on a per-Dock-Widget basis by built-in and third-party extensions.
public struct SurfaceGlassProfile: Codable, Equatable, Sendable {
    public static let defaultTheme: ArchipelagoTheme = .dynamicGlass
    public static let defaultFrostMode: ArchipelagoFrostMode = .systemDefault
    public static let defaultFrostLevel: Double = 0.0
    public static let defaultDynamicGlassLevel: Double = 0.53
    public static let defaultDynamicGlassTintDepth: Double = 0.11
    public static let defaultGlassBlackTintAmount: Double = 0.27
    public static let defaultGlassColorTintPreset: ArchipelagoGlassColorTintPreset = .none
    public static let defaultGlassColorTintHex: String = ""
    public static let defaultLiquidGlassWallpaperBleed: Bool = true
    public static let defaultLiquidGlassTintMode: ArchipelagoLiquidGlassTintMode = .custom
    public static let defaultLiquidGlassCustomTintAmount: Double = 0.65
    public static let defaultLiquidGlassActiveTintEnabled: Bool = true
    public static let defaultLiquidGlassAtRestTintAmount: Double = 0.22
    public static let defaultIslandDisableBlackMelt: Bool = false
    public static let defaultGlassStyle: ArchipelagoGlassStyle = .clear

    public var theme: ArchipelagoTheme
    public var frostMode: ArchipelagoFrostMode
    public var frostLevel: Double
    public var dynamicGlassLevel: Double
    public var dynamicGlassTintDepth: Double
    /// Optical black tint applied directly to native `NSGlassEffectView.tintColor` (0 = Clear, 1 = Obsidian Tinted Glass)
    /// without adding surface smoke or dulling glass refraction.
    public var glassBlackTintAmount: Double
    public var glassColorTintPreset: ArchipelagoGlassColorTintPreset
    public var glassColorTintHex: String
    public var liquidGlassWallpaperBleed: Bool
    public var liquidGlassTintMode: ArchipelagoLiquidGlassTintMode
    public var liquidGlassCustomTintAmount: Double
    public var liquidGlassActiveTintEnabled: Bool
    public var liquidGlassAtRestTintAmount: Double
    /// When true on Island (notchless primary surface), bypasses the top black melt overlay
    /// so Liquid Glass renders across the entire surface in every state.
    public var islandDisableBlackMelt: Bool
    /// Native macOS 26 Liquid Glass material style (`clear` matches macOS Dock optical clarity; `regular` adds adaptive legibility darkening).
    public var glassStyle: ArchipelagoGlassStyle

    public init(
        theme: ArchipelagoTheme = Self.defaultTheme,
        frostMode: ArchipelagoFrostMode = Self.defaultFrostMode,
        frostLevel: Double = Self.defaultFrostLevel,
        dynamicGlassLevel: Double = Self.defaultDynamicGlassLevel,
        dynamicGlassTintDepth: Double = Self.defaultDynamicGlassTintDepth,
        glassBlackTintAmount: Double = Self.defaultGlassBlackTintAmount,
        glassColorTintPreset: ArchipelagoGlassColorTintPreset = Self.defaultGlassColorTintPreset,
        glassColorTintHex: String = Self.defaultGlassColorTintHex,
        liquidGlassWallpaperBleed: Bool = Self.defaultLiquidGlassWallpaperBleed,
        liquidGlassTintMode: ArchipelagoLiquidGlassTintMode = Self.defaultLiquidGlassTintMode,
        liquidGlassCustomTintAmount: Double = Self.defaultLiquidGlassCustomTintAmount,
        liquidGlassActiveTintEnabled: Bool = Self.defaultLiquidGlassActiveTintEnabled,
        liquidGlassAtRestTintAmount: Double = Self.defaultLiquidGlassAtRestTintAmount,
        islandDisableBlackMelt: Bool = Self.defaultIslandDisableBlackMelt,
        glassStyle: ArchipelagoGlassStyle = Self.defaultGlassStyle
    ) {
        self.theme = theme
        self.frostMode = frostMode
        self.frostLevel = min(1.0, max(0.0, frostLevel))
        self.dynamicGlassLevel = min(1.0, max(0.0, dynamicGlassLevel))
        self.dynamicGlassTintDepth = min(1.0, max(0.0, dynamicGlassTintDepth))
        self.glassBlackTintAmount = min(1.0, max(0.0, glassBlackTintAmount))
        self.glassColorTintPreset = glassColorTintPreset
        self.glassColorTintHex = glassColorTintHex
        self.liquidGlassWallpaperBleed = liquidGlassWallpaperBleed
        self.liquidGlassTintMode = liquidGlassTintMode
        self.liquidGlassCustomTintAmount = min(1.0, max(0.0, liquidGlassCustomTintAmount))
        self.liquidGlassActiveTintEnabled = liquidGlassActiveTintEnabled
        self.liquidGlassAtRestTintAmount = min(1.0, max(0.0, liquidGlassAtRestTintAmount))
        self.islandDisableBlackMelt = islandDisableBlackMelt
        self.glassStyle = glassStyle
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.theme = try c.decodeIfPresent(ArchipelagoTheme.self, forKey: .theme) ?? Self.defaultTheme
        self.frostMode = try c.decodeIfPresent(ArchipelagoFrostMode.self, forKey: .frostMode) ?? Self.defaultFrostMode
        self.frostLevel = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .frostLevel) ?? Self.defaultFrostLevel))
        self.dynamicGlassLevel = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .dynamicGlassLevel) ?? Self.defaultDynamicGlassLevel))
        self.dynamicGlassTintDepth = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .dynamicGlassTintDepth) ?? Self.defaultDynamicGlassTintDepth))
        self.glassBlackTintAmount = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .glassBlackTintAmount) ?? Self.defaultGlassBlackTintAmount))
        self.glassColorTintPreset = try c.decodeIfPresent(ArchipelagoGlassColorTintPreset.self, forKey: .glassColorTintPreset) ?? Self.defaultGlassColorTintPreset
        self.glassColorTintHex = try c.decodeIfPresent(String.self, forKey: .glassColorTintHex) ?? Self.defaultGlassColorTintHex
        self.liquidGlassWallpaperBleed = try c.decodeIfPresent(Bool.self, forKey: .liquidGlassWallpaperBleed) ?? Self.defaultLiquidGlassWallpaperBleed
        self.liquidGlassTintMode = try c.decodeIfPresent(ArchipelagoLiquidGlassTintMode.self, forKey: .liquidGlassTintMode) ?? Self.defaultLiquidGlassTintMode
        self.liquidGlassCustomTintAmount = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .liquidGlassCustomTintAmount) ?? Self.defaultLiquidGlassCustomTintAmount))
        self.liquidGlassActiveTintEnabled = try c.decodeIfPresent(Bool.self, forKey: .liquidGlassActiveTintEnabled) ?? Self.defaultLiquidGlassActiveTintEnabled
        self.liquidGlassAtRestTintAmount = min(1.0, max(0.0, try c.decodeIfPresent(Double.self, forKey: .liquidGlassAtRestTintAmount) ?? Self.defaultLiquidGlassAtRestTintAmount))
        self.islandDisableBlackMelt = try c.decodeIfPresent(Bool.self, forKey: .islandDisableBlackMelt) ?? Self.defaultIslandDisableBlackMelt
        self.glassStyle = try c.decodeIfPresent(ArchipelagoGlassStyle.self, forKey: .glassStyle) ?? Self.defaultGlassStyle
    }

    public func enforcingNotchRestriction(
        target: ArchipelagoSurfaceThemeTarget,
        surfaceStyle: ArchipelagoSurfaceStyle,
        hasPhysicalNotch: Bool
    ) -> SurfaceGlassProfile {
        guard target == .primary,
              surfaceStyle == .notch,
              hasPhysicalNotch,
              theme == .liquidGlass else {
            return self
        }
        var copy = self
        copy.theme = .dynamicGlass
        return copy
    }
}

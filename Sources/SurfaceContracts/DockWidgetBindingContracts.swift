import Foundation

/// Declares where a Dock Widget is allowed to render.
public enum DockWidgetPlacementCapability: String, Codable, Equatable, Hashable, Sendable {
    /// Renders only as a standalone Dock Widget.
    case standaloneOnly = "standalone_only"
    /// Renders only inside a bound Dock application icon's Dock Preview popover.
    case appBoundOnly = "app_bound_only"
    /// Can render as a standalone Dock Widget, bound to a Dock app icon, or both.
    case both = "both"

    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(String.self)
        switch raw {
        case "standalone_only", "standaloneOnly":
            self = .standaloneOnly
        case "app_bound_only", "appBoundOnly":
            self = .appBoundOnly
        case "both":
            self = .both
        default:
            self = .both
        }
    }
}

/// User-selected placement mode for widgets supporting both standalone and app-bound rendering.
public enum DockWidgetPlacementMode: String, Codable, Equatable, Hashable, CaseIterable, Sendable {
    case standalone = "standalone"
    case appBound = "app_bound"
    case both = "both"

    public var displayTitle: String {
        switch self {
        case .standalone: return "Standalone"
        case .appBound: return "App Icon"
        case .both: return "Both"
        }
    }

    public var includesStandalone: Bool {
        self == .standalone || self == .both
    }

    public var includesAppBound: Bool {
        self == .appBound || self == .both
    }

    public init?(flexibleRawValue raw: String) {
        switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "standalone", "dock":
            self = .standalone
        case "app_bound", "appbound", "app", "appicon", "app_icon":
            self = .appBound
        case "both":
            self = .both
        default:
            return nil
        }
    }
}

/// Identifies a single macOS application target for Dock Widget app binding.
public struct DockIconAppTarget: Codable, Equatable, Hashable, Sendable {
    public let appName: String
    public let bundleIdentifier: String?

    enum CodingKeys: String, CodingKey {
        case appName = "app_name"
        case camelAppName = "appName"
        case bundleId = "bundle_id"
        case camelBundleId = "bundleIdentifier"
    }

    public init(appName: String, bundleIdentifier: String? = nil) {
        self.appName = appName
        self.bundleIdentifier = bundleIdentifier
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.appName = try c.decodeIfPresent(String.self, forKey: .appName)
            ?? c.decode(String.self, forKey: .camelAppName)
        self.bundleIdentifier = try c.decodeIfPresent(String.self, forKey: .bundleId)
            ?? c.decodeIfPresent(String.self, forKey: .camelBundleId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(appName, forKey: .appName)
        try c.encodeIfPresent(bundleIdentifier, forKey: .bundleId)
    }
}

/// Declares whether a Dock Widget binds to a fixed app, multiple apps (opt-in via `AllowMultipleAppBindings`),
/// or lets the user pick any app in Settings.
public enum DockIconBindingTarget: Codable, Equatable, Hashable, Sendable {
    case fixedApp(appName: String, bundleIdentifier: String?)
    case multipleApps(apps: [DockIconAppTarget])
    case anyUserSelectedApp(suggestedAppName: String?, suggestedBundleIdentifier: String?)

    enum CodingKeys: String, CodingKey {
        case kind
        case appName = "app_name"
        case camelAppName = "appName"
        case bundleId = "bundle_id"
        case camelBundleId = "bundleIdentifier"
        case apps
        case bundleIds = "bundle_ids"
        case camelBundleIds = "bundleIds"
        case suggestedAppName = "suggested_app_name"
        case camelSuggestedAppName = "suggestedAppName"
        case suggestedBundleId = "suggested_bundle_id"
        case camelSuggestedBundleId = "suggestedBundleIdentifier"
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let kind = try c.decode(String.self, forKey: .kind)
        switch kind {
        case "fixed_app", "fixedApp":
            let name = try c.decodeIfPresent(String.self, forKey: .appName)
                ?? c.decode(String.self, forKey: .camelAppName)
            let bundle = try c.decodeIfPresent(String.self, forKey: .bundleId)
                ?? c.decodeIfPresent(String.self, forKey: .camelBundleId)
            self = .fixedApp(appName: name, bundleIdentifier: bundle)
        case "multiple_apps", "multipleApps":
            var apps = try c.decodeIfPresent([DockIconAppTarget].self, forKey: .apps) ?? []
            if apps.isEmpty {
                let rawBundleIds = try c.decodeIfPresent([String].self, forKey: .bundleIds)
                    ?? c.decodeIfPresent([String].self, forKey: .camelBundleIds)
                    ?? []
                apps = rawBundleIds
                    .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                    .filter { !$0.isEmpty }
                    .map { DockIconAppTarget(appName: Self.inferredAppName(fromBundleIdentifier: $0), bundleIdentifier: $0) }
            }
            self = .multipleApps(apps: apps)
        default:
            let suggestedName = try c.decodeIfPresent(String.self, forKey: .suggestedAppName)
                ?? c.decodeIfPresent(String.self, forKey: .camelSuggestedAppName)
            let suggestedBundle = try c.decodeIfPresent(String.self, forKey: .suggestedBundleId)
                ?? c.decodeIfPresent(String.self, forKey: .camelSuggestedBundleId)
            self = .anyUserSelectedApp(
                suggestedAppName: suggestedName,
                suggestedBundleIdentifier: suggestedBundle
            )
        }
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        switch self {
        case .fixedApp(let appName, let bundleIdentifier):
            try c.encode("fixed_app", forKey: .kind)
            try c.encode(appName, forKey: .appName)
            try c.encodeIfPresent(bundleIdentifier, forKey: .bundleId)
        case .multipleApps(let apps):
            try c.encode("multiple_apps", forKey: .kind)
            try c.encode(apps, forKey: .apps)
        case .anyUserSelectedApp(let suggestedAppName, let suggestedBundleIdentifier):
            try c.encode("any_user_selected_app", forKey: .kind)
            try c.encodeIfPresent(suggestedAppName, forKey: .suggestedAppName)
            try c.encodeIfPresent(suggestedBundleIdentifier, forKey: .suggestedBundleId)
        }
    }

    private static func inferredAppName(fromBundleIdentifier bundleId: String) -> String {
        let genericSegments: Set<String> = ["client", "app", "desktop", "nightly", "mac", "macos", "electron"]
        let segments = bundleId
            .split(separator: ".")
            .map(String.init)
            .filter { !$0.isEmpty }
        guard let fallback = segments.last else { return bundleId }
        let candidate = segments.reversed().first { !genericSegments.contains($0.lowercased()) } ?? fallback
        if candidate == candidate.lowercased() {
            return candidate.prefix(1).uppercased() + candidate.dropFirst()
        }
        return candidate
    }
}

/// Wire & native specification for associating a Dock Widget with a Dock app icon (`IBindToDockIcon`).
/// Widgets that explicitly declare `allowsMultipleAppBindings = true` (via `AllowMultipleAppBindings`)
/// may bind to multiple applications simultaneously and coexist with other widgets on shared Dock apps.
public struct DockIconBindingSpec: Codable, Equatable, Hashable, Sendable {
    public let target: DockIconBindingTarget
    public let placementCapability: DockWidgetPlacementCapability
    public let supportsDynamicTint: Bool
    public let allowsMultipleAppBindings: Bool

    enum CodingKeys: String, CodingKey {
        case target
        case placementCapability = "placement_capability"
        case camelPlacementCapability = "placementCapability"
        case legacyPlacement = "placement"
        case supportsDynamicTint = "supports_dynamic_tint"
        case camelSupportsDynamicTint = "supportsDynamicTint"
        case legacyDynamicTint = "dynamic_tint"
        case allowsMultipleAppBindings = "allows_multiple_app_bindings"
        case camelAllowsMultipleAppBindings = "allowsMultipleAppBindings"
    }

    public init(
        target: DockIconBindingTarget,
        placementCapability: DockWidgetPlacementCapability = .both,
        supportsDynamicTint: Bool = true,
        allowsMultipleAppBindings: Bool = false
    ) {
        self.target = target
        self.placementCapability = placementCapability
        self.supportsDynamicTint = supportsDynamicTint
        self.allowsMultipleAppBindings = allowsMultipleAppBindings
    }

    public static func fixedApp(
        _ appName: String,
        bundleIdentifier: String? = nil,
        placementCapability: DockWidgetPlacementCapability = .both,
        supportsDynamicTint: Bool = true
    ) -> DockIconBindingSpec {
        DockIconBindingSpec(
            target: .fixedApp(appName: appName, bundleIdentifier: bundleIdentifier),
            placementCapability: placementCapability,
            supportsDynamicTint: supportsDynamicTint,
            allowsMultipleAppBindings: false
        )
    }

    /// Declares a multi-app binding spec (`AllowMultipleAppBindings` / `IAllowMultipleAppBindings`).
    public static func multipleApps(
        _ apps: [DockIconAppTarget],
        placementCapability: DockWidgetPlacementCapability = .both,
        supportsDynamicTint: Bool = true
    ) -> DockIconBindingSpec {
        DockIconBindingSpec(
            target: .multipleApps(apps: apps),
            placementCapability: placementCapability,
            supportsDynamicTint: supportsDynamicTint,
            allowsMultipleAppBindings: true
        )
    }

    public static func anyUserSelectedApp(
        suggestedAppName: String? = nil,
        suggestedBundleIdentifier: String? = nil,
        placementCapability: DockWidgetPlacementCapability = .both,
        supportsDynamicTint: Bool = true
    ) -> DockIconBindingSpec {
        DockIconBindingSpec(
            target: .anyUserSelectedApp(
                suggestedAppName: suggestedAppName,
                suggestedBundleIdentifier: suggestedBundleIdentifier
            ),
            placementCapability: placementCapability,
            supportsDynamicTint: supportsDynamicTint,
            allowsMultipleAppBindings: false
        )
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.target = try c.decode(DockIconBindingTarget.self, forKey: .target)
        self.placementCapability = try c.decodeIfPresent(DockWidgetPlacementCapability.self, forKey: .placementCapability)
            ?? c.decodeIfPresent(DockWidgetPlacementCapability.self, forKey: .camelPlacementCapability)
            ?? c.decodeIfPresent(DockWidgetPlacementCapability.self, forKey: .legacyPlacement)
            ?? .both
        self.supportsDynamicTint = try c.decodeIfPresent(Bool.self, forKey: .supportsDynamicTint)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelSupportsDynamicTint)
            ?? c.decodeIfPresent(Bool.self, forKey: .legacyDynamicTint)
            ?? true
        self.allowsMultipleAppBindings = try c.decodeIfPresent(Bool.self, forKey: .allowsMultipleAppBindings)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelAllowsMultipleAppBindings)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(target, forKey: .target)
        try c.encode(placementCapability, forKey: .placementCapability)
        try c.encode(supportsDynamicTint, forKey: .supportsDynamicTint)
        if allowsMultipleAppBindings {
            try c.encode(allowsMultipleAppBindings, forKey: .allowsMultipleAppBindings)
        }
    }

    /// Returns the effective statically/dynamically declared app targets, strictly enforcing
    /// single-app restriction unless `allowsMultipleAppBindings` is explicitly declared.
    public var effectiveDeclaredTargets: [DockIconAppTarget] {
        switch target {
        case .fixedApp(let appName, let bundleIdentifier):
            return [DockIconAppTarget(appName: appName, bundleIdentifier: bundleIdentifier)]
        case .multipleApps(let apps):
            if allowsMultipleAppBindings {
                return apps
            }
            return Array(apps.prefix(1))
        case .anyUserSelectedApp:
            return []
        }
    }

    /// Resolves the effective placement mode given an optional user-selected preference.
    /// Fixed-app and multi-app specs default to `.both` (when capability is `.both`) so the widget attaches
    /// automatically when matching app icons are present in the Dock without extra configuration.
    public func effectivePlacementMode(userPreference: DockWidgetPlacementMode?) -> DockWidgetPlacementMode {
        switch placementCapability {
        case .standaloneOnly:
            return .standalone
        case .appBoundOnly:
            return .appBound
        case .both:
            if let userPreference {
                return userPreference
            }
            switch target {
            case .fixedApp, .multipleApps:
                return .both
            case .anyUserSelectedApp:
                return .standalone
            }
        }
    }

    public var allowsUserAppSelection: Bool {
        if case .anyUserSelectedApp = target {
            return true
        }
        return false
    }
}

/// Idiomatic Swift protocol equivalent of `IBindToDockIcon`.
public protocol DockIconBindableWidget {
    var dockIconBindingSpec: DockIconBindingSpec { get }
}

/// Explicit opt-in protocol (`IAllowMultipleAppBindings`) declaring that a Dock Widget class
/// is authorized to bind to more than one application simultaneously and coexist with other
/// widgets on shared Dock application icons.
///
/// Widgets that do NOT conform to `AllowMultipleAppBindings` remain strictly restricted to
/// single-app binding by the core binding store.
public protocol AllowMultipleAppBindings: DockIconBindableWidget {
    var multipleAppBindingTargets: [DockIconAppTarget] { get }
    var multipleAppPlacementCapability: DockWidgetPlacementCapability { get }
    var multipleAppSupportsDynamicTint: Bool { get }
}

public extension AllowMultipleAppBindings {
    var multipleAppPlacementCapability: DockWidgetPlacementCapability { .both }
    var multipleAppSupportsDynamicTint: Bool { true }

    var dockIconBindingSpec: DockIconBindingSpec {
        DockIconBindingSpec.multipleApps(
            multipleAppBindingTargets,
            placementCapability: multipleAppPlacementCapability,
            supportsDynamicTint: multipleAppSupportsDynamicTint
        )
    }
}

/// Persisted per-widget app binding and Dynamic Tint configuration.
public struct DockWidgetAppBindingRecord: Codable, Equatable, Hashable, Sendable {
    public var widgetId: String
    public var placementMode: DockWidgetPlacementMode
    public var boundAppName: String?
    public var boundAppBundleIdentifier: String?
    public var boundAppPath: String?
    public var dynamicTintEnabled: Bool
    public var extractedTintHex: String?

    public init(
        widgetId: String,
        placementMode: DockWidgetPlacementMode = .standalone,
        boundAppName: String? = nil,
        boundAppBundleIdentifier: String? = nil,
        boundAppPath: String? = nil,
        dynamicTintEnabled: Bool = false,
        extractedTintHex: String? = nil
    ) {
        self.widgetId = widgetId
        self.placementMode = placementMode
        self.boundAppName = boundAppName
        self.boundAppBundleIdentifier = boundAppBundleIdentifier
        self.boundAppPath = boundAppPath
        self.dynamicTintEnabled = dynamicTintEnabled
        self.extractedTintHex = extractedTintHex
    }

    public var hasBoundApp: Bool {
        let hasBundle = boundAppBundleIdentifier?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        let hasName = boundAppName?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        return hasBundle || hasName
    }
}

/// Active content view mode inside a Dock Preview popover when a widget is bound to the hovered app.
public enum DockPreviewContentMode: String, Codable, Equatable, Hashable, Sendable {
    case windows
    case widget
}

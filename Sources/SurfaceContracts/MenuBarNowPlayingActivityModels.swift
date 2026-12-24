import Foundation

/// Live observed state of Apple's built-in macOS 27 **Now Playing** menu bar Live Activity
/// (`com.apple.MediaRemoteUIService`).
///
/// macOS protects Apple's Live Activity authorization switch behind the private
/// `com.apple.private.activitykit.activityAuthorizer` entitlement, so third-party apps
/// cannot read or flip the toggle directly; instead, Archipelago inspects whether the
/// pill appears on screen during active playback and guides the user to System Settings.
public enum MacOSNowPlayingLiveActivityStatus: String, Codable, Equatable, Sendable, CaseIterable {
    case detectedActiveWhilePlaying
    case notDetectedWhilePlaying
    case idleNoMediaPlaying
    case accessibilityRequired
    case unsupportedOS

    public var badgeTitle: String {
        switch self {
        case .detectedActiveWhilePlaying: return "Active in Menu Bar"
        case .notDetectedWhilePlaying: return "Not Detected"
        case .idleNoMediaPlaying: return "Play Media to Check"
        case .accessibilityRequired: return "Needs Accessibility"
        case .unsupportedOS: return "macOS 27.3+ Only"
        }
    }

    public var rowSubtitle: String {
        switch self {
        case .detectedActiveWhilePlaying:
            return "Apple-provided pill detected · Open System Settings to disable"
        case .notDetectedWhilePlaying:
            return "Apple-provided feature · Not detected during current playback"
        case .idleNoMediaPlaying:
            return "Apple-provided feature · Play media to check or disable in System Settings"
        case .accessibilityRequired:
            return "Grant Accessibility to check whether Apple's pill is active"
        case .unsupportedOS:
            return "Requires macOS 27.3 or later."
        }
    }

    public var statusDetail: String {
        switch self {
        case .detectedActiveWhilePlaying:
            return "Detected on screen in the menu bar while media is playing. Disable it in System Settings to rely on Archipelago's built-in media player."
        case .notDetectedWhilePlaying:
            return "No Apple Now Playing Live Activity pill was detected while media is playing."
        case .idleNoMediaPlaying:
            return "No media is currently playing. macOS does not let third-party apps read this toggle while idle."
        case .accessibilityRequired:
            return "Accessibility permission is required to inspect Menu Bar Agent Live Activity slots."
        case .unsupportedOS:
            return "macOS Live Activity guidance is only available on macOS 27.3 or later."
        }
    }
}

/// Platform-agnostic snapshot describing the guided state of Apple's **Now Playing**
/// menu bar Live Activity.
public struct MacOSNowPlayingLiveActivitySnapshot: Codable, Equatable, Sendable {
    public static let mediaRemoteBundleIdentifier = "com.apple.MediaRemoteUIService"
    public static let appleSettingsPath = "System Settings → Menu Bar → Live Activities → Now Playing"
    public static let appleSettingsURL = "x-apple.systempreferences:com.apple.ControlCenter-Settings.extension"

    public let status: MacOSNowPlayingLiveActivityStatus
    public let isMediaPlaying: Bool
    public let mediaTitle: String?
    public let pillDetectedOnScreen: Bool
    public let isMacOS27Supported: Bool
    public let isAccessibilityGranted: Bool
    public let canProgrammaticallyToggle: Bool
    public let bundleIdentifier: String
    public let appleSettingsPath: String
    public let appleSettingsURL: String

    public init(
        status: MacOSNowPlayingLiveActivityStatus,
        isMediaPlaying: Bool,
        mediaTitle: String?,
        pillDetectedOnScreen: Bool,
        isMacOS27Supported: Bool,
        isAccessibilityGranted: Bool,
        canProgrammaticallyToggle: Bool = false,
        bundleIdentifier: String = Self.mediaRemoteBundleIdentifier,
        appleSettingsPath: String = Self.appleSettingsPath,
        appleSettingsURL: String = Self.appleSettingsURL
    ) {
        self.status = status
        self.isMediaPlaying = isMediaPlaying
        self.mediaTitle = mediaTitle
        self.pillDetectedOnScreen = pillDetectedOnScreen
        self.isMacOS27Supported = isMacOS27Supported
        self.isAccessibilityGranted = isAccessibilityGranted
        self.canProgrammaticallyToggle = false
        self.bundleIdentifier = bundleIdentifier
        self.appleSettingsPath = appleSettingsPath
        self.appleSettingsURL = appleSettingsURL
    }

    public static func classify(
        isMacOS27Supported: Bool,
        isAccessibilityGranted: Bool,
        isMediaPlaying: Bool,
        pillDetectedOnScreen: Bool
    ) -> MacOSNowPlayingLiveActivityStatus {
        guard isMacOS27Supported else {
            return .unsupportedOS
        }
        if pillDetectedOnScreen && isMediaPlaying {
            return .detectedActiveWhilePlaying
        }
        guard isAccessibilityGranted else {
            return .accessibilityRequired
        }
        guard isMediaPlaying else {
            return .idleNoMediaPlaying
        }
        return .notDetectedWhilePlaying
    }
}

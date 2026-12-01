import Foundation

/// Apple Control Center–style home surface payload for paired phone management inside Dock Widgets.
public struct ExtensionSDUIPhoneControlCenterPayload: Codable, Equatable, Sendable {
    public let deviceName: String
    public let mockupImagePath: String?
    public let isConnected: Bool
    public let isMirroring: Bool
    public let mirrorPhase: String
    public let mirrorStatusMessage: String?
    public let isRinging: Bool
    public let mirrorActionId: String
    public let focusMirrorActionId: String?
    public let ringActionId: String
    public let dialActionId: String
    public let screenshotActionId: String
    public let capturePhotoActionId: String?

    enum CodingKeys: String, CodingKey {
        case deviceName = "device_name"
        case camelDeviceName = "deviceName"
        case mockupImagePath = "mockup_image_path"
        case camelMockupImagePath = "mockupImagePath"
        case isConnected = "is_connected"
        case camelIsConnected = "isConnected"
        case isMirroring = "is_mirroring"
        case camelIsMirroring = "isMirroring"
        case mirrorPhase = "mirror_phase"
        case camelMirrorPhase = "mirrorPhase"
        case mirrorStatusMessage = "mirror_status_message"
        case camelMirrorStatusMessage = "mirrorStatusMessage"
        case isRinging = "is_ringing"
        case camelIsRinging = "isRinging"
        case mirrorActionId = "mirror_action_id"
        case camelMirrorActionId = "mirrorActionId"
        case focusMirrorActionId = "focus_mirror_action_id"
        case camelFocusMirrorActionId = "focusMirrorActionId"
        case ringActionId = "ring_action_id"
        case camelRingActionId = "ringActionId"
        case dialActionId = "dial_action_id"
        case camelDialActionId = "dialActionId"
        case screenshotActionId = "screenshot_action_id"
        case camelScreenshotActionId = "screenshotActionId"
        case capturePhotoActionId = "capture_photo_action_id"
        case camelCapturePhotoActionId = "capturePhotoActionId"
    }

    public init(
        deviceName: String,
        mockupImagePath: String? = nil,
        isConnected: Bool,
        isMirroring: Bool,
        mirrorPhase: String? = nil,
        mirrorStatusMessage: String? = nil,
        isRinging: Bool,
        mirrorActionId: String,
        focusMirrorActionId: String? = nil,
        ringActionId: String,
        dialActionId: String,
        screenshotActionId: String,
        capturePhotoActionId: String? = nil
    ) {
        self.deviceName = deviceName
        self.mockupImagePath = mockupImagePath
        self.isConnected = isConnected
        self.isMirroring = isMirroring
        self.mirrorPhase = mirrorPhase ?? (isMirroring ? "streaming" : "idle")
        self.mirrorStatusMessage = mirrorStatusMessage
        self.isRinging = isRinging
        self.mirrorActionId = mirrorActionId
        self.focusMirrorActionId = focusMirrorActionId
        self.ringActionId = ringActionId
        self.dialActionId = dialActionId
        self.screenshotActionId = screenshotActionId
        self.capturePhotoActionId = capturePhotoActionId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        deviceName = try c.decodeIfPresent(String.self, forKey: .deviceName)
            ?? c.decodeIfPresent(String.self, forKey: .camelDeviceName)
            ?? "Phone"
        mockupImagePath = try c.decodeIfPresent(String.self, forKey: .mockupImagePath)
            ?? c.decodeIfPresent(String.self, forKey: .camelMockupImagePath)
        isConnected = try c.decodeIfPresent(Bool.self, forKey: .isConnected)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsConnected)
            ?? false
        let decodedMirroring = try c.decodeIfPresent(Bool.self, forKey: .isMirroring)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsMirroring)
            ?? false
        isMirroring = decodedMirroring
        mirrorPhase = try c.decodeIfPresent(String.self, forKey: .mirrorPhase)
            ?? c.decodeIfPresent(String.self, forKey: .camelMirrorPhase)
            ?? (decodedMirroring ? "streaming" : "idle")
        mirrorStatusMessage = try c.decodeIfPresent(String.self, forKey: .mirrorStatusMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelMirrorStatusMessage)
        isRinging = try c.decodeIfPresent(Bool.self, forKey: .isRinging)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsRinging)
            ?? false
        mirrorActionId = try c.decodeIfPresent(String.self, forKey: .mirrorActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelMirrorActionId)
            ?? ""
        focusMirrorActionId = try c.decodeIfPresent(String.self, forKey: .focusMirrorActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelFocusMirrorActionId)
        ringActionId = try c.decodeIfPresent(String.self, forKey: .ringActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelRingActionId)
            ?? ""
        dialActionId = try c.decodeIfPresent(String.self, forKey: .dialActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelDialActionId)
            ?? ""
        screenshotActionId = try c.decodeIfPresent(String.self, forKey: .screenshotActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelScreenshotActionId)
            ?? ""
        capturePhotoActionId = try c.decodeIfPresent(String.self, forKey: .capturePhotoActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelCapturePhotoActionId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(deviceName, forKey: .deviceName)
        try c.encodeIfPresent(mockupImagePath, forKey: .mockupImagePath)
        try c.encode(isConnected, forKey: .isConnected)
        try c.encode(isMirroring, forKey: .isMirroring)
        try c.encode(mirrorPhase, forKey: .mirrorPhase)
        try c.encodeIfPresent(mirrorStatusMessage, forKey: .mirrorStatusMessage)
        try c.encode(isRinging, forKey: .isRinging)
        try c.encode(mirrorActionId, forKey: .mirrorActionId)
        try c.encodeIfPresent(focusMirrorActionId, forKey: .focusMirrorActionId)
        try c.encode(ringActionId, forKey: .ringActionId)
        try c.encode(dialActionId, forKey: .dialActionId)
        try c.encode(screenshotActionId, forKey: .screenshotActionId)
        try c.encodeIfPresent(capturePhotoActionId, forKey: .capturePhotoActionId)
    }
}

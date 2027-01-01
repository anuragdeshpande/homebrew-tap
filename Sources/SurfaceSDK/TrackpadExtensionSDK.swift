import Foundation
import SurfaceContracts

/// Typed Swift SDK helpers for macOS Trackpad, Palm Rejection, Haptics, and Cursor Element bridges.
public extension ArchipelagoExtensionContext {
    func subscribeTrackpad() throws {
        try writer.sendEvent(method: "subscribe_trackpad", payload: [:])
    }

    func unsubscribeTrackpad() throws {
        try writer.sendEvent(method: "unsubscribe_trackpad", payload: [:])
    }

    func setTrackpadPalmMask(_ mask: TrackpadPalmRejectionMask, encoder: JSONEncoder = JSONEncoder()) throws {
        let data = try encoder.encode(mask)
        let object = try JSONSerialization.jsonObject(with: data)
        try writer.sendEvent(method: "set_trackpad_palm_mask", payload: object)
    }

    func clearTrackpadPalmMask(deviceId: UInt64? = nil) throws {
        var payload: [String: Any] = [:]
        if let deviceId { payload["device_id"] = deviceId }
        try writer.sendEvent(method: "clear_trackpad_palm_mask", payload: payload)
    }

    func playHapticPulse(_ request: HapticPulseRequest, encoder: JSONEncoder = JSONEncoder()) throws {
        let data = try encoder.encode(request)
        let object = try JSONSerialization.jsonObject(with: data)
        try writer.sendEvent(method: "play_haptic_pulse", payload: object)
    }

    func queryHapticDevices() throws {
        try writer.sendEvent(method: "query_haptic_devices", payload: [:])
    }

    func subscribeCursorElements() throws {
        try writer.sendEvent(method: "subscribe_cursor_elements", payload: [:])
    }

    func unsubscribeCursorElements() throws {
        try writer.sendEvent(method: "unsubscribe_cursor_elements", payload: [:])
    }

    func dispatchKeyboardShortcut(key: String, modifiers: [String]) throws {
        try writer.sendEvent(method: "dispatch_input_action", payload: [
            "kind": "shortcut",
            "key": key,
            "modifiers": modifiers
        ])
    }

    func openExternalURL(_ url: String) throws {
        try writer.sendEvent(method: "open_external_url", payload: ["url": url])
    }
}

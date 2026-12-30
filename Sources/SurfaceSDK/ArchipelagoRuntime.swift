import Foundation
import SurfaceContracts

/// Declarative registration metadata emitted once at extension launch.
public struct ExtensionRegistrationSpec: Sendable {
    public let name: String
    public let icon: String?
    public let surfaces: [String]
    public let permissions: [ExtensionPermissionDeclaration]
    public let credits: ExtensionCreditsMetadata?

    public init(
        name: String,
        icon: String? = nil,
        surfaces: [String] = [],
        permissions: [ExtensionPermissionDeclaration] = [],
        credits: ExtensionCreditsMetadata? = nil
    ) {
        self.name = name
        self.icon = icon
        self.surfaces = surfaces
        self.permissions = permissions
        self.credits = credits
    }
}

/// Thread-safe context passed to Swift extensions during startup and inbound event handling.
public struct ArchipelagoExtensionContext: Sendable {
    public let writer: ExtensionIPCWriter

    public init(writer: ExtensionIPCWriter) {
        self.writer = writer
    }

    public func sendEvent(method: String, payload: Any) throws {
        try writer.sendEvent(method: method, payload: payload)
    }

    public func setSettingsPane(_ page: SDUISettingsPage, encoder: JSONEncoder = JSONEncoder()) throws {
        let object = try encodeJSONObject(page, encoder: encoder)
        try writer.sendEvent(method: "set_settings_pane", payload: object)
    }

    public func setDockWidget(_ spec: SDUIDockWidgetSpec, encoder: JSONEncoder = JSONEncoder()) throws {
        let object = try encodeJSONObject(spec, encoder: encoder)
        try writer.sendEvent(method: "set_dock_widget", payload: object)
    }

    public func setDockWidgets(_ specs: [ExtensionDockWidgetSpec], encoder: JSONEncoder = JSONEncoder()) throws {
        let data = try encoder.encode(specs)
        let array = try JSONSerialization.jsonObject(with: data)
        try writer.sendEvent(method: "set_dock_widgets", payload: ["widgets": array])
    }

    public func removeDockWidget(id: String? = nil) throws {
        var payload: [String: Any] = [:]
        if let id, !id.isEmpty {
            payload["id"] = id
        }
        try writer.sendEvent(method: "remove_dock_widget", payload: payload)
    }

    public func expandDockWidget(id: String? = nil) throws {
        var payload: [String: Any] = [:]
        if let id, !id.isEmpty {
            payload["widget_id"] = id
        }
        try writer.sendEvent(method: "expand_dock_widget", payload: payload)
    }

    public func requestFolderBrowse(path: String, requestId: String) throws {
        try writer.sendEvent(method: "folder_browse_list", payload: [
            "path": path,
            "request_id": requestId
        ])
    }

    public func openFileItem(path: String) throws {
        try writer.sendEvent(method: "folder_open_item", payload: ["path": path])
    }

    public func revealInFinder(path: String) throws {
        try writer.sendEvent(method: "folder_reveal_in_finder", payload: ["path": path])
    }

    public func requestInstalledApps(requestId: String) throws {
        try writer.sendEvent(method: "folder_list_installed_apps", payload: ["request_id": requestId])
    }

    public func requestFilePicker(
        widgetId: String,
        targetItemId: String? = nil,
        allowFiles: Bool = true,
        allowDirectories: Bool = true,
        allowsMultiple: Bool = true,
        title: String? = nil
    ) throws {
        var payload: [String: Any] = [
            "widget_id": widgetId,
            "allow_files": allowFiles,
            "allow_directories": allowDirectories,
            "allows_multiple": allowsMultiple
        ]
        if let targetItemId, !targetItemId.isEmpty { payload["target_item_id"] = targetItemId }
        if let title, !title.isEmpty { payload["title"] = title }
        try writer.sendEvent(method: "folder_pick_files", payload: payload)
    }

    public func setSelectionActions(_ actions: [SDUISelectionActionSpec], encoder: JSONEncoder = JSONEncoder()) throws {
        let data = try encoder.encode(actions)
        let array = try JSONSerialization.jsonObject(with: data)
        try writer.sendEvent(method: "set_selection_actions", payload: array)
    }

    public func setLiveActivity(
        id: String,
        leading: Any? = nil,
        trailing: Any? = nil,
        expanded: Any? = nil,
        durationSeconds: Double? = nil,
        isPersistent: Bool? = nil,
        presentationMode: ExtensionLiveActivityPresentationMode? = nil,
        coexistencePolicy: LiveActivityCoexistencePolicy? = nil,
        compactIcon: String? = nil,
        bubbleAccentHex: String? = nil
    ) throws {
        var payload: [String: Any] = ["id": id]
        if let leading { payload["leading"] = leading }
        if let trailing { payload["trailing"] = trailing }
        if let expanded { payload["expanded"] = expanded }
        if let durationSeconds { payload["duration_seconds"] = durationSeconds }
        if let isPersistent { payload["is_persistent"] = isPersistent }
        if let presentationMode { payload["presentation_mode"] = presentationMode.rawValue }
        if let coexistencePolicy { payload["coexistence_policy"] = coexistencePolicy.rawValue }
        if let compactIcon, !compactIcon.isEmpty { payload["compact_icon"] = compactIcon }
        if let bubbleAccentHex, !bubbleAccentHex.isEmpty { payload["bubble_accent_hex"] = bubbleAccentHex }
        try writer.sendEvent(method: "set_live_activity", payload: payload)
    }

    public func clearLiveActivity(id: String? = nil) throws {
        var payload: [String: Any] = [:]
        if let id, !id.isEmpty {
            payload["id"] = id
        }
        try writer.sendEvent(method: "clear_live_activity", payload: payload)
    }

    private func encodeJSONObject<T: Encodable>(_ value: T, encoder: JSONEncoder) throws -> Any {
        let data = try encoder.encode(value)
        return try JSONSerialization.jsonObject(with: data)
    }
}

/// High-level protocol for Swift Archipelago extensions backed by ``ArchipelagoRuntime``.
public protocol ArchipelagoExtension {
    var registration: ExtensionRegistrationSpec { get }
    func initialSettingsPage() -> SDUISettingsPage?
    func initialDockWidget() -> SDUIDockWidgetSpec?
    func onStart(context: ArchipelagoExtensionContext) throws
    func handleEvent(_ frame: ExtensionIPCFrame, context: ArchipelagoExtensionContext) throws
}

public extension ArchipelagoExtension {
    func initialSettingsPage() -> SDUISettingsPage? { nil }
    func initialDockWidget() -> SDUIDockWidgetSpec? { nil }
    func onStart(context: ArchipelagoExtensionContext) throws {}
}

/// Synchronous length-prefixed IPC loop handling handshake, initial surfaces, heartbeat-acks, and events.
public enum ArchipelagoRuntime {
    public static func run(
        _ extensionInstance: inout any ArchipelagoExtension,
        input: FileHandle = .standardInput,
        output: FileHandle = .standardOutput
    ) throws {
        let writer = ExtensionIPCWriter(handle: output)
        let context = ArchipelagoExtensionContext(writer: writer)

        let reg = extensionInstance.registration
        try writer.sendHandshake(
            name: reg.name,
            icon: reg.icon,
            surfaces: reg.surfaces,
            permissions: reg.permissions,
            credits: reg.credits
        )

        if let settingsPage = extensionInstance.initialSettingsPage() {
            try context.setSettingsPane(settingsPage)
        }
        if let dockWidget = extensionInstance.initialDockWidget() {
            try context.setDockWidget(dockWidget)
        }
        try extensionInstance.onStart(context: context)

        while let frame = try ExtensionIPCFraming.readFrame(from: input) {
            switch frame.kind {
            case "heartbeat":
                try writer.sendHeartbeatAck(nonce: frame.nonce)
            case "terminate":
                return
            case "event", "request":
                try extensionInstance.handleEvent(frame, context: context)
            default:
                break
            }
        }
    }
}

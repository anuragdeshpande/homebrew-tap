import Foundation
import SurfaceContracts

/// Ergonomic helpers for Swift Archipelago extensions using the Inter-Extension Bus.
public extension ExtensionIPCWriter {
    func busSubscribe(service: String, topic: String? = nil) throws {
        var payload: [String: Any] = ["service": service]
        if let topic {
            payload["topic"] = topic
        }
        try sendEvent(method: "bus_subscribe", payload: payload)
    }

    func busPublish(service: String, topic: String? = nil, payload: Any) throws {
        var body: [String: Any] = [
            "service": service,
            "payload": payload
        ]
        if let topic {
            body["topic"] = topic
        }
        try sendEvent(method: "bus_publish", payload: body)
    }

    func busInvoke(
        requestId: String,
        service: String,
        method: String,
        payload: Any,
        timeoutMs: UInt64? = nil
    ) throws {
        var body: [String: Any] = [
            "request_id": requestId,
            "service": service,
            "method": method,
            "payload": payload
        ]
        if let timeoutMs {
            body["timeout_ms"] = timeoutMs
        }
        try sendEvent(method: "bus_invoke", payload: body)
    }

    func busRespond(
        requestId: String,
        ok: Bool,
        payload: Any? = nil,
        errorCode: BusErrorCode? = nil,
        errorMessage: String? = nil
    ) throws {
        var body: [String: Any] = [
            "request_id": requestId,
            "ok": ok
        ]
        if let payload {
            body["payload"] = payload
        }
        if let errorCode {
            body["error_code"] = errorCode.rawValue
        }
        if let errorMessage {
            body["error_message"] = errorMessage
        }
        try sendEvent(method: "bus_respond", payload: body)
    }

    func busListPeers(service: String? = nil) throws {
        var body: [String: Any] = [:]
        if let service {
            body["service"] = service
        }
        try sendEvent(method: "bus_list_peers", payload: body)
    }
}

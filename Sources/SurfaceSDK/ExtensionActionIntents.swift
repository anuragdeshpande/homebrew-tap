import Foundation
import SurfaceContracts

/// Ergonomic helpers for Swift Archipelago extensions declaring and serving Action Intents
/// for MacroPad, Meridian, and the CLI.
public extension ExtensionIPCWriter {
    func registerActionIntents(_ intents: [ExtensionActionIntent]) throws {
        let data = try JSONEncoder().encode(["intents": intents])
        guard let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        try sendEvent(method: "register_action_intents", payload: payload)
    }

    func updateIntentMetrics(_ updates: [ActionIntentMetricUpdate]) throws {
        let data = try JSONEncoder().encode(["metrics": updates])
        guard let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        try sendEvent(method: "update_intent_metrics", payload: payload)
    }

    func replyActionIntent(_ result: ActionIntentResult) throws {
        let data = try JSONEncoder().encode(result)
        guard let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        try sendEvent(method: "action_intent_result", payload: payload)
    }
}

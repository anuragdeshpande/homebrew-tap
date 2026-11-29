import Foundation
import SurfaceContracts

/// Ergonomic **EdgeVisualizerKit** IPC helpers for Swift extensions using `SurfaceSDK`.
///
/// Enables any out-of-process extension (e.g., Meetings/Calls stereo caller visualizer,
/// 5.1/7.1 Surround music player, or ambient voice/progress indicators) to claim screen edges,
/// push custom real-time band arrays, and release leases safely through `ExtensionHostManager`.
extension ExtensionIPCWriter {
    /// Acquires or updates a screen-edge visualizer lease on the Archipelago host.
    public func setEdgeVisualizer(_ lease: EdgeVisualizerLease, encoder: JSONEncoder = JSONEncoder()) throws {
        let data = try encoder.encode(lease)
        let object = try JSONSerialization.jsonObject(with: data)
        try sendEvent(method: "set_edge_visualizer", payload: object)
    }

    /// Pushes normalized frequency bands (any length, resampled to 64 bands by the host) for
    /// a claimed lease and optional specific edge.
    public func updateEdgeVisualizerBands(
        leaseId: String,
        edge: VisualizerScreenEdge? = nil,
        bands: [Float],
        isActive: Bool = true
    ) throws {
        var payload: [String: Any] = [
            "leaseId": leaseId,
            "bands": bands.map { Double($0) },
            "isActive": isActive
        ]
        if let edge {
            payload["edge"] = edge.rawValue
        }
        try sendEvent(method: "update_edge_visualizer_bands", payload: payload)
    }

    /// Releases a specific edge visualizer lease (or all leases owned by this extension if `leaseId == nil`).
    public func clearEdgeVisualizer(leaseId: String? = nil) throws {
        var payload: [String: Any] = [:]
        if let leaseId {
            payload["leaseId"] = leaseId
        }
        try sendEvent(method: "clear_edge_visualizer", payload: payload)
    }
}

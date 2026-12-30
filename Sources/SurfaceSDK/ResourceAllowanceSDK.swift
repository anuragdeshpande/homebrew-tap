import Foundation
import SurfaceContracts

/// Ergonomic **Resource Allowance** IPC helpers for Swift extensions using `SurfaceSDK`.
///
/// Allows extensions to transparently disclose user-approved resource buffers (e.g. high-refresh
/// rendering, local indexing, live audio analysis) so Performance Monitor displays the approved
/// budget and adjusts spike alert thresholds instead of reporting false underperformance.
extension ExtensionIPCWriter {
    /// Registers or updates a user-approved resource allowance with the Archipelago host.
    public func reportResourceAllowance(
        _ allowance: ResourceBudgetAllowance,
        encoder: JSONEncoder = JSONEncoder()
    ) throws {
        let data = try encoder.encode(allowance.clamped())
        let object = try JSONSerialization.jsonObject(with: data)
        try sendEvent(method: "report_resource_allowance", payload: object)
    }

    /// Clears a specific resource allowance (or all allowances owned by this extension when `id == nil`).
    public func clearResourceAllowance(id: String? = nil) throws {
        var payload: [String: Any] = [:]
        if let id {
            payload["id"] = id
        }
        try sendEvent(method: "clear_resource_allowance", payload: payload)
    }
}

import Foundation
import SurfaceContracts

/// Ergonomic helpers for Swift Enterprise extensions invoking read-only `EnterpriseAPIKit`
/// wrappers routed strictly through the originating `archipelago-enterprise` control plane.
public extension ExtensionIPCWriter {
    func invokeEnterpriseAPI(
        requestId: String,
        wrapperId: String,
        method: String,
        path: String,
        body: String? = nil
    ) throws {
        var payload: [String: Any] = [
            "requestId": requestId,
            "wrapperId": wrapperId,
            "method": method.uppercased(),
            "path": path
        ]
        if let body {
            payload["body"] = body
        }
        try sendEvent(method: "enterprise_api_invoke", payload: payload)
    }

    func fetchTykLogs(requestId: String, wrapperId: String = "tyk", query: String = "") throws {
        let suffix = query.isEmpty ? "" : "?\(query)"
        try invokeEnterpriseAPI(requestId: requestId, wrapperId: wrapperId, method: "GET", path: "/api/logs\(suffix)")
    }

    func fetchTykApis(requestId: String, wrapperId: String = "tyk") throws {
        try invokeEnterpriseAPI(requestId: requestId, wrapperId: wrapperId, method: "GET", path: "/api/apis")
    }

    func invokeZabbixReadOnly(requestId: String, wrapperId: String = "zabbix", jsonRPCBody: String) throws {
        try invokeEnterpriseAPI(requestId: requestId, wrapperId: wrapperId, method: "POST", path: "/api_jsonrpc.php", body: jsonRPCBody)
    }

    func fetchJiraDashboards(requestId: String, wrapperId: String = "jira", apiVersion: Int = 3) throws {
        let ver = apiVersion == 2 ? 2 : 3
        try invokeEnterpriseAPI(requestId: requestId, wrapperId: wrapperId, method: "GET", path: "/rest/api/\(ver)/dashboard")
    }
}

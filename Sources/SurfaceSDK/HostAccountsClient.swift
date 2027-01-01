import Foundation
import SurfaceContracts

/// Ergonomic helpers for Swift extensions using the zero-token host Accounts Vault bridge.
/// Child extensions never store or receive raw tokens; all authenticated calls execute host-side.
public extension ExtensionIPCWriter {
    func registerHostAccount(
        requestId: String = UUID().uuidString,
        provider: AccountProviderKind,
        host: String,
        baseURL: String,
        username: String,
        displayLabel: String,
        secretBackend: AccountSecretBackendKind = .osVault,
        secretValue: String? = nil,
        secretReference: String? = nil
    ) throws {
        var payload: [String: Any] = [
            "requestId": requestId,
            "provider": provider.rawValue,
            "host": host,
            "baseURL": baseURL,
            "username": username,
            "displayLabel": displayLabel,
            "secretBackend": secretBackend.rawValue
        ]
        if let secretValue { payload["secretValue"] = secretValue }
        if let secretReference { payload["secretReference"] = secretReference }
        try sendEvent(method: "accounts_register", payload: payload)
    }

    func listHostAccounts(requestId: String = UUID().uuidString) throws {
        try sendEvent(method: "accounts_list_available", payload: ["requestId": requestId])
    }

    func requestHostAccountAccess(
        requestId: String = UUID().uuidString,
        accountId: String,
        scopes: [String] = ["read"],
        reason: String
    ) throws {
        try sendEvent(
            method: "accounts_request_access",
            payload: [
                "requestId": requestId,
                "accountId": accountId,
                "scopes": scopes,
                "reason": reason
            ]
        )
    }

    func invokeHostAccountAPI(_ request: BrokeredAccountAPIRequest) throws {
        let data = try JSONEncoder().encode(request)
        guard let payload = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return
        }
        try sendEvent(method: "accounts_api_request", payload: payload)
    }
}

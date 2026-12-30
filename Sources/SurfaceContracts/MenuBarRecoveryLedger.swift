import Foundation

public struct MenuBarRecoveryLedger: Codable, Equatable, Sendable {
    public var hiddenAppBundleIDs: [String]
    public var savedSystemItemValues: [String: Int]
    public var savedAXVisualSupportCurrentHost: Bool?
    public var savedAXVisualSupportAnyHost: Bool?
    public var savedAXVisualSupportCurrentHostWasMissing: Bool
    public var savedAXVisualSupportAnyHostWasMissing: Bool
    public var savedHiddenLiveActivityClients: [String]
    public var addedHiddenLiveActivityClients: [String]
    public var axVisualSupportInsertedByArchipelago: Bool
    public var insertedAppBundleIDs: [String]
    public var savedAppVisibleCCValues: [String: Int]
    public var ownerPID: Int32?

    public init(
        hiddenAppBundleIDs: [String] = [],
        savedSystemItemValues: [String: Int] = [:],
        savedAXVisualSupportCurrentHost: Bool? = nil,
        savedAXVisualSupportAnyHost: Bool? = nil,
        savedAXVisualSupportCurrentHostWasMissing: Bool = false,
        savedAXVisualSupportAnyHostWasMissing: Bool = false,
        savedHiddenLiveActivityClients: [String] = [],
        addedHiddenLiveActivityClients: [String] = [],
        axVisualSupportInsertedByArchipelago: Bool = false,
        insertedAppBundleIDs: [String] = [],
        savedAppVisibleCCValues: [String: Int] = [:],
        ownerPID: Int32? = nil
    ) {
        self.hiddenAppBundleIDs = hiddenAppBundleIDs
        self.savedSystemItemValues = savedSystemItemValues
        self.savedAXVisualSupportCurrentHost = savedAXVisualSupportCurrentHost
        self.savedAXVisualSupportAnyHost = savedAXVisualSupportAnyHost
        self.savedAXVisualSupportCurrentHostWasMissing = savedAXVisualSupportCurrentHostWasMissing
        self.savedAXVisualSupportAnyHostWasMissing = savedAXVisualSupportAnyHostWasMissing
        self.savedHiddenLiveActivityClients = savedHiddenLiveActivityClients
        self.addedHiddenLiveActivityClients = addedHiddenLiveActivityClients
        self.axVisualSupportInsertedByArchipelago = axVisualSupportInsertedByArchipelago
        self.insertedAppBundleIDs = insertedAppBundleIDs
        self.savedAppVisibleCCValues = savedAppVisibleCCValues
        self.ownerPID = ownerPID
    }

    private enum CodingKeys: String, CodingKey {
        case hiddenAppBundleIDs
        case savedSystemItemValues
        case savedAXVisualSupportCurrentHost
        case savedAXVisualSupportAnyHost
        case savedAXVisualSupportCurrentHostWasMissing
        case savedAXVisualSupportAnyHostWasMissing
        case savedHiddenLiveActivityClients
        case addedHiddenLiveActivityClients
        case axVisualSupportInsertedByArchipelago
        case insertedAppBundleIDs
        case savedAppVisibleCCValues
        case ownerPID
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.init(
            hiddenAppBundleIDs: try c.decodeIfPresent([String].self, forKey: .hiddenAppBundleIDs) ?? [],
            savedSystemItemValues: try c.decodeIfPresent([String: Int].self, forKey: .savedSystemItemValues) ?? [:],
            savedAXVisualSupportCurrentHost: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportCurrentHost),
            savedAXVisualSupportAnyHost: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportAnyHost),
            savedAXVisualSupportCurrentHostWasMissing: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportCurrentHostWasMissing) ?? false,
            savedAXVisualSupportAnyHostWasMissing: try c.decodeIfPresent(Bool.self, forKey: .savedAXVisualSupportAnyHostWasMissing) ?? false,
            savedHiddenLiveActivityClients: try c.decodeIfPresent([String].self, forKey: .savedHiddenLiveActivityClients) ?? [],
            addedHiddenLiveActivityClients: try c.decodeIfPresent([String].self, forKey: .addedHiddenLiveActivityClients) ?? [],
            axVisualSupportInsertedByArchipelago: try c.decodeIfPresent(Bool.self, forKey: .axVisualSupportInsertedByArchipelago) ?? false,
            insertedAppBundleIDs: try c.decodeIfPresent([String].self, forKey: .insertedAppBundleIDs) ?? [],
            savedAppVisibleCCValues: try c.decodeIfPresent([String: Int].self, forKey: .savedAppVisibleCCValues) ?? [:],
            ownerPID: try c.decodeIfPresent(Int32.self, forKey: .ownerPID)
        )
    }

    public var hasOrphanedIconManagerState: Bool {
        !hiddenAppBundleIDs.isEmpty || !savedSystemItemValues.isEmpty || !savedAppVisibleCCValues.isEmpty
    }

    /// Returns `true` when this ledger is stamped with a different live process ID.
    public func isOwnedByAnotherLiveProcess(
        currentPID: Int32 = ProcessInfo.processInfo.processIdentifier,
        isProcessAlive: (Int32) -> Bool
    ) -> Bool {
        guard let ownerPID, ownerPID > 0, ownerPID != currentPID else { return false }
        return isProcessAlive(ownerPID)
    }
}

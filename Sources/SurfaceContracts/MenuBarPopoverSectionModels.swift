import Foundation

/// User-defined organizational section displayed inside the Menu Bar Icon Manager's
/// floating overflow popover. Member items remain `.floating` in `itemSections` so
/// the hiding state machine and recovery ledger remain unchanged.
public struct MenuBarPopoverCustomSection: Codable, Equatable, Identifiable, Sendable {
    public var id: String
    public var name: String
    public var itemIDs: [String]

    public init(
        id: String = UUID().uuidString,
        name: String,
        itemIDs: [String] = []
    ) {
        let trimmedID = id.trimmingCharacters(in: .whitespacesAndNewlines)
        self.id = trimmedID.isEmpty ? UUID().uuidString : trimmedID
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        var seen = Set<String>()
        self.itemIDs = itemIDs
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }
}

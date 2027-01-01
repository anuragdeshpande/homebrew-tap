import Foundation

/// Upstream source repository credit for extensions refactored from or based on an existing project.
public struct ExtensionSourceRepositoryCredit: Codable, Equatable, Sendable {
    public let name: String
    public let repositoryURL: String
    public let author: String
    public let license: String
    public let notes: String?

    enum CodingKeys: String, CodingKey {
        case name
        case repositoryURL = "repository_url"
        case camelRepositoryURL = "repositoryURL"
        case author
        case license
        case notes
    }

    public init(
        name: String,
        repositoryURL: String,
        author: String,
        license: String,
        notes: String? = nil
    ) {
        self.name = name
        self.repositoryURL = repositoryURL
        self.author = author
        self.license = license
        self.notes = notes
    }

    public var isValid: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !author.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !license.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && URL(string: repositoryURL.trimmingCharacters(in: .whitespacesAndNewlines)) != nil
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        name = try c.decode(String.self, forKey: .name)
        repositoryURL = try c.decodeIfPresent(String.self, forKey: .repositoryURL)
            ?? c.decode(String.self, forKey: .camelRepositoryURL)
        author = try c.decode(String.self, forKey: .author)
        license = try c.decode(String.self, forKey: .license)
        notes = try c.decodeIfPresent(String.self, forKey: .notes)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(name, forKey: .name)
        try c.encode(repositoryURL, forKey: .repositoryURL)
        try c.encode(author, forKey: .author)
        try c.encode(license, forKey: .license)
        try c.encodeIfPresent(notes, forKey: .notes)
    }
}

/// Open-source or project attribution entry shown in the Credits Attributions sub-panel.
public struct ExtensionAttributionItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let author: String?
    public let license: String?
    public let url: String?
    public let summary: String
    public let iconName: String

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case author
        case license
        case url
        case summary
        case iconName = "icon_name"
        case camelIconName = "iconName"
    }

    public init(
        id: String,
        title: String,
        author: String? = nil,
        license: String? = nil,
        url: String? = nil,
        summary: String,
        iconName: String = "heart.text.square"
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.license = license
        self.url = url
        self.summary = summary
        self.iconName = iconName
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decode(String.self, forKey: .title)
        author = try c.decodeIfPresent(String.self, forKey: .author)
        license = try c.decodeIfPresent(String.self, forKey: .license)
        url = try c.decodeIfPresent(String.self, forKey: .url)
        summary = try c.decode(String.self, forKey: .summary)
        iconName = try c.decodeIfPresent(String.self, forKey: .iconName)
            ?? c.decodeIfPresent(String.self, forKey: .camelIconName)
            ?? "heart.text.square"
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(author, forKey: .author)
        try c.encodeIfPresent(license, forKey: .license)
        try c.encodeIfPresent(url, forKey: .url)
        try c.encode(summary, forKey: .summary)
        try c.encode(iconName, forKey: .iconName)
    }
}

/// Status of an upstream pull request / merge request contributed back to a parent repository.
public enum ExtensionUpstreamContributionStatus: String, Codable, Equatable, Sendable, CaseIterable {
    case open
    case merged
    case draft
    case closed

    public var displayLabel: String {
        switch self {
        case .open: return "Open"
        case .merged: return "Merged"
        case .draft: return "Draft"
        case .closed: return "Closed"
        }
    }
}

/// Curated record describing a pull request or merge request contributed back to an upstream repository.
public struct ExtensionUpstreamContribution: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let number: Int
    public let title: String
    public let summary: String
    public let url: String
    public let repositoryURL: String
    public let status: ExtensionUpstreamContributionStatus
    public let mergedAt: String?

    enum CodingKeys: String, CodingKey {
        case id
        case number
        case title
        case summary
        case url
        case repositoryURL = "repository_url"
        case camelRepositoryURL = "repositoryURL"
        case status
        case mergedAt = "merged_at"
        case camelMergedAt = "mergedAt"
    }

    public init(
        id: String,
        number: Int,
        title: String,
        summary: String,
        url: String,
        repositoryURL: String,
        status: ExtensionUpstreamContributionStatus,
        mergedAt: String? = nil
    ) {
        self.id = id
        self.number = number
        self.title = title
        self.summary = summary
        self.url = url
        self.repositoryURL = repositoryURL
        self.status = status
        self.mergedAt = mergedAt
    }

    public var isValid: Bool {
        guard number > 0,
              !id.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              let parsedURL = URL(string: url.trimmingCharacters(in: .whitespacesAndNewlines)),
              parsedURL.scheme?.lowercased() == "https",
              parsedURL.host?.isEmpty == false,
              let parsedRepo = URL(string: repositoryURL.trimmingCharacters(in: .whitespacesAndNewlines)),
              parsedRepo.scheme?.lowercased() == "https",
              parsedRepo.host?.isEmpty == false else {
            return false
        }
        return true
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        number = try c.decode(Int.self, forKey: .number)
        title = try c.decode(String.self, forKey: .title)
        summary = try c.decodeIfPresent(String.self, forKey: .summary) ?? ""
        url = try c.decode(String.self, forKey: .url)
        repositoryURL = try c.decodeIfPresent(String.self, forKey: .repositoryURL)
            ?? c.decode(String.self, forKey: .camelRepositoryURL)
        status = try c.decodeIfPresent(ExtensionUpstreamContributionStatus.self, forKey: .status) ?? .open
        mergedAt = try c.decodeIfPresent(String.self, forKey: .mergedAt)
            ?? c.decodeIfPresent(String.self, forKey: .camelMergedAt)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(number, forKey: .number)
        try c.encode(title, forKey: .title)
        try c.encode(summary, forKey: .summary)
        try c.encode(url, forKey: .url)
        try c.encode(repositoryURL, forKey: .repositoryURL)
        try c.encode(status, forKey: .status)
        try c.encodeIfPresent(mergedAt, forKey: .mergedAt)
    }
}

/// Extension-declared repository credit and attribution disclosures sent at registration.
public struct ExtensionCreditsMetadata: Codable, Equatable, Sendable {
    public let basedOn: ExtensionSourceRepositoryCredit?
    public let attributions: [ExtensionAttributionItem]
    public let upstreamContributions: [ExtensionUpstreamContribution]
    public let isSealed: Bool

    enum CodingKeys: String, CodingKey {
        case basedOn = "based_on"
        case camelBasedOn = "basedOn"
        case attributions
        case upstreamContributions = "upstream_contributions"
        case camelUpstreamContributions = "upstreamContributions"
        case isSealed = "is_sealed"
        case camelIsSealed = "isSealed"
    }

    public init(
        basedOn: ExtensionSourceRepositoryCredit? = nil,
        attributions: [ExtensionAttributionItem] = [],
        upstreamContributions: [ExtensionUpstreamContribution] = [],
        isSealed: Bool = true
    ) {
        self.basedOn = basedOn
        self.attributions = attributions
        self.upstreamContributions = upstreamContributions
        self.isSealed = isSealed
    }

    public var acceptedUpstreamMergeCount: Int {
        upstreamContributions.filter { $0.status == .merged }.count
    }

    public var hasContent: Bool {
        basedOn != nil || !attributions.isEmpty || !upstreamContributions.isEmpty
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        basedOn = try c.decodeIfPresent(ExtensionSourceRepositoryCredit.self, forKey: .basedOn)
            ?? c.decodeIfPresent(ExtensionSourceRepositoryCredit.self, forKey: .camelBasedOn)
        attributions = try c.decodeIfPresent([ExtensionAttributionItem].self, forKey: .attributions) ?? []
        upstreamContributions = try c.decodeIfPresent([ExtensionUpstreamContribution].self, forKey: .upstreamContributions)
            ?? c.decodeIfPresent([ExtensionUpstreamContribution].self, forKey: .camelUpstreamContributions)
            ?? []
        isSealed = try c.decodeIfPresent(Bool.self, forKey: .isSealed)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsSealed)
            ?? true
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(basedOn, forKey: .basedOn)
        try c.encode(attributions, forKey: .attributions)
        try c.encode(upstreamContributions, forKey: .upstreamContributions)
        try c.encode(isSealed, forKey: .isSealed)
    }
}

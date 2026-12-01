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

/// Extension-declared repository credit and attribution disclosures sent at registration.
public struct ExtensionCreditsMetadata: Codable, Equatable, Sendable {
    public let basedOn: ExtensionSourceRepositoryCredit?
    public let attributions: [ExtensionAttributionItem]

    enum CodingKeys: String, CodingKey {
        case basedOn = "based_on"
        case camelBasedOn = "basedOn"
        case attributions
    }

    public init(
        basedOn: ExtensionSourceRepositoryCredit? = nil,
        attributions: [ExtensionAttributionItem] = []
    ) {
        self.basedOn = basedOn
        self.attributions = attributions
    }

    public var hasContent: Bool {
        basedOn != nil || !attributions.isEmpty
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        basedOn = try c.decodeIfPresent(ExtensionSourceRepositoryCredit.self, forKey: .basedOn)
            ?? c.decodeIfPresent(ExtensionSourceRepositoryCredit.self, forKey: .camelBasedOn)
        attributions = try c.decodeIfPresent([ExtensionAttributionItem].self, forKey: .attributions) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(basedOn, forKey: .basedOn)
        try c.encode(attributions, forKey: .attributions)
    }
}

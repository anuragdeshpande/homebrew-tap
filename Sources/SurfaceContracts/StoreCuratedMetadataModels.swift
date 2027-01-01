import Foundation

/// Pricing tier for a curated Store extension. `.pro` is reserved for Phase 2 monetization.
public enum StorePricingTier: String, Codable, Equatable, Sendable {
    case free
    case pro
}

/// Qualitative resource impact level declared in a curated extension's Usage Facts.
public enum StoreCuratedImpactLevel: String, Codable, Equatable, Sendable {
    case insignificant = "Insignificant"
    case low = "Low"
    case medium = "Medium"
    case high = "High"
}

/// Icon-paired metadata item in a curated extension manifest.
public struct StoreCuratedIconFact: Codable, Equatable, Sendable {
    public let id: String
    public let iconName: String
    public let title: String
    public let detail: String

    public init(id: String, iconName: String, title: String, detail: String) {
        self.id = id
        self.iconName = iconName
        self.title = title
        self.detail = detail
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        iconName = try c.decodeIfPresent(String.self, forKey: .iconName) ?? "shippingbox"
        title = try c.decode(String.self, forKey: .title)
        detail = try c.decode(String.self, forKey: .detail)
    }
}

/// Qualitative Usage Facts declared in the remote curated index.
public struct StoreCuratedUsageFacts: Codable, Equatable, Sendable {
    public let cpu: StoreCuratedImpactLevel
    public let ram: StoreCuratedImpactLevel
    public let gpu: StoreCuratedImpactLevel
    public let externalDownloads: [StoreCuratedIconFact]

    public init(
        cpu: StoreCuratedImpactLevel,
        ram: StoreCuratedImpactLevel,
        gpu: StoreCuratedImpactLevel,
        externalDownloads: [StoreCuratedIconFact] = []
    ) {
        self.cpu = cpu
        self.ram = ram
        self.gpu = gpu
        self.externalDownloads = externalDownloads
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        cpu = try c.decode(StoreCuratedImpactLevel.self, forKey: .cpu)
        ram = try c.decode(StoreCuratedImpactLevel.self, forKey: .ram)
        gpu = try c.decode(StoreCuratedImpactLevel.self, forKey: .gpu)
        externalDownloads = try c.decodeIfPresent([StoreCuratedIconFact].self, forKey: .externalDownloads) ?? []
    }
}

/// Host capability and attribution disclosures declared in the remote curated index.
public struct StoreCuratedPrivacyAndAttributions: Codable, Equatable, Sendable {
    public let hostCapabilities: [StoreCuratedIconFact]
    public let attributions: [StoreCuratedIconFact]
    public let basedOn: ExtensionSourceRepositoryCredit?
    public let upstreamContributions: [ExtensionUpstreamContribution]

    public var acceptedUpstreamMergeCount: Int {
        upstreamContributions.filter { $0.status == .merged }.count
    }

    public init(
        hostCapabilities: [StoreCuratedIconFact] = [],
        attributions: [StoreCuratedIconFact] = [],
        basedOn: ExtensionSourceRepositoryCredit? = nil,
        upstreamContributions: [ExtensionUpstreamContribution] = []
    ) {
        self.hostCapabilities = hostCapabilities
        self.attributions = attributions
        self.basedOn = basedOn
        self.upstreamContributions = upstreamContributions
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        hostCapabilities = try container.decodeIfPresent([StoreCuratedIconFact].self, forKey: .hostCapabilities) ?? []
        attributions = try container.decodeIfPresent([StoreCuratedIconFact].self, forKey: .attributions) ?? []
        basedOn = try container.decodeIfPresent(ExtensionSourceRepositoryCredit.self, forKey: .basedOn)
        upstreamContributions = try container.decodeIfPresent([ExtensionUpstreamContribution].self, forKey: .upstreamContributions) ?? []
    }
}

/// Changelog entry in a curated extension's version history.
public struct StoreCuratedVersionEntry: Codable, Equatable, Sendable {
    public let version: String
    public let dateLabel: String
    public let changes: [String]

    public init(version: String, dateLabel: String, changes: [String]) {
        self.version = version
        self.dateLabel = dateLabel
        self.changes = changes
    }
}

/// Declarative PreviewKit scene or developer-bundled media item for Storefront listings.
public struct StoreCuratedPreviewScene: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String
    public let leadingIcon: String
    public let leadingText: String
    public let trailingText: String
    public let trailingIcon: String
    public let hoverDetailValue: String
    public let sliderProgress: Double?
    public let customMediaURL: String?
    public let isVideo: Bool
    public let surfaceKind: PreviewSurfaceKind
    public let widgetKey: String?
    public let surfaceStyleOverride: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case subtitle
        case leadingIcon
        case leadingText
        case trailingText
        case trailingIcon
        case hoverDetailValue
        case hoverDetail
        case sliderProgress
        case customMediaURL
        case isVideo
        case surfaceKind
        case widgetKey
        case surfaceStyleOverride
    }

    public init(
        id: String,
        title: String,
        subtitle: String,
        leadingIcon: String = "sparkles",
        leadingText: String = "",
        trailingText: String = "",
        trailingIcon: String = "",
        hoverDetailValue: String = "",
        sliderProgress: Double? = nil,
        customMediaURL: String? = nil,
        isVideo: Bool = false,
        surfaceKind: PreviewSurfaceKind = .notification,
        widgetKey: String? = nil,
        surfaceStyleOverride: String? = nil
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.leadingIcon = leadingIcon
        self.leadingText = leadingText
        self.trailingText = trailingText
        self.trailingIcon = trailingIcon
        self.hoverDetailValue = hoverDetailValue
        self.sliderProgress = sliderProgress
        self.customMediaURL = customMediaURL
        self.isVideo = isVideo
        self.surfaceKind = surfaceKind
        self.widgetKey = widgetKey
        self.surfaceStyleOverride = surfaceStyleOverride
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        title = try container.decode(String.self, forKey: .title)
        subtitle = try container.decode(String.self, forKey: .subtitle)
        leadingIcon = try container.decodeIfPresent(String.self, forKey: .leadingIcon) ?? "sparkles"
        leadingText = try container.decodeIfPresent(String.self, forKey: .leadingText) ?? ""
        trailingText = try container.decodeIfPresent(String.self, forKey: .trailingText) ?? ""
        trailingIcon = try container.decodeIfPresent(String.self, forKey: .trailingIcon) ?? ""
        let explicitHover = try container.decodeIfPresent(String.self, forKey: .hoverDetailValue)
        let rustHover = try container.decodeIfPresent(String.self, forKey: .hoverDetail)
        hoverDetailValue = explicitHover ?? rustHover ?? ""
        sliderProgress = try container.decodeIfPresent(Double.self, forKey: .sliderProgress)
        customMediaURL = try container.decodeIfPresent(String.self, forKey: .customMediaURL)
        isVideo = try container.decodeIfPresent(Bool.self, forKey: .isVideo) ?? false
        surfaceKind = try container.decodeIfPresent(String.self, forKey: .surfaceKind)
            .flatMap(PreviewSurfaceKind.init(rawValue:)) ?? .notification
        widgetKey = try container.decodeIfPresent(String.self, forKey: .widgetKey)
        surfaceStyleOverride = try container.decodeIfPresent(String.self, forKey: .surfaceStyleOverride)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(subtitle, forKey: .subtitle)
        try container.encode(leadingIcon, forKey: .leadingIcon)
        try container.encode(leadingText, forKey: .leadingText)
        try container.encode(trailingText, forKey: .trailingText)
        try container.encode(trailingIcon, forKey: .trailingIcon)
        try container.encode(hoverDetailValue, forKey: .hoverDetailValue)
        try container.encodeIfPresent(sliderProgress, forKey: .sliderProgress)
        try container.encodeIfPresent(customMediaURL, forKey: .customMediaURL)
        try container.encode(isVideo, forKey: .isVideo)
        try container.encode(surfaceKind, forKey: .surfaceKind)
        try container.encodeIfPresent(widgetKey, forKey: .widgetKey)
        try container.encodeIfPresent(surfaceStyleOverride, forKey: .surfaceStyleOverride)
    }
}

/// Per-platform downloadable artifact descriptor (e.g. `macos-universal`, `windows-x64`, `windows-arm64`).
public struct StorePlatformArtifact: Codable, Equatable, Sendable {
    public let url: String
    public let sizeBytes: UInt64
    public let sha256: String

    public init(url: String, sizeBytes: UInt64, sha256: String) {
        self.url = url
        self.sizeBytes = sizeBytes
        self.sha256 = sha256
    }
}

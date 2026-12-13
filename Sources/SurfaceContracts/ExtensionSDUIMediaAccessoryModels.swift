import Foundation

/// Repeat mode for the unified native SDUI media player primitive.
public enum ExtensionSDUIMediaRepeatMode: String, Codable, Equatable, Sendable {
    case off
    case all
    case one
}

/// One upcoming item rendered in the shared "Playing Next" queue panel.
public struct ExtensionSDUIMediaQueueItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let artist: String
    public let artworkUrl: String?
    public let artworkBase64: String?
    public let canPromoteNext: Bool
    public let canRemove: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case artist
        case artworkUrl = "artwork_url"
        case artworkUrlCamel = "artworkUrl"
        case artworkBase64 = "artwork_base64"
        case artworkBase64Camel = "artworkBase64"
        case canPromoteNext = "can_promote_next"
        case canPromoteNextCamel = "canPromoteNext"
        case canRemove = "can_remove"
        case canRemoveCamel = "canRemove"
    }

    public init(
        id: String,
        title: String,
        artist: String = "",
        artworkUrl: String? = nil,
        artworkBase64: String? = nil,
        canPromoteNext: Bool = false,
        canRemove: Bool = false
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.artworkUrl = artworkUrl
        self.artworkBase64 = artworkBase64
        self.canPromoteNext = canPromoteNext
        self.canRemove = canRemove
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        artist = try c.decodeIfPresent(String.self, forKey: .artist) ?? ""
        artworkUrl = try c.decodeIfPresent(String.self, forKey: .artworkUrl)
            ?? c.decodeIfPresent(String.self, forKey: .artworkUrlCamel)
        artworkBase64 = try c.decodeIfPresent(String.self, forKey: .artworkBase64)
            ?? c.decodeIfPresent(String.self, forKey: .artworkBase64Camel)
        canPromoteNext = try c.decodeIfPresent(Bool.self, forKey: .canPromoteNext)
            ?? c.decodeIfPresent(Bool.self, forKey: .canPromoteNextCamel)
            ?? false
        canRemove = try c.decodeIfPresent(Bool.self, forKey: .canRemove)
            ?? c.decodeIfPresent(Bool.self, forKey: .canRemoveCamel)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(artist, forKey: .artist)
        try c.encodeIfPresent(artworkUrl, forKey: .artworkUrl)
        try c.encodeIfPresent(artworkBase64, forKey: .artworkBase64)
        if canPromoteNext {
            try c.encode(canPromoteNext, forKey: .canPromoteNext)
        }
        if canRemove {
            try c.encode(canRemove, forKey: .canRemove)
        }
    }
}

/// One selectable playlist entry rendered in the unified playlist drawer.
public struct ExtensionSDUIMediaPlaylistItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let trackCount: Int?
    public let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case trackCount = "track_count"
        case trackCountCamel = "trackCount"
        case isActive = "is_active"
        case isActiveCamel = "isActive"
    }

    public init(id: String, name: String, trackCount: Int? = nil, isActive: Bool = false) {
        self.id = id
        self.name = name
        self.trackCount = trackCount
        self.isActive = isActive
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        trackCount = try c.decodeIfPresent(Int.self, forKey: .trackCount)
            ?? c.decodeIfPresent(Int.self, forKey: .trackCountCamel)
        isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive)
            ?? c.decodeIfPresent(Bool.self, forKey: .isActiveCamel)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encodeIfPresent(trackCount, forKey: .trackCount)
        if isActive {
            try c.encode(isActive, forKey: .isActive)
        }
    }
}

/// One audio output destination rendered in the inline output & volume drawer.
public struct ExtensionSDUIMediaOutputDevice: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let icon: String
    public let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case icon
        case isActive = "is_active"
        case isActiveCamel = "isActive"
    }

    public init(id: String, name: String, icon: String = "hifispeaker.fill", isActive: Bool = false) {
        self.id = id
        self.name = name
        self.icon = icon
        self.isActive = isActive
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? "hifispeaker.fill"
        isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive)
            ?? c.decodeIfPresent(Bool.self, forKey: .isActiveCamel)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(icon, forKey: .icon)
        if isActive {
            try c.encode(isActive, forKey: .isActive)
        }
    }
}

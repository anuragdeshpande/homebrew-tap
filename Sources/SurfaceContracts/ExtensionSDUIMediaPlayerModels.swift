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

/// Payload for `ExtensionSDUINode.mediaPlayer` — renders a unified, native macOS/iPhone Now Playing
/// media player with constant controls, scrubbable timeline, shared Playing Next queue panel,
/// playlist picker, and audio output/volume controls.
public struct ExtensionSDUIMediaPlayerPayload: Codable, Equatable, Sendable {
    public let title: String
    public let artist: String
    public let album: String?
    public let sourceAppName: String?
    public let sourceBundleId: String?
    public let isPlaying: Bool
    public let isLiveStream: Bool
    public let duration: Double
    public let elapsedTime: Double
    public let elapsedTimestamp: Double?
    public let playbackRate: Double
    public let artworkBase64: String?
    public let artworkUrl: String?
    public let accentHex: String?
    public let isLiked: Bool
    public let supportsLike: Bool
    public let isDisliked: Bool
    public let supportsDislike: Bool
    public let isMuted: Bool
    public let supportsMute: Bool
    public let isShuffled: Bool
    public let supportsShuffle: Bool
    public let repeatMode: ExtensionSDUIMediaRepeatMode
    public let supportsRepeat: Bool
    public let supportsSeek: Bool
    public let supportsQueue: Bool
    public let isQueueOpen: Bool
    public let queueItems: [ExtensionSDUIMediaQueueItem]
    public let supportsPlaylists: Bool
    public let isPlaylistsOpen: Bool
    public let playlists: [ExtensionSDUIMediaPlaylistItem]
    public let audioOutputs: [ExtensionSDUIMediaOutputDevice]
    public let volume: Double?
    public let supportsVolume: Bool
    public let compactMode: Bool
    public let actionPrefix: String

    enum CodingKeys: String, CodingKey {
        case title, artist, album, duration, volume
        case sourceAppName = "source_app_name"
        case sourceAppNameCamel = "sourceAppName"
        case sourceBundleId = "source_bundle_id"
        case sourceBundleIdCamel = "sourceBundleId"
        case isPlaying = "is_playing"
        case isPlayingCamel = "isPlaying"
        case isLiveStream = "is_live_stream"
        case isLiveStreamCamel = "isLiveStream"
        case elapsedTime = "elapsed_time"
        case elapsedTimeCamel = "elapsedTime"
        case elapsedTimestamp = "elapsed_timestamp"
        case elapsedTimestampCamel = "elapsedTimestamp"
        case playbackRate = "playback_rate"
        case playbackRateCamel = "playbackRate"
        case artworkBase64 = "artwork_base64"
        case artworkBase64Camel = "artworkBase64"
        case artworkUrl = "artwork_url"
        case artworkUrlCamel = "artworkUrl"
        case accentHex = "accent_hex"
        case accentHexCamel = "accentHex"
        case isLiked = "is_liked"
        case isLikedCamel = "isLiked"
        case supportsLike = "supports_like"
        case supportsLikeCamel = "supportsLike"
        case isDisliked = "is_disliked"
        case isDislikedCamel = "isDisliked"
        case supportsDislike = "supports_dislike"
        case supportsDislikeCamel = "supportsDislike"
        case isMuted = "is_muted"
        case isMutedCamel = "isMuted"
        case supportsMute = "supports_mute"
        case supportsMuteCamel = "supportsMute"
        case isShuffled = "is_shuffled"
        case isShuffledCamel = "isShuffled"
        case supportsShuffle = "supports_shuffle"
        case supportsShuffleCamel = "supportsShuffle"
        case repeatMode = "repeat_mode"
        case repeatModeCamel = "repeatMode"
        case supportsRepeat = "supports_repeat"
        case supportsRepeatCamel = "supportsRepeat"
        case supportsSeek = "supports_seek"
        case supportsSeekCamel = "supportsSeek"
        case supportsQueue = "supports_queue"
        case supportsQueueCamel = "supportsQueue"
        case isQueueOpen = "is_queue_open"
        case isQueueOpenCamel = "isQueueOpen"
        case queueItems = "queue_items"
        case queueItemsCamel = "queueItems"
        case supportsPlaylists = "supports_playlists"
        case supportsPlaylistsCamel = "supportsPlaylists"
        case isPlaylistsOpen = "is_playlists_open"
        case isPlaylistsOpenCamel = "isPlaylistsOpen"
        case playlists
        case audioOutputs = "audio_outputs"
        case audioOutputsCamel = "audioOutputs"
        case supportsVolume = "supports_volume"
        case supportsVolumeCamel = "supportsVolume"
        case compactMode = "compact_mode"
        case compactModeCamel = "compactMode"
        case actionPrefix = "action_prefix"
        case actionPrefixCamel = "actionPrefix"
    }

    public init(
        title: String,
        artist: String = "",
        album: String? = nil,
        sourceAppName: String? = nil,
        sourceBundleId: String? = nil,
        isPlaying: Bool = false,
        isLiveStream: Bool = false,
        duration: Double = 0,
        elapsedTime: Double = 0,
        elapsedTimestamp: Double? = nil,
        playbackRate: Double = 1.0,
        artworkBase64: String? = nil,
        artworkUrl: String? = nil,
        accentHex: String? = nil,
        isLiked: Bool = false,
        supportsLike: Bool = false,
        isDisliked: Bool = false,
        supportsDislike: Bool = false,
        isMuted: Bool = false,
        supportsMute: Bool = false,
        isShuffled: Bool = false,
        supportsShuffle: Bool = false,
        repeatMode: ExtensionSDUIMediaRepeatMode = .off,
        supportsRepeat: Bool = false,
        supportsSeek: Bool = true,
        supportsQueue: Bool = false,
        isQueueOpen: Bool = false,
        queueItems: [ExtensionSDUIMediaQueueItem] = [],
        supportsPlaylists: Bool = false,
        isPlaylistsOpen: Bool = false,
        playlists: [ExtensionSDUIMediaPlaylistItem] = [],
        audioOutputs: [ExtensionSDUIMediaOutputDevice] = [],
        volume: Double? = nil,
        supportsVolume: Bool = false,
        compactMode: Bool = false,
        actionPrefix: String = "media"
    ) {
        self.title = title
        self.artist = artist
        self.album = album
        self.sourceAppName = sourceAppName
        self.sourceBundleId = sourceBundleId
        self.isPlaying = isPlaying
        self.isLiveStream = isLiveStream
        self.duration = duration.isFinite && duration > 0 ? duration : 0
        self.elapsedTime = elapsedTime.isFinite && elapsedTime >= 0 ? elapsedTime : 0
        self.elapsedTimestamp = elapsedTimestamp
        self.playbackRate = playbackRate
        self.artworkBase64 = artworkBase64
        self.artworkUrl = artworkUrl
        self.accentHex = accentHex
        self.isLiked = isLiked
        self.supportsLike = supportsLike
        self.isDisliked = isDisliked
        self.supportsDislike = supportsDislike
        self.isMuted = isMuted
        self.supportsMute = supportsMute
        self.isShuffled = isShuffled
        self.supportsShuffle = supportsShuffle
        self.repeatMode = repeatMode
        self.supportsRepeat = supportsRepeat
        self.supportsSeek = supportsSeek
        self.supportsQueue = supportsQueue
        self.isQueueOpen = isQueueOpen
        self.queueItems = queueItems
        self.supportsPlaylists = supportsPlaylists
        self.isPlaylistsOpen = isPlaylistsOpen
        self.playlists = playlists
        self.audioOutputs = audioOutputs
        self.volume = volume
        self.supportsVolume = supportsVolume
        self.compactMode = compactMode
        self.actionPrefix = actionPrefix
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        artist = try c.decodeIfPresent(String.self, forKey: .artist) ?? ""
        album = try c.decodeIfPresent(String.self, forKey: .album)
        sourceAppName = try c.decodeIfPresent(String.self, forKey: .sourceAppName)
            ?? c.decodeIfPresent(String.self, forKey: .sourceAppNameCamel)
        sourceBundleId = try c.decodeIfPresent(String.self, forKey: .sourceBundleId)
            ?? c.decodeIfPresent(String.self, forKey: .sourceBundleIdCamel)
        isPlaying = try c.decodeIfPresent(Bool.self, forKey: .isPlaying)
            ?? c.decodeIfPresent(Bool.self, forKey: .isPlayingCamel)
            ?? false
        isLiveStream = try c.decodeIfPresent(Bool.self, forKey: .isLiveStream)
            ?? c.decodeIfPresent(Bool.self, forKey: .isLiveStreamCamel)
            ?? false
        duration = max(0, try c.decodeIfPresent(Double.self, forKey: .duration) ?? 0)
        elapsedTime = max(0, try c.decodeIfPresent(Double.self, forKey: .elapsedTime)
            ?? c.decodeIfPresent(Double.self, forKey: .elapsedTimeCamel)
            ?? 0)
        elapsedTimestamp = try c.decodeIfPresent(Double.self, forKey: .elapsedTimestamp)
            ?? c.decodeIfPresent(Double.self, forKey: .elapsedTimestampCamel)
        playbackRate = try c.decodeIfPresent(Double.self, forKey: .playbackRate)
            ?? c.decodeIfPresent(Double.self, forKey: .playbackRateCamel)
            ?? (isPlaying ? 1.0 : 0.0)
        artworkBase64 = try c.decodeIfPresent(String.self, forKey: .artworkBase64)
            ?? c.decodeIfPresent(String.self, forKey: .artworkBase64Camel)
        artworkUrl = try c.decodeIfPresent(String.self, forKey: .artworkUrl)
            ?? c.decodeIfPresent(String.self, forKey: .artworkUrlCamel)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex)
            ?? c.decodeIfPresent(String.self, forKey: .accentHexCamel)
        isLiked = try c.decodeIfPresent(Bool.self, forKey: .isLiked)
            ?? c.decodeIfPresent(Bool.self, forKey: .isLikedCamel)
            ?? false
        supportsLike = try c.decodeIfPresent(Bool.self, forKey: .supportsLike)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsLikeCamel)
            ?? false
        isDisliked = try c.decodeIfPresent(Bool.self, forKey: .isDisliked)
            ?? c.decodeIfPresent(Bool.self, forKey: .isDislikedCamel)
            ?? false
        supportsDislike = try c.decodeIfPresent(Bool.self, forKey: .supportsDislike)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsDislikeCamel)
            ?? false
        isMuted = try c.decodeIfPresent(Bool.self, forKey: .isMuted)
            ?? c.decodeIfPresent(Bool.self, forKey: .isMutedCamel)
            ?? false
        supportsMute = try c.decodeIfPresent(Bool.self, forKey: .supportsMute)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsMuteCamel)
            ?? false
        isShuffled = try c.decodeIfPresent(Bool.self, forKey: .isShuffled)
            ?? c.decodeIfPresent(Bool.self, forKey: .isShuffledCamel)
            ?? false
        supportsShuffle = try c.decodeIfPresent(Bool.self, forKey: .supportsShuffle)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsShuffleCamel)
            ?? false
        let rawRepeat = try c.decodeIfPresent(String.self, forKey: .repeatMode)
            ?? c.decodeIfPresent(String.self, forKey: .repeatModeCamel)
            ?? "off"
        repeatMode = ExtensionSDUIMediaRepeatMode(rawValue: rawRepeat.lowercased()) ?? .off
        supportsRepeat = try c.decodeIfPresent(Bool.self, forKey: .supportsRepeat)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsRepeatCamel)
            ?? false
        supportsSeek = try c.decodeIfPresent(Bool.self, forKey: .supportsSeek)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsSeekCamel)
            ?? true
        supportsQueue = try c.decodeIfPresent(Bool.self, forKey: .supportsQueue)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsQueueCamel)
            ?? false
        isQueueOpen = try c.decodeIfPresent(Bool.self, forKey: .isQueueOpen)
            ?? c.decodeIfPresent(Bool.self, forKey: .isQueueOpenCamel)
            ?? false
        queueItems = try c.decodeIfPresent([ExtensionSDUIMediaQueueItem].self, forKey: .queueItems)
            ?? c.decodeIfPresent([ExtensionSDUIMediaQueueItem].self, forKey: .queueItemsCamel)
            ?? []
        supportsPlaylists = try c.decodeIfPresent(Bool.self, forKey: .supportsPlaylists)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsPlaylistsCamel)
            ?? false
        isPlaylistsOpen = try c.decodeIfPresent(Bool.self, forKey: .isPlaylistsOpen)
            ?? c.decodeIfPresent(Bool.self, forKey: .isPlaylistsOpenCamel)
            ?? false
        playlists = try c.decodeIfPresent([ExtensionSDUIMediaPlaylistItem].self, forKey: .playlists) ?? []
        audioOutputs = try c.decodeIfPresent([ExtensionSDUIMediaOutputDevice].self, forKey: .audioOutputs)
            ?? c.decodeIfPresent([ExtensionSDUIMediaOutputDevice].self, forKey: .audioOutputsCamel)
            ?? []
        volume = try c.decodeIfPresent(Double.self, forKey: .volume)
        supportsVolume = try c.decodeIfPresent(Bool.self, forKey: .supportsVolume)
            ?? c.decodeIfPresent(Bool.self, forKey: .supportsVolumeCamel)
            ?? false
        compactMode = try c.decodeIfPresent(Bool.self, forKey: .compactMode)
            ?? c.decodeIfPresent(Bool.self, forKey: .compactModeCamel)
            ?? false
        actionPrefix = try c.decodeIfPresent(String.self, forKey: .actionPrefix)
            ?? c.decodeIfPresent(String.self, forKey: .actionPrefixCamel)
            ?? "media"
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(title, forKey: .title)
        try c.encode(artist, forKey: .artist)
        try c.encodeIfPresent(album, forKey: .album)
        try c.encodeIfPresent(sourceAppName, forKey: .sourceAppName)
        try c.encodeIfPresent(sourceBundleId, forKey: .sourceBundleId)
        try c.encode(isPlaying, forKey: .isPlaying)
        try c.encode(isLiveStream, forKey: .isLiveStream)
        try c.encode(duration, forKey: .duration)
        try c.encode(elapsedTime, forKey: .elapsedTime)
        try c.encodeIfPresent(elapsedTimestamp, forKey: .elapsedTimestamp)
        try c.encode(playbackRate, forKey: .playbackRate)
        try c.encodeIfPresent(artworkBase64, forKey: .artworkBase64)
        try c.encodeIfPresent(artworkUrl, forKey: .artworkUrl)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        try c.encode(isLiked, forKey: .isLiked)
        try c.encode(supportsLike, forKey: .supportsLike)
        if isDisliked { try c.encode(isDisliked, forKey: .isDisliked) }
        if supportsDislike { try c.encode(supportsDislike, forKey: .supportsDislike) }
        if isMuted { try c.encode(isMuted, forKey: .isMuted) }
        if supportsMute { try c.encode(supportsMute, forKey: .supportsMute) }
        try c.encode(isShuffled, forKey: .isShuffled)
        try c.encode(supportsShuffle, forKey: .supportsShuffle)
        try c.encode(repeatMode.rawValue, forKey: .repeatMode)
        try c.encode(supportsRepeat, forKey: .supportsRepeat)
        try c.encode(supportsSeek, forKey: .supportsSeek)
        try c.encode(supportsQueue, forKey: .supportsQueue)
        try c.encode(isQueueOpen, forKey: .isQueueOpen)
        try c.encode(queueItems, forKey: .queueItems)
        try c.encode(supportsPlaylists, forKey: .supportsPlaylists)
        try c.encode(isPlaylistsOpen, forKey: .isPlaylistsOpen)
        try c.encode(playlists, forKey: .playlists)
        try c.encode(audioOutputs, forKey: .audioOutputs)
        try c.encodeIfPresent(volume, forKey: .volume)
        try c.encode(supportsVolume, forKey: .supportsVolume)
        try c.encode(compactMode, forKey: .compactMode)
        try c.encode(actionPrefix, forKey: .actionPrefix)
    }

    public var subtitleText: String {
        if !artist.isEmpty, let album, !album.isEmpty, album.caseInsensitiveCompare(artist) != .orderedSame {
            return "\(artist) — \(album)"
        }
        if !artist.isEmpty { return artist }
        if let sourceAppName, !sourceAppName.isEmpty { return sourceAppName }
        return album ?? ""
    }

    public func estimatedElapsedTime(at date: Date = Date()) -> Double {
        guard !isLiveStream else { return elapsedTime }
        guard isPlaying else {
            return duration > 0 ? min(duration, max(0, elapsedTime)) : max(0, elapsedTime)
        }
        let rate = playbackRate > 0 ? playbackRate : 1.0
        let delta: Double
        if let elapsedTimestamp {
            delta = max(0, date.timeIntervalSince1970 - elapsedTimestamp)
        } else {
            delta = 0
        }
        let projected = elapsedTime + delta * rate
        return duration > 0 ? min(duration, max(0, projected)) : max(0, projected)
    }

    public func progress(at date: Date = Date()) -> Double {
        guard !isLiveStream, duration > 0 else { return 0 }
        return min(1.0, max(0.0, estimatedElapsedTime(at: date) / duration))
    }
}

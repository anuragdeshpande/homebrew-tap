import Foundation

/// Source classification for an Archipelago Icon Library pack.
public enum IconSourceKind: String, Codable, Equatable, Sendable {
    case sfSymbol = "sf_symbol"
    case nucleoFree = "nucleo_free"
    case nucleoLicensed = "nucleo_licensed"
    case publicPack = "public_pack"
    case customUpload = "custom_upload"
}

/// Metadata describing an available, installed, or custom-imported icon pack.
public struct IconPackInfo: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let sourceKind: IconSourceKind
    public let license: String
    public let attributionURL: String?
    public let installed: Bool
    public let iconCount: Int
    public let requiresLicenseKey: Bool
    public let hasLicenseKeyConfigured: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, description, license, installed
        case sourceKind = "source_kind"
        case attributionURL = "attribution_url"
        case iconCount = "icon_count"
        case requiresLicenseKey = "requires_license_key"
        case hasLicenseKeyConfigured = "has_license_key_configured"
    }

    public init(
        id: String,
        name: String,
        description: String,
        sourceKind: IconSourceKind,
        license: String,
        attributionURL: String? = nil,
        installed: Bool,
        iconCount: Int,
        requiresLicenseKey: Bool = false,
        hasLicenseKeyConfigured: Bool = false
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.sourceKind = sourceKind
        self.license = license
        self.attributionURL = attributionURL
        self.installed = installed
        self.iconCount = iconCount
        self.requiresLicenseKey = requiresLicenseKey
        self.hasLicenseKeyConfigured = hasLicenseKeyConfigured
    }
}

/// Single searchable icon entry across SF Symbols, Nucleo, public packs, and custom uploads.
public struct IconSearchResult: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let iconRef: String
    public let name: String
    public let packId: String
    public let packName: String
    public let sourceKind: IconSourceKind
    public let style: String?
    public let tags: [String]
    public let filePath: String?

    enum CodingKeys: String, CodingKey {
        case id, name, style, tags
        case iconRef = "icon_ref"
        case packId = "pack_id"
        case packName = "pack_name"
        case sourceKind = "source_kind"
        case filePath = "file_path"
    }

    public init(
        iconRef: String,
        name: String,
        packId: String,
        packName: String,
        sourceKind: IconSourceKind,
        style: String? = nil,
        tags: [String] = [],
        filePath: String? = nil
    ) {
        self.id = iconRef
        self.iconRef = iconRef
        self.name = name
        self.packId = packId
        self.packName = packName
        self.sourceKind = sourceKind
        self.style = style
        self.tags = tags
        self.filePath = filePath
    }
}

/// Extension -> host request to rasterize icon references into RGB24 LCD tiles.
public struct IconTileRenderItem: Codable, Equatable, Sendable {
    public let iconRef: String
    public let label: String?
    public let accentHex: String?
    public let isActive: Bool

    enum CodingKeys: String, CodingKey {
        case label
        case iconRef = "icon_ref", camelIconRef = "iconRef"
        case accentHex = "accent_hex", camelAccentHex = "accentHex"
        case isActive = "is_active", camelIsActive = "isActive"
    }

    public init(iconRef: String, label: String? = nil, accentHex: String? = nil, isActive: Bool = false) {
        self.iconRef = iconRef
        self.label = label
        self.accentHex = accentHex
        self.isActive = isActive
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        iconRef = try c.decodeIfPresent(String.self, forKey: .iconRef) ?? c.decode(String.self, forKey: .camelIconRef)
        label = try c.decodeIfPresent(String.self, forKey: .label)
        accentHex = try c.decodeIfPresent(String.self, forKey: .accentHex) ?? c.decodeIfPresent(String.self, forKey: .camelAccentHex)
        isActive = try c.decodeIfPresent(Bool.self, forKey: .isActive) ?? c.decodeIfPresent(Bool.self, forKey: .camelIsActive) ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(iconRef, forKey: .iconRef)
        try c.encodeIfPresent(label, forKey: .label)
        try c.encodeIfPresent(accentHex, forKey: .accentHex)
        if isActive { try c.encode(isActive, forKey: .isActive) }
    }
}

/// Rendered 72x72 RGB24 tile sent back to extensions for LCD hardware rendering.
public struct IconTileRenderResult: Codable, Equatable, Sendable {
    public let iconRef: String
    public let sizePx: Int
    public let rgbB64: String

    enum CodingKeys: String, CodingKey {
        case iconRef = "icon_ref"
        case sizePx = "size_px"
        case rgbB64 = "rgb_b64"
    }

    public init(iconRef: String, sizePx: Int, rgbB64: String) {
        self.iconRef = iconRef
        self.sizePx = sizePx
        self.rgbB64 = rgbB64
    }
}

import Foundation

/// Distinguishes out-of-process Archipelago extensions from approved standalone OS applications.
public enum StorePackageKind: String, Codable, Equatable, Sendable, CaseIterable {
    case `extension`
    case standaloneApp
}

/// Native installer / archive format for standalone approved applications.
public enum StandaloneArtifactFormat: String, Codable, Equatable, Sendable, CaseIterable {
    case dmg
    case appZip
    case appTarGz
    case pkg
    case msi
    case nsisExe
    case msix
    case portableZip
}

/// Destination scope for standalone application installation.
public enum StandaloneInstallScope: String, Codable, Equatable, Sendable, CaseIterable {
    case applications
    case userApplications
}

/// Installation and verification descriptor for `.standaloneApp` Store listings.
public struct StandaloneAppDescriptor: Codable, Equatable, Sendable {
    public let bundleId: String
    public let appBundleName: String
    public let windowsExecutableName: String?
    public let windowsInstallId: String?
    public let artifactFormat: StandaloneArtifactFormat
    public let installScope: StandaloneInstallScope
    public let launchURIScheme: String?
    public let codeSignTeamId: String?
    public let sourceCodeURL: String?
    public let archipelagoEnhancements: [String]

    public init(
        bundleId: String,
        appBundleName: String,
        windowsExecutableName: String? = nil,
        windowsInstallId: String? = nil,
        artifactFormat: StandaloneArtifactFormat = .dmg,
        installScope: StandaloneInstallScope = .applications,
        launchURIScheme: String? = nil,
        codeSignTeamId: String? = nil,
        sourceCodeURL: String? = nil,
        archipelagoEnhancements: [String] = []
    ) {
        self.bundleId = bundleId
        self.appBundleName = appBundleName
        self.windowsExecutableName = windowsExecutableName
        self.windowsInstallId = windowsInstallId
        self.artifactFormat = artifactFormat
        self.installScope = installScope
        self.launchURIScheme = launchURIScheme
        self.codeSignTeamId = codeSignTeamId
        self.sourceCodeURL = sourceCodeURL
        self.archipelagoEnhancements = archipelagoEnhancements
    }

    enum CodingKeys: String, CodingKey {
        case bundleId
        case appBundleName
        case windowsExecutableName
        case windowsInstallId
        case artifactFormat
        case installScope
        case launchURIScheme = "launchUriScheme"
        case codeSignTeamId
        case sourceCodeURL = "sourceCodeUrl"
        case archipelagoEnhancements
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        bundleId = try c.decode(String.self, forKey: .bundleId)
        appBundleName = try c.decode(String.self, forKey: .appBundleName)
        windowsExecutableName = try c.decodeIfPresent(String.self, forKey: .windowsExecutableName)
        windowsInstallId = try c.decodeIfPresent(String.self, forKey: .windowsInstallId)
        artifactFormat = try c.decodeIfPresent(StandaloneArtifactFormat.self, forKey: .artifactFormat) ?? .dmg
        installScope = try c.decodeIfPresent(StandaloneInstallScope.self, forKey: .installScope) ?? .applications
        launchURIScheme = try c.decodeIfPresent(String.self, forKey: .launchURIScheme)
        codeSignTeamId = try c.decodeIfPresent(String.self, forKey: .codeSignTeamId)
        sourceCodeURL = try c.decodeIfPresent(String.self, forKey: .sourceCodeURL)
        archipelagoEnhancements = try c.decodeIfPresent([String].self, forKey: .archipelagoEnhancements) ?? []
    }

    public var hasValidAppBundleName: Bool {
        let trimmed = appBundleName.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty
            && trimmed.hasSuffix(".app")
            && !trimmed.contains("/")
            && !trimmed.contains("\\")
            && !trimmed.contains("..")
    }

    public static func isCopyleftSPDX(_ spdx: String) -> Bool {
        let upper = spdx.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        return upper.hasPrefix("GPL") || upper.hasPrefix("AGPL") || upper.hasPrefix("LGPL")
    }

    public func isValid(forLicenseSPDX licenseSPDX: String) -> Bool {
        guard !bundleId.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              hasValidAppBundleName else {
            return false
        }
        if Self.isCopyleftSPDX(licenseSPDX) {
            guard let raw = sourceCodeURL?.trimmingCharacters(in: .whitespacesAndNewlines),
                  let url = URL(string: raw),
                  url.scheme?.lowercased() == "https" else {
                return false
            }
        }
        return true
    }
}

/// Full curated Storefront listing paired with its signed `CatalogEntrySchema` trust record.
public struct StoreCuratedExtensionEntry: Codable, Equatable, Sendable {
    #if os(macOS)
    public static let currentPlatformKey = "macos-universal"
    #elseif os(Windows)
    public static let currentPlatformKey = "windows-x64"
    #else
    public static let currentPlatformKey = "linux-x64"
    #endif

    public let id: String
    public let name: String
    public let subtitle: String
    public let description: String
    public let developer: String
    public let category: String
    public let licenseSPDX: String
    public let pricingTier: StorePricingTier
    public let platforms: [String]
    public let supportedSurfaces: [String]
    public let sizeBytes: UInt64
    public let artifactURL: String
    public let platformArtifacts: [String: StorePlatformArtifact]
    public let dependencies: [ArtifactDependency]
    public let catalogEntry: CatalogEntrySchema
    public let usageFacts: StoreCuratedUsageFacts
    public let privacyAndAttributions: StoreCuratedPrivacyAndAttributions
    public let versionHistory: [StoreCuratedVersionEntry]
    public let previewScenes: [StoreCuratedPreviewScene]
    public let packageKind: StorePackageKind
    public let standaloneApp: StandaloneAppDescriptor?
    public let bundledExtensions: [String]

    enum CodingKeys: String, CodingKey {
        case id
        case name
        case subtitle
        case description
        case developer
        case category
        case licenseSPDX
        case pricingTier
        case platforms
        case supportedSurfaces
        case sizeBytes
        case artifactURL
        case platformArtifacts
        case dependencies
        case catalogEntry
        case usageFacts
        case privacyAndAttributions
        case versionHistory
        case previewScenes
        case packageKind
        case standaloneApp
        case bundledExtensions
    }

    public init(
        id: String,
        name: String,
        subtitle: String,
        description: String,
        developer: String,
        category: String,
        licenseSPDX: String,
        pricingTier: StorePricingTier = .free,
        platforms: [String] = ["macOS 26+ (Win/Linux planned)"],
        supportedSurfaces: [String] = ["Notch", "Island", "Pill"],
        sizeBytes: UInt64,
        artifactURL: String,
        platformArtifacts: [String: StorePlatformArtifact] = [:],
        dependencies: [ArtifactDependency] = [],
        catalogEntry: CatalogEntrySchema,
        usageFacts: StoreCuratedUsageFacts,
        privacyAndAttributions: StoreCuratedPrivacyAndAttributions,
        versionHistory: [StoreCuratedVersionEntry] = [],
        previewScenes: [StoreCuratedPreviewScene] = [],
        packageKind: StorePackageKind = .extension,
        standaloneApp: StandaloneAppDescriptor? = nil,
        bundledExtensions: [String] = []
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.description = description
        self.developer = developer
        self.category = category
        self.licenseSPDX = licenseSPDX
        self.pricingTier = pricingTier
        self.platforms = platforms
        self.supportedSurfaces = supportedSurfaces
        self.sizeBytes = sizeBytes
        self.artifactURL = artifactURL
        self.platformArtifacts = platformArtifacts
        self.dependencies = dependencies
        self.catalogEntry = catalogEntry
        self.usageFacts = usageFacts
        self.privacyAndAttributions = privacyAndAttributions
        self.versionHistory = versionHistory
        self.previewScenes = previewScenes
        self.packageKind = packageKind
        self.standaloneApp = standaloneApp
        self.bundledExtensions = bundledExtensions
    }

    public static func isValidExtensionID(_ id: String) -> Bool {
        let pattern = "^[a-z0-9]+(\\.[a-z0-9-]+)+$"
        return id.range(of: pattern, options: .regularExpression) != nil
    }

    public var isValid: Bool {
        guard Self.isValidExtensionID(id), !name.isEmpty, !licenseSPDX.isEmpty, !artifactURL.isEmpty, catalogEntry.isValid else {
            return false
        }
        if packageKind == .standaloneApp {
            return standaloneApp?.isValid(forLicenseSPDX: licenseSPDX) ?? false
        }
        return true
    }

    /// Resolves the artifact descriptor for `platformKey`, falling back to legacy single-platform fields.
    public func resolvedArtifact(for platformKey: String = StoreCuratedExtensionEntry.currentPlatformKey) -> StorePlatformArtifact {
        if let specific = platformArtifacts[platformKey] {
            return specific
        }
        return StorePlatformArtifact(
            url: artifactURL,
            sizeBytes: sizeBytes,
            sha256: catalogEntry.artifactSHA256
        )
    }

    /// Indicates whether this listing declares a compatible artifact for `platformKey` (or uses legacy single-platform fields).
    public func supportsPlatform(_ platformKey: String = StoreCuratedExtensionEntry.currentPlatformKey) -> Bool {
        if platformArtifacts.isEmpty {
            return true
        }
        return platformArtifacts[platformKey] != nil
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        subtitle = try container.decode(String.self, forKey: .subtitle)
        description = try container.decode(String.self, forKey: .description)
        developer = try container.decode(String.self, forKey: .developer)
        category = try container.decode(String.self, forKey: .category)
        licenseSPDX = try container.decode(String.self, forKey: .licenseSPDX)
        pricingTier = try container.decodeIfPresent(StorePricingTier.self, forKey: .pricingTier) ?? .free
        platforms = try container.decodeIfPresent([String].self, forKey: .platforms) ?? ["macOS 26+ (Win/Linux planned)"]
        supportedSurfaces = try container.decodeIfPresent([String].self, forKey: .supportedSurfaces) ?? ["Notch", "Island", "Pill"]
        sizeBytes = try container.decode(UInt64.self, forKey: .sizeBytes)
        artifactURL = try container.decode(String.self, forKey: .artifactURL)
        platformArtifacts = try container.decodeIfPresent([String: StorePlatformArtifact].self, forKey: .platformArtifacts) ?? [:]
        dependencies = try container.decodeIfPresent([ArtifactDependency].self, forKey: .dependencies) ?? []
        catalogEntry = try container.decode(CatalogEntrySchema.self, forKey: .catalogEntry)
        usageFacts = try container.decode(StoreCuratedUsageFacts.self, forKey: .usageFacts)
        privacyAndAttributions = try container.decode(StoreCuratedPrivacyAndAttributions.self, forKey: .privacyAndAttributions)
        versionHistory = try container.decodeIfPresent([StoreCuratedVersionEntry].self, forKey: .versionHistory) ?? []
        previewScenes = try container.decodeIfPresent([StoreCuratedPreviewScene].self, forKey: .previewScenes) ?? []
        packageKind = try container.decodeIfPresent(StorePackageKind.self, forKey: .packageKind) ?? .extension
        standaloneApp = try container.decodeIfPresent(StandaloneAppDescriptor.self, forKey: .standaloneApp)
        bundledExtensions = try container.decodeIfPresent([String].self, forKey: .bundledExtensions) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(subtitle, forKey: .subtitle)
        try c.encode(description, forKey: .description)
        try c.encode(developer, forKey: .developer)
        try c.encode(category, forKey: .category)
        try c.encode(licenseSPDX, forKey: .licenseSPDX)
        try c.encode(pricingTier, forKey: .pricingTier)
        try c.encode(platforms, forKey: .platforms)
        try c.encode(supportedSurfaces, forKey: .supportedSurfaces)
        try c.encode(sizeBytes, forKey: .sizeBytes)
        try c.encode(artifactURL, forKey: .artifactURL)
        try c.encode(platformArtifacts, forKey: .platformArtifacts)
        try c.encode(dependencies, forKey: .dependencies)
        try c.encode(catalogEntry, forKey: .catalogEntry)
        try c.encode(usageFacts, forKey: .usageFacts)
        try c.encode(privacyAndAttributions, forKey: .privacyAndAttributions)
        try c.encode(versionHistory, forKey: .versionHistory)
        try c.encode(previewScenes, forKey: .previewScenes)
        try c.encode(packageKind, forKey: .packageKind)
        try c.encodeIfPresent(standaloneApp, forKey: .standaloneApp)
        if !bundledExtensions.isEmpty {
            try c.encode(bundledExtensions, forKey: .bundledExtensions)
        }
    }

    /// Backfills newer PreviewKit v2 `surfaceKind`, `widgetKey`, and companion `dockWidget` scenes
    /// when loading an older remote `store-index.json` that predates those schema fields.
    public func enrichedWithPreviewMetadata(from seed: StoreCuratedExtensionEntry?) -> StoreCuratedExtensionEntry {
        guard let seed else { return self }
        let seedById = Dictionary(uniqueKeysWithValues: seed.previewScenes.map { ($0.id, $0) })
        var mergedScenes: [StoreCuratedPreviewScene] = previewScenes.map { scene in
            guard let seedScene = seedById[scene.id] else { return scene }
            let resolvedKind = (scene.surfaceKind == .notification && seedScene.surfaceKind != .notification)
                ? seedScene.surfaceKind
                : scene.surfaceKind
            let resolvedWidget = scene.widgetKey ?? seedScene.widgetKey
            let resolvedStyle = scene.surfaceStyleOverride ?? seedScene.surfaceStyleOverride
            guard resolvedKind != scene.surfaceKind || resolvedWidget != scene.widgetKey || resolvedStyle != scene.surfaceStyleOverride else {
                return scene
            }
            return StoreCuratedPreviewScene(
                id: scene.id,
                title: scene.title,
                subtitle: scene.subtitle,
                leadingIcon: scene.leadingIcon,
                leadingText: scene.leadingText,
                trailingText: scene.trailingText,
                trailingIcon: scene.trailingIcon,
                hoverDetailValue: scene.hoverDetailValue,
                sliderProgress: scene.sliderProgress,
                customMediaURL: scene.customMediaURL,
                isVideo: scene.isVideo,
                surfaceKind: resolvedKind,
                widgetKey: resolvedWidget,
                surfaceStyleOverride: resolvedStyle
            )
        }
        let existingIds = Set(mergedScenes.map(\.id))
        for seedScene in seed.previewScenes where !existingIds.contains(seedScene.id) {
            mergedScenes.append(seedScene)
        }
        guard mergedScenes != previewScenes else { return self }
        return StoreCuratedExtensionEntry(
            id: id,
            name: name,
            subtitle: subtitle,
            description: description,
            developer: developer,
            category: category,
            licenseSPDX: licenseSPDX,
            pricingTier: pricingTier,
            platforms: platforms,
            supportedSurfaces: supportedSurfaces,
            sizeBytes: sizeBytes,
            artifactURL: artifactURL,
            platformArtifacts: platformArtifacts,
            dependencies: dependencies,
            catalogEntry: catalogEntry,
            usageFacts: usageFacts,
            privacyAndAttributions: privacyAndAttributions,
            versionHistory: versionHistory,
            previewScenes: mergedScenes,
            packageKind: packageKind,
            standaloneApp: standaloneApp,
            bundledExtensions: bundledExtensions
        )
    }
}

/// Versioned, signed remote curated index document consumed by `StoreCatalogService`.
public struct StoreCuratedIndexDocument: Codable, Equatable, Sendable {
    public static let currentSchemaVersion = 1

    public let schemaVersion: Int
    public let revision: UInt64
    public let channel: CatalogChannel
    public let signerKeyID: String
    public let anchorID: String
    public let entries: [StoreCuratedExtensionEntry]
    public let revocations: RevocationBundle?
    public let signature: Data

    public init(
        schemaVersion: Int = StoreCuratedIndexDocument.currentSchemaVersion,
        revision: UInt64,
        channel: CatalogChannel = .stable,
        signerKeyID: String,
        anchorID: String,
        entries: [StoreCuratedExtensionEntry],
        revocations: RevocationBundle? = nil,
        signature: Data
    ) {
        self.schemaVersion = schemaVersion
        self.revision = revision
        self.channel = channel
        self.signerKeyID = signerKeyID
        self.anchorID = anchorID
        self.entries = entries
        self.revocations = revocations
        self.signature = signature
    }

    public static func canonicalJSONBytes(fromRawData data: Data) throws -> Data {
        guard var object = try JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw DecodingError.dataCorrupted(
                .init(codingPath: [], debugDescription: "Store index root must be a JSON object")
            )
        }
        object.removeValue(forKey: "signature")
        return try JSONSerialization.data(
            withJSONObject: object,
            options: [.sortedKeys, .withoutEscapingSlashes]
        )
    }

    public func canonicalBytes() throws -> Data {
        try ArtifactTrustCanonical.encode(
            StoreCuratedIndexDocument(
                schemaVersion: schemaVersion,
                revision: revision,
                channel: channel,
                signerKeyID: signerKeyID,
                anchorID: anchorID,
                entries: entries.sorted { $0.id < $1.id },
                revocations: revocations,
                signature: Data()
            )
        )
    }

    public func verifySignature(
        rawJSONData: Data? = nil,
        using trustAnchors: [OperatorTrustAnchor],
        verifyCMS: ArtifactVerifier.CMSVerifier
    ) -> Bool {
        guard let anchor = trustAnchors.first(where: {
            $0.identifier == anchorID && $0.enabled && $0.isValid
        }) else {
            return false
        }
        if let rawJSONData,
           let rawCanonical = try? Self.canonicalJSONBytes(fromRawData: rawJSONData),
           verifyCMS(signature, rawCanonical, anchor, signerKeyID) {
            return true
        }
        guard let payload = try? canonicalBytes() else {
            return false
        }
        return verifyCMS(signature, payload, anchor, signerKeyID)
    }
}

/// Persistent record of an extension or standalone app installed via the Storefront pipeline.
public struct StoreInstalledExtensionRecord: Codable, Equatable, Sendable {
    public let id: String
    public let version: String
    public let artifactSHA256: String
    public let installPath: String
    public let installedAt: Date
    public let verifiedDependencies: [ArtifactDependency]
    public let packageKind: StorePackageKind
    public let installedAppPath: String?
    public let bundleId: String?

    public init(
        id: String,
        version: String,
        artifactSHA256: String,
        installPath: String,
        installedAt: Date = Date(),
        verifiedDependencies: [ArtifactDependency] = [],
        packageKind: StorePackageKind = .extension,
        installedAppPath: String? = nil,
        bundleId: String? = nil
    ) {
        self.id = id
        self.version = version
        self.artifactSHA256 = artifactSHA256
        self.installPath = installPath
        self.installedAt = installedAt
        self.verifiedDependencies = verifiedDependencies
        self.packageKind = packageKind
        self.installedAppPath = installedAppPath
        self.bundleId = bundleId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        version = try c.decode(String.self, forKey: .version)
        artifactSHA256 = try c.decode(String.self, forKey: .artifactSHA256)
        installPath = try c.decode(String.self, forKey: .installPath)
        installedAt = try c.decode(Date.self, forKey: .installedAt)
        verifiedDependencies = try c.decodeIfPresent([ArtifactDependency].self, forKey: .verifiedDependencies) ?? []
        packageKind = try c.decodeIfPresent(StorePackageKind.self, forKey: .packageKind) ?? .extension
        installedAppPath = try c.decodeIfPresent(String.self, forKey: .installedAppPath)
        bundleId = try c.decodeIfPresent(String.self, forKey: .bundleId)
    }
}

/// Errors surfaced by `StoreCatalogService` during index refresh, verification, or install.
public enum StoreCatalogError: Error, Equatable, Sendable, LocalizedError {
    case unsupportedSchemaVersion(Int)
    case invalidIndexSignature
    case staleIndexRevision(current: UInt64, candidate: UInt64)
    case invalidExtensionEntry(String)
    case extensionNotFound(String)
    case proEntitlementRequired(String)
    case artifactRevoked(String)
    case artifactHashMismatch(expected: String, actual: String)
    case downloadFailed(String)
    case extractionFailed(String)

    public var errorDescription: String? {
        switch self {
        case .unsupportedSchemaVersion(let version):
            return "Unsupported curated index schema version \(version)."
        case .invalidIndexSignature:
            return "Curated index signature verification failed."
        case .staleIndexRevision(let current, let candidate):
            return "Stale curated index revision \(candidate) (current is \(current))."
        case .invalidExtensionEntry(let id):
            return "Invalid curated extension entry '\(id)'."
        case .extensionNotFound(let id):
            return "Extension '\(id)' was not found in the curated index."
        case .proEntitlementRequired(let id):
            return "Extension '\(id)' requires a Pro entitlement (not enabled in Phase 1)."
        case .artifactRevoked(let id):
            return "Extension '\(id)' is revoked and blocked from installation."
        case .artifactHashMismatch(let expected, let actual):
            return "Artifact SHA-256 mismatch (expected \(expected), got \(actual))."
        case .downloadFailed(let message):
            return "Artifact download failed: \(message)"
        case .extractionFailed(let message):
            return "Artifact extraction failed: \(message)"
        }
    }
}

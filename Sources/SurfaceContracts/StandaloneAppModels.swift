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

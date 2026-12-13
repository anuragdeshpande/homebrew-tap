import Foundation

/// Loads canonical JSON catalog fixtures bundled in `SurfaceContracts` (`Contracts/Fixtures`).
public enum CanonicalCatalogFixtures {
    /// Expected filename of the SwiftPM-generated `SurfaceContracts` resource bundle.
    public static let resourceBundleName = "ArchipelagoSurfacePrototype_SurfaceContracts.bundle"

    /// Resolves the `SurfaceContracts` resource bundle without triggering SwiftPM's
    /// `fatalError`-prone `Bundle.module` accessor inside packaged `.app` bundles.
    public static func resourceBundle(
        mainBundle: Bundle = .main,
        allowModuleFallback: Bool? = nil
    ) -> Bundle? {
        let candidateURLs = [
            mainBundle.resourceURL?.appendingPathComponent(resourceBundleName),
            mainBundle.bundleURL.appendingPathComponent(resourceBundleName),
        ]
        for case let candidateURL? in candidateURLs {
            if let bundle = Bundle(url: candidateURL) {
                return bundle
            }
        }
        let mainBundlePath = mainBundle.bundleURL.standardizedFileURL.path
        if let loadedBundle = Bundle.allBundles.first(where: {
            $0.bundleURL.lastPathComponent == resourceBundleName
                && $0.bundleURL.standardizedFileURL.path.hasPrefix(mainBundlePath)
        }) {
            return loadedBundle
        }

        let shouldFallback = allowModuleFallback ?? !mainBundle.bundlePath.hasSuffix(".app")
        guard shouldFallback else {
            return nil
        }
        return Bundle.module
    }

    public static func fixtureURL(
        name: String,
        fileExtension: String = "json",
        bundle: Bundle? = nil
    ) -> URL? {
        guard let targetBundle = bundle ?? resourceBundle() else {
            return nil
        }
        return targetBundle.url(forResource: name, withExtension: fileExtension)
            ?? targetBundle.url(forResource: name, withExtension: fileExtension, subdirectory: "Fixtures")
    }

    /// Loads base Archipelago app attributions from `app-attributions.json`.
    public static func loadAppAttributions() -> [ExtensionAttributionItem] {
        guard let url = fixtureURL(name: "app-attributions"),
              let data = try? Data(contentsOf: url),
              let items = try? JSONDecoder().decode([ExtensionAttributionItem].self, from: data) else {
            return []
        }
        return items
    }

    /// Loads the latest verified manual security & validation report from `security-validation-report.json`.
    public static func loadSecurityValidationReport() -> SecurityValidationReport? {
        guard let url = fixtureURL(name: "security-validation-report"),
              let data = try? Data(contentsOf: url),
              let report = try? JSONDecoder().decode(SecurityValidationReport.self, from: data) else {
            return nil
        }
        return report
    }

    /// Loads raw canonical `system-events-catalog.json` bytes if bundled.
    public static func loadSystemEventsCatalogData() -> Data? {
        guard let url = fixtureURL(name: "system-events-catalog") else {
            return nil
        }
        return try? Data(contentsOf: url)
    }
}

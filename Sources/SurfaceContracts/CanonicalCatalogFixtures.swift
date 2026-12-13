import Foundation

/// Loads canonical JSON catalog fixtures bundled in `SurfaceContracts` (`Contracts/Fixtures`).
public enum CanonicalCatalogFixtures {
    private static func fixtureURL(name: String, fileExtension: String = "json") -> URL? {
        Bundle.module.url(forResource: name, withExtension: fileExtension)
            ?? Bundle.module.url(forResource: name, withExtension: fileExtension, subdirectory: "Fixtures")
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

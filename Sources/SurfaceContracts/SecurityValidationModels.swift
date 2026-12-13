import Foundation

/// Verification status for an individual security/validation check or audit pillar.
public enum SecurityValidationStatus: String, Codable, Equatable, Sendable {
    case passed
    case partial
    case skipped
    case failed

    public var displayTitle: String {
        switch self {
        case .passed: return "Passed"
        case .partial: return "Partial"
        case .skipped: return "Skipped"
        case .failed: return "Failed"
        }
    }
}

/// Canonical report emitted by `scripts/security/run_security_validation_suite.py`.
public struct SecurityValidationReport: Codable, Equatable, Sendable {
    public let schemaVersion: Int
    public let generatedAt: String
    public let gitCommit: String
    public let gitBranch: String
    public let suiteMode: String
    public let suiteCommand: String
    public let runLabel: String
    public let overallScore: Double
    public let baselineOverallScore: Double
    public let passedChecks: Int
    public let totalChecks: Int
    public let pillars: [SecurityValidationPillar]
    public let checks: [SecurityValidationCheck]
    public let history: [SecurityValidationHistoryEntry]

    public var passedCheckCount: Int { passedChecks }
    public var totalCheckCount: Int { totalChecks }
    public var overallDelta: Double { overallScore - baselineOverallScore }

    public var formattedOverallDelta: String {
        Self.formatDelta(overallDelta)
    }

    public static func formatDelta(_ value: Double) -> String {
        let prefix = value >= 0 ? "+" : ""
        return "\(prefix)\(String(format: "%.1f", value))"
    }
}

/// Official framework/standard pillar badge, score, baseline comparison, and explanation.
public struct SecurityValidationPillar: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let name: String
    public let officialBadge: String
    public let authority: String
    public let officialUrl: String
    public let iconName: String
    public let score: Double
    public let maxScore: Double
    public let baselineScore: Double
    public let targetScore: Double
    public let status: SecurityValidationStatus
    public let whatItMeans: String
    public let highlights: [String]
    public let checkIds: [String]

    public var deltaFromBaseline: Double { score - baselineScore }

    public var formattedDelta: String {
        SecurityValidationReport.formatDelta(deltaFromBaseline)
    }
}

/// Individual test or static validation suite entry executed manually on demand.
public struct SecurityValidationCheck: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let title: String
    public let category: String
    public let pillarIds: [String]
    public let command: String
    public let status: SecurityValidationStatus
    public let passedCount: Int
    public let failedCount: Int
    public let durationSeconds: Double
    public let summary: String
    public let whatItMeans: String
}

/// Timestamped historical run snapshot for tracking improvements over time.
public struct SecurityValidationHistoryEntry: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let timestamp: String
    public let gitCommit: String
    public let label: String
    public let overallScore: Double
    public let passedChecks: Int
    public let totalChecks: Int
    public let pillarScores: [String: Double]
}

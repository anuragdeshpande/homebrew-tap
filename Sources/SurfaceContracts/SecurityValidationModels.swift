import Foundation

/// Verification status for an individual security/validation check, criterion, or audit pillar.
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

/// Semantic hero color bucket shared by macOS and Windows Security & Validations views.
public enum SecurityValidationTone: String, Equatable, Sendable {
    case healthy
    case caution
    case critical

    public static func resolve(score: Double, failedChecks: Int) -> SecurityValidationTone {
        if failedChecks > 0 || score < 6.0 { return .critical }
        if score < 8.0 { return .caution }
        return .healthy
    }
}

/// Weighted evidence criterion contributing to a pillar's computed score.
public struct SecurityValidationCriterion: Codable, Equatable, Sendable, Identifiable {
    public let id: String
    public let label: String
    public let status: SecurityValidationStatus
    public let earned: Double
    public let weight: Double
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
    public let ecosystemOverallScore: Double?
    public let passedChecks: Int
    public let totalChecks: Int
    public let pillars: [SecurityValidationPillar]
    public let checks: [SecurityValidationCheck]
    public let extensions: [ExtensionSecurityValidationReport]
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

    enum CodingKeys: String, CodingKey {
        case schemaVersion, generatedAt, gitCommit, gitBranch, suiteMode, suiteCommand, runLabel
        case overallScore, baselineOverallScore, ecosystemOverallScore, passedChecks, totalChecks
        case pillars, checks, extensions, history
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        schemaVersion = try c.decode(Int.self, forKey: .schemaVersion)
        generatedAt = try c.decode(String.self, forKey: .generatedAt)
        gitCommit = try c.decode(String.self, forKey: .gitCommit)
        gitBranch = try c.decode(String.self, forKey: .gitBranch)
        suiteMode = try c.decode(String.self, forKey: .suiteMode)
        suiteCommand = try c.decode(String.self, forKey: .suiteCommand)
        runLabel = try c.decode(String.self, forKey: .runLabel)
        overallScore = try c.decode(Double.self, forKey: .overallScore)
        baselineOverallScore = try c.decode(Double.self, forKey: .baselineOverallScore)
        ecosystemOverallScore = try c.decodeIfPresent(Double.self, forKey: .ecosystemOverallScore)
        passedChecks = try c.decode(Int.self, forKey: .passedChecks)
        totalChecks = try c.decode(Int.self, forKey: .totalChecks)
        pillars = try c.decode([SecurityValidationPillar].self, forKey: .pillars)
        checks = try c.decode([SecurityValidationCheck].self, forKey: .checks)
        extensions = try c.decodeIfPresent([ExtensionSecurityValidationReport].self, forKey: .extensions) ?? []
        history = try c.decode([SecurityValidationHistoryEntry].self, forKey: .history)
    }
}

/// Scoped security & validation report for a single Archipelago extension repository or bundle.
public struct ExtensionSecurityValidationReport: Codable, Equatable, Sendable, Identifiable {
    public var id: String { extensionId }
    public let extensionId: String
    public let name: String
    public let version: String
    public let runtime: String
    public let repoName: String
    public let gitCommit: String
    public let generatedAt: String
    public let overallScore: Double
    public let baselineOverallScore: Double
    public let passedChecks: Int
    public let totalChecks: Int
    public let binaryHardened: Bool
    public let capabilitiesAudited: [String]
    public let pillars: [SecurityValidationPillar]
    public let checks: [SecurityValidationCheck]
    public let history: [SecurityValidationHistoryEntry]

    public var overallDelta: Double { overallScore - baselineOverallScore }
    public var formattedOverallDelta: String { SecurityValidationReport.formatDelta(overallDelta) }
}

/// Official framework/standard pillar badge, score, baseline comparison, and weighted criteria.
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
    public let criteria: [SecurityValidationCriterion]

    public var deltaFromBaseline: Double { score - baselineScore }

    public var formattedDelta: String {
        SecurityValidationReport.formatDelta(deltaFromBaseline)
    }

    enum CodingKeys: String, CodingKey {
        case id, name, officialBadge, authority, officialUrl, iconName, score, maxScore
        case baselineScore, targetScore, status, whatItMeans, highlights, checkIds, criteria
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = try c.decode(String.self, forKey: .name)
        officialBadge = try c.decode(String.self, forKey: .officialBadge)
        authority = try c.decode(String.self, forKey: .authority)
        officialUrl = try c.decode(String.self, forKey: .officialUrl)
        iconName = try c.decode(String.self, forKey: .iconName)
        score = try c.decode(Double.self, forKey: .score)
        maxScore = try c.decode(Double.self, forKey: .maxScore)
        baselineScore = try c.decode(Double.self, forKey: .baselineScore)
        targetScore = try c.decode(Double.self, forKey: .targetScore)
        status = try c.decode(SecurityValidationStatus.self, forKey: .status)
        whatItMeans = try c.decode(String.self, forKey: .whatItMeans)
        highlights = try c.decode([String].self, forKey: .highlights)
        checkIds = try c.decode([String].self, forKey: .checkIds)
        criteria = try c.decodeIfPresent([SecurityValidationCriterion].self, forKey: .criteria) ?? []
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

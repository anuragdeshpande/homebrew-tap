import Foundation

/// Execution status of a step or stage inside a `.timelineList` SDUI node.
public enum ExtensionSDUITimelineStatus: String, Codable, Equatable, Sendable {
    case pending
    case running
    case success
    case failed
    case skipped
    case canceled

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self).lowercased()
        switch raw {
        case "pending", "queued", "waiting":
            self = .pending
        case "running", "in_progress", "inprogress":
            self = .running
        case "success", "passed", "completed":
            self = .success
        case "failed", "failure", "error":
            self = .failed
        case "skipped":
            self = .skipped
        case "canceled", "cancelled":
            self = .canceled
        default:
            self = .pending
        }
    }
}

/// A single item inside a vertical `.timelineList` SDUI node.
public struct ExtensionSDUITimelineItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?
    public let status: ExtensionSDUITimelineStatus
    public let durationText: String?
    public let badgeText: String?
    public let badgeTone: ExtensionSDUITone?
    public let actionId: String?
    public let children: [ExtensionSDUINode]

    enum CodingKeys: String, CodingKey {
        case id, title, subtitle, status, children
        case durationText = "duration_text", camelDurationText = "durationText"
        case badgeText = "badge_text", camelBadgeText = "badgeText"
        case badgeTone = "badge_tone", camelBadgeTone = "badgeTone"
        case actionId = "action_id", camelActionId = "actionId"
    }

    public init(
        id: String,
        title: String,
        subtitle: String? = nil,
        status: ExtensionSDUITimelineStatus,
        durationText: String? = nil,
        badgeText: String? = nil,
        badgeTone: ExtensionSDUITone? = nil,
        actionId: String? = nil,
        children: [ExtensionSDUINode] = []
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.status = status
        self.durationText = durationText
        self.badgeText = badgeText
        self.badgeTone = badgeTone
        self.actionId = actionId
        self.children = children
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decodeIfPresent(String.self, forKey: .title) ?? ""
        self.subtitle = try c.decodeIfPresent(String.self, forKey: .subtitle)
        self.status = try c.decodeIfPresent(ExtensionSDUITimelineStatus.self, forKey: .status) ?? .pending
        self.durationText = try c.decodeIfPresent(String.self, forKey: .durationText)
            ?? c.decodeIfPresent(String.self, forKey: .camelDurationText)
        self.badgeText = try c.decodeIfPresent(String.self, forKey: .badgeText)
            ?? c.decodeIfPresent(String.self, forKey: .camelBadgeText)
        self.badgeTone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .badgeTone)
            ?? c.decodeIfPresent(ExtensionSDUITone.self, forKey: .camelBadgeTone)
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
        self.children = try c.decodeIfPresent([ExtensionSDUINode].self, forKey: .children) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encodeIfPresent(subtitle, forKey: .subtitle)
        try c.encode(status, forKey: .status)
        try c.encodeIfPresent(durationText, forKey: .durationText)
        try c.encodeIfPresent(badgeText, forKey: .badgeText)
        try c.encodeIfPresent(badgeTone, forKey: .badgeTone)
        try c.encodeIfPresent(actionId, forKey: .actionId)
        if !children.isEmpty {
            try c.encode(children, forKey: .children)
        }
    }
}

/// Outcome of an individual test case inside `.testReportView`.
public enum ExtensionSDUITestStatus: String, Codable, Equatable, Sendable {
    case passed
    case failed
    case skipped
    case error

    public init(from decoder: Decoder) throws {
        let raw = try decoder.singleValueContainer().decode(String.self).lowercased()
        switch raw {
        case "passed", "success", "ok":
            self = .passed
        case "failed", "failure":
            self = .failed
        case "skipped", "ignored", "disabled":
            self = .skipped
        case "error":
            self = .error
        default:
            self = .passed
        }
    }
}

/// Individual test case entry rendered inside a test suite.
public struct ExtensionSDUITestCase: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let classname: String?
    public let status: ExtensionSDUITestStatus
    public let durationSeconds: Double?
    public let failureMessage: String?
    public let stackTrace: String?

    enum CodingKeys: String, CodingKey {
        case id, name, classname, status
        case durationSeconds = "duration_seconds", camelDurationSeconds = "durationSeconds"
        case failureMessage = "failure_message", camelFailureMessage = "failureMessage"
        case stackTrace = "stack_trace", camelStackTrace = "stackTrace"
    }

    public init(
        id: String,
        name: String,
        classname: String? = nil,
        status: ExtensionSDUITestStatus,
        durationSeconds: Double? = nil,
        failureMessage: String? = nil,
        stackTrace: String? = nil
    ) {
        self.id = id
        self.name = name
        self.classname = classname
        self.status = status
        self.durationSeconds = durationSeconds
        self.failureMessage = failureMessage
        self.stackTrace = stackTrace
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.classname = try c.decodeIfPresent(String.self, forKey: .classname)
        self.status = try c.decodeIfPresent(ExtensionSDUITestStatus.self, forKey: .status) ?? .passed
        self.durationSeconds = try c.decodeIfPresent(Double.self, forKey: .durationSeconds)
            ?? c.decodeIfPresent(Double.self, forKey: .camelDurationSeconds)
        self.failureMessage = try c.decodeIfPresent(String.self, forKey: .failureMessage)
            ?? c.decodeIfPresent(String.self, forKey: .camelFailureMessage)
        self.stackTrace = try c.decodeIfPresent(String.self, forKey: .stackTrace)
            ?? c.decodeIfPresent(String.self, forKey: .camelStackTrace)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encodeIfPresent(classname, forKey: .classname)
        try c.encode(status, forKey: .status)
        try c.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
        try c.encodeIfPresent(failureMessage, forKey: .failureMessage)
        try c.encodeIfPresent(stackTrace, forKey: .stackTrace)
    }
}

/// Group of test cases with aggregated counts inside `.testReportView`.
public struct ExtensionSDUITestSuite: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let name: String
    public let passedCount: Int
    public let failedCount: Int
    public let skippedCount: Int
    public let durationSeconds: Double?
    public let cases: [ExtensionSDUITestCase]

    enum CodingKeys: String, CodingKey {
        case id, name, cases
        case passedCount = "passed_count", camelPassedCount = "passedCount"
        case failedCount = "failed_count", camelFailedCount = "failedCount"
        case skippedCount = "skipped_count", camelSkippedCount = "skippedCount"
        case durationSeconds = "duration_seconds", camelDurationSeconds = "durationSeconds"
    }

    public init(
        id: String,
        name: String,
        passedCount: Int,
        failedCount: Int,
        skippedCount: Int,
        durationSeconds: Double? = nil,
        cases: [ExtensionSDUITestCase]
    ) {
        self.id = id
        self.name = name
        self.passedCount = passedCount
        self.failedCount = failedCount
        self.skippedCount = skippedCount
        self.durationSeconds = durationSeconds
        self.cases = cases
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.name = try c.decodeIfPresent(String.self, forKey: .name) ?? ""
        self.passedCount = try c.decodeIfPresent(Int.self, forKey: .passedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPassedCount)
            ?? 0
        self.failedCount = try c.decodeIfPresent(Int.self, forKey: .failedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelFailedCount)
            ?? 0
        self.skippedCount = try c.decodeIfPresent(Int.self, forKey: .skippedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelSkippedCount)
            ?? 0
        self.durationSeconds = try c.decodeIfPresent(Double.self, forKey: .durationSeconds)
            ?? c.decodeIfPresent(Double.self, forKey: .camelDurationSeconds)
        self.cases = try c.decodeIfPresent([ExtensionSDUITestCase].self, forKey: .cases) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(name, forKey: .name)
        try c.encode(passedCount, forKey: .passedCount)
        try c.encode(failedCount, forKey: .failedCount)
        try c.encode(skippedCount, forKey: .skippedCount)
        try c.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
        try c.encode(cases, forKey: .cases)
    }
}

/// Structured test execution report payload rendered by `.testReportView`.
public struct ExtensionSDUITestReportPayload: Codable, Equatable, Sendable {
    public let title: String?
    public let passedCount: Int
    public let failedCount: Int
    public let skippedCount: Int
    public let durationSeconds: Double?
    public let suites: [ExtensionSDUITestSuite]

    enum CodingKeys: String, CodingKey {
        case title, suites
        case passedCount = "passed_count", camelPassedCount = "passedCount"
        case failedCount = "failed_count", camelFailedCount = "failedCount"
        case skippedCount = "skipped_count", camelSkippedCount = "skippedCount"
        case durationSeconds = "duration_seconds", camelDurationSeconds = "durationSeconds"
    }

    public init(
        title: String? = nil,
        passedCount: Int,
        failedCount: Int,
        skippedCount: Int,
        durationSeconds: Double? = nil,
        suites: [ExtensionSDUITestSuite]
    ) {
        self.title = title
        self.passedCount = passedCount
        self.failedCount = failedCount
        self.skippedCount = skippedCount
        self.durationSeconds = durationSeconds
        self.suites = suites
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.title = try c.decodeIfPresent(String.self, forKey: .title)
        self.passedCount = try c.decodeIfPresent(Int.self, forKey: .passedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelPassedCount)
            ?? 0
        self.failedCount = try c.decodeIfPresent(Int.self, forKey: .failedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelFailedCount)
            ?? 0
        self.skippedCount = try c.decodeIfPresent(Int.self, forKey: .skippedCount)
            ?? c.decodeIfPresent(Int.self, forKey: .camelSkippedCount)
            ?? 0
        self.durationSeconds = try c.decodeIfPresent(Double.self, forKey: .durationSeconds)
            ?? c.decodeIfPresent(Double.self, forKey: .camelDurationSeconds)
        self.suites = try c.decodeIfPresent([ExtensionSDUITestSuite].self, forKey: .suites) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encodeIfPresent(title, forKey: .title)
        try c.encode(passedCount, forKey: .passedCount)
        try c.encode(failedCount, forKey: .failedCount)
        try c.encode(skippedCount, forKey: .skippedCount)
        try c.encodeIfPresent(durationSeconds, forKey: .durationSeconds)
        try c.encode(suites, forKey: .suites)
    }
}

/// Compact icon + count metric inside `.summaryStrip`.
public struct ExtensionSDUISummaryMetric: Codable, Equatable, Sendable {
    public let icon: String
    public let value: String
    public let tone: ExtensionSDUITone

    public init(icon: String, value: String, tone: ExtensionSDUITone = .neutral) {
        self.icon = icon
        self.value = value
        self.tone = tone
    }
}

/// Single account/source cell inside `.summaryStrip`.
public struct ExtensionSDUISummaryCellItem: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let icon: String
    public let label: String?
    public let primaryIcon: String?
    public let primaryValue: String?
    public let primaryTone: ExtensionSDUITone?
    public let metrics: [ExtensionSDUISummaryMetric]
    public let actionId: String?

    enum CodingKeys: String, CodingKey {
        case id, icon, label, metrics
        case primaryIcon = "primary_icon", camelPrimaryIcon = "primaryIcon"
        case primaryValue = "primary_value", camelPrimaryValue = "primaryValue"
        case primaryTone = "primary_tone", camelPrimaryTone = "primaryTone"
        case actionId = "action_id", camelActionId = "actionId"
    }

    public init(
        id: String,
        icon: String,
        label: String? = nil,
        primaryIcon: String? = nil,
        primaryValue: String? = nil,
        primaryTone: ExtensionSDUITone? = nil,
        metrics: [ExtensionSDUISummaryMetric] = [],
        actionId: String? = nil
    ) {
        self.id = id
        self.icon = icon
        self.label = label
        self.primaryIcon = primaryIcon
        self.primaryValue = primaryValue
        self.primaryTone = primaryTone
        self.metrics = metrics
        self.actionId = actionId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.icon = try c.decodeIfPresent(String.self, forKey: .icon) ?? "circle"
        self.label = try c.decodeIfPresent(String.self, forKey: .label)
        self.primaryIcon = try c.decodeIfPresent(String.self, forKey: .primaryIcon)
            ?? c.decodeIfPresent(String.self, forKey: .camelPrimaryIcon)
        self.primaryValue = try c.decodeIfPresent(String.self, forKey: .primaryValue)
            ?? c.decodeIfPresent(String.self, forKey: .camelPrimaryValue)
        self.primaryTone = try c.decodeIfPresent(ExtensionSDUITone.self, forKey: .primaryTone)
            ?? c.decodeIfPresent(ExtensionSDUITone.self, forKey: .camelPrimaryTone)
        self.metrics = try c.decodeIfPresent([ExtensionSDUISummaryMetric].self, forKey: .metrics) ?? []
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(icon, forKey: .icon)
        try c.encodeIfPresent(label, forKey: .label)
        try c.encodeIfPresent(primaryIcon, forKey: .primaryIcon)
        try c.encodeIfPresent(primaryValue, forKey: .primaryValue)
        try c.encodeIfPresent(primaryTone, forKey: .primaryTone)
        try c.encode(metrics, forKey: .metrics)
        try c.encodeIfPresent(actionId, forKey: .actionId)
    }
}

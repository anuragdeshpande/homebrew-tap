import Foundation

/// Compact calendar date badge payload (`MON` / `16`) used in Dock Widgets and Live Activities.
public struct ExtensionSDUICalendarBadgePayload: Codable, Equatable, Sendable {
    public let weekday: String
    public let dayNumber: String
    public let accentColor: String

    enum CodingKeys: String, CodingKey {
        case weekday
        case dayNumber = "day_number"
        case camelDayNumber = "dayNumber"
        case accentColor = "accent_color"
        case camelAccentColor = "accentColor"
    }

    public init(weekday: String, dayNumber: String, accentColor: String = "#E54858") {
        self.weekday = weekday
        self.dayNumber = dayNumber
        self.accentColor = accentColor
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.weekday = try c.decode(String.self, forKey: .weekday)
        self.dayNumber = try c.decodeIfPresent(String.self, forKey: .dayNumber)
            ?? c.decode(String.self, forKey: .camelDayNumber)
        self.accentColor = try c.decodeIfPresent(String.self, forKey: .accentColor)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentColor)
            ?? "#E54858"
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(weekday, forKey: .weekday)
        try c.encode(dayNumber, forKey: .dayNumber)
        try c.encode(accentColor, forKey: .accentColor)
    }
}

/// Horizontal upcoming-event preview banner payload (date badge + event title/time/countdown + action icon).
public struct ExtensionSDUICalendarEventBannerPayload: Codable, Equatable, Sendable {
    public let weekday: String
    public let dayNumber: String
    public let badgeColor: String
    public let title: String
    public let timeText: String
    public let countdownText: String?
    public let accentColor: String
    public let actionIcon: String?
    public let actionId: String?
    public let actionURL: String?

    enum CodingKeys: String, CodingKey {
        case weekday
        case dayNumber = "day_number"
        case camelDayNumber = "dayNumber"
        case badgeColor = "badge_color"
        case camelBadgeColor = "badgeColor"
        case title
        case timeText = "time_text"
        case camelTimeText = "timeText"
        case countdownText = "countdown_text"
        case camelCountdownText = "countdownText"
        case accentColor = "accent_color"
        case camelAccentColor = "accentColor"
        case actionIcon = "action_icon"
        case camelActionIcon = "actionIcon"
        case actionId = "action_id"
        case camelActionId = "actionId"
        case actionURL = "action_url"
        case camelActionURL = "actionURL"
    }

    public init(
        weekday: String,
        dayNumber: String,
        badgeColor: String = "#E54858",
        title: String,
        timeText: String,
        countdownText: String? = nil,
        accentColor: String = "#FF4D6D",
        actionIcon: String? = nil,
        actionId: String? = nil,
        actionURL: String? = nil
    ) {
        self.weekday = weekday
        self.dayNumber = dayNumber
        self.badgeColor = badgeColor
        self.title = title
        self.timeText = timeText
        self.countdownText = countdownText
        self.accentColor = accentColor
        self.actionIcon = actionIcon
        self.actionId = actionId
        self.actionURL = actionURL
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.weekday = try c.decode(String.self, forKey: .weekday)
        self.dayNumber = try c.decodeIfPresent(String.self, forKey: .dayNumber)
            ?? c.decode(String.self, forKey: .camelDayNumber)
        self.badgeColor = try c.decodeIfPresent(String.self, forKey: .badgeColor)
            ?? c.decodeIfPresent(String.self, forKey: .camelBadgeColor)
            ?? "#E54858"
        self.title = try c.decode(String.self, forKey: .title)
        self.timeText = try c.decodeIfPresent(String.self, forKey: .timeText)
            ?? c.decodeIfPresent(String.self, forKey: .camelTimeText)
            ?? ""
        self.countdownText = try c.decodeIfPresent(String.self, forKey: .countdownText)
            ?? c.decodeIfPresent(String.self, forKey: .camelCountdownText)
        self.accentColor = try c.decodeIfPresent(String.self, forKey: .accentColor)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccentColor)
            ?? "#FF4D6D"
        self.actionIcon = try c.decodeIfPresent(String.self, forKey: .actionIcon)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionIcon)
        self.actionId = try c.decodeIfPresent(String.self, forKey: .actionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionId)
        self.actionURL = try c.decodeIfPresent(String.self, forKey: .actionURL)
            ?? c.decodeIfPresent(String.self, forKey: .camelActionURL)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(weekday, forKey: .weekday)
        try c.encode(dayNumber, forKey: .dayNumber)
        try c.encode(badgeColor, forKey: .badgeColor)
        try c.encode(title, forKey: .title)
        try c.encode(timeText, forKey: .timeText)
        try c.encodeIfPresent(countdownText, forKey: .countdownText)
        try c.encode(accentColor, forKey: .accentColor)
        try c.encodeIfPresent(actionIcon, forKey: .actionIcon)
        try c.encodeIfPresent(actionId, forKey: .actionId)
        try c.encodeIfPresent(actionURL, forKey: .actionURL)
    }
}

/// Interactive month grid + grouped agenda SDUI payload for vertical Dock Widget expansion.
public struct ExtensionSDUICalendarMonthAgendaPayload: Codable, Equatable, Sendable {
    public let displayedYear: Int
    public let displayedMonth: Int
    public let permissionGranted: Bool
    public let sources: [ExtensionCalendarSource]
    public let events: [ExtensionCalendarEvent]
    public let enabledCalendarIds: [String]
    public let timelineWindowHours: Int
    public let onAddEventActionId: String?
    public let onJoinEventActionId: String?
    public let onRequestPermissionActionId: String?
    public let onChangeMonthActionId: String?

    enum CodingKeys: String, CodingKey {
        case displayedYear = "displayed_year"
        case camelDisplayedYear = "displayedYear"
        case displayedMonth = "displayed_month"
        case camelDisplayedMonth = "displayedMonth"
        case permissionGranted = "permission_granted"
        case camelPermissionGranted = "permissionGranted"
        case sources
        case events
        case enabledCalendarIds = "enabled_calendar_ids"
        case camelEnabledCalendarIds = "enabledCalendarIds"
        case timelineWindowHours = "timeline_window_hours"
        case camelTimelineWindowHours = "timelineWindowHours"
        case onAddEventActionId = "on_add_event_action_id"
        case camelOnAddEventActionId = "onAddEventActionId"
        case onJoinEventActionId = "on_join_event_action_id"
        case camelOnJoinEventActionId = "onJoinEventActionId"
        case onRequestPermissionActionId = "on_request_permission_action_id"
        case camelOnRequestPermissionActionId = "onRequestPermissionActionId"
        case onChangeMonthActionId = "on_change_month_action_id"
        case camelOnChangeMonthActionId = "onChangeMonthActionId"
    }

    public init(
        displayedYear: Int,
        displayedMonth: Int,
        permissionGranted: Bool,
        sources: [ExtensionCalendarSource],
        events: [ExtensionCalendarEvent],
        enabledCalendarIds: [String] = [],
        timelineWindowHours: Int = 12,
        onAddEventActionId: String? = nil,
        onJoinEventActionId: String? = nil,
        onRequestPermissionActionId: String? = nil,
        onChangeMonthActionId: String? = nil
    ) {
        self.displayedYear = displayedYear
        self.displayedMonth = displayedMonth
        self.permissionGranted = permissionGranted
        self.sources = sources
        self.events = events
        self.enabledCalendarIds = enabledCalendarIds
        self.timelineWindowHours = (timelineWindowHours == 24) ? 24 : 12
        self.onAddEventActionId = onAddEventActionId
        self.onJoinEventActionId = onJoinEventActionId
        self.onRequestPermissionActionId = onRequestPermissionActionId
        self.onChangeMonthActionId = onChangeMonthActionId
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        let now = Calendar.current.dateComponents([.year, .month], from: Date())
        self.displayedYear = try c.decodeIfPresent(Int.self, forKey: .displayedYear)
            ?? c.decodeIfPresent(Int.self, forKey: .camelDisplayedYear)
            ?? (now.year ?? 2026)
        self.displayedMonth = try c.decodeIfPresent(Int.self, forKey: .displayedMonth)
            ?? c.decodeIfPresent(Int.self, forKey: .camelDisplayedMonth)
            ?? (now.month ?? 1)
        self.permissionGranted = try c.decodeIfPresent(Bool.self, forKey: .permissionGranted)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelPermissionGranted)
            ?? false
        self.sources = try c.decodeIfPresent([ExtensionCalendarSource].self, forKey: .sources) ?? []
        self.events = try c.decodeIfPresent([ExtensionCalendarEvent].self, forKey: .events) ?? []
        self.enabledCalendarIds = try c.decodeIfPresent([String].self, forKey: .enabledCalendarIds)
            ?? c.decodeIfPresent([String].self, forKey: .camelEnabledCalendarIds)
            ?? []
        let decodedWindow = try c.decodeIfPresent(Int.self, forKey: .timelineWindowHours)
            ?? c.decodeIfPresent(Int.self, forKey: .camelTimelineWindowHours)
            ?? 12
        self.timelineWindowHours = (decodedWindow == 24) ? 24 : 12
        self.onAddEventActionId = try c.decodeIfPresent(String.self, forKey: .onAddEventActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOnAddEventActionId)
        self.onJoinEventActionId = try c.decodeIfPresent(String.self, forKey: .onJoinEventActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOnJoinEventActionId)
        self.onRequestPermissionActionId = try c.decodeIfPresent(String.self, forKey: .onRequestPermissionActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOnRequestPermissionActionId)
        self.onChangeMonthActionId = try c.decodeIfPresent(String.self, forKey: .onChangeMonthActionId)
            ?? c.decodeIfPresent(String.self, forKey: .camelOnChangeMonthActionId)
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(displayedYear, forKey: .displayedYear)
        try c.encode(displayedMonth, forKey: .displayedMonth)
        try c.encode(permissionGranted, forKey: .permissionGranted)
        try c.encode(sources, forKey: .sources)
        try c.encode(events, forKey: .events)
        try c.encode(enabledCalendarIds, forKey: .enabledCalendarIds)
        try c.encode(timelineWindowHours, forKey: .timelineWindowHours)
        try c.encodeIfPresent(onAddEventActionId, forKey: .onAddEventActionId)
        try c.encodeIfPresent(onJoinEventActionId, forKey: .onJoinEventActionId)
        try c.encodeIfPresent(onRequestPermissionActionId, forKey: .onRequestPermissionActionId)
        try c.encodeIfPresent(onChangeMonthActionId, forKey: .onChangeMonthActionId)
    }
}

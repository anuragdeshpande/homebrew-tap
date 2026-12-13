import Foundation

/// A single calendar source synced from macOS EventKit (Apple Calendar).
public struct ExtensionCalendarSource: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let title: String
    public let accountTitle: String
    public let colorHex: String
    public let isSubscribed: Bool
    public let isImmutable: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case accountTitle = "account_title"
        case camelAccountTitle = "accountTitle"
        case colorHex = "color_hex"
        case camelColorHex = "colorHex"
        case isSubscribed = "is_subscribed"
        case camelIsSubscribed = "isSubscribed"
        case isImmutable = "is_immutable"
        case camelIsImmutable = "isImmutable"
    }

    public init(
        id: String,
        title: String,
        accountTitle: String = "",
        colorHex: String = "#0A84FF",
        isSubscribed: Bool = false,
        isImmutable: Bool = false
    ) {
        self.id = id
        self.title = title
        self.accountTitle = accountTitle
        self.colorHex = colorHex
        self.isSubscribed = isSubscribed
        self.isImmutable = isImmutable
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.title = try c.decode(String.self, forKey: .title)
        self.accountTitle = try c.decodeIfPresent(String.self, forKey: .accountTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelAccountTitle)
            ?? ""
        self.colorHex = try c.decodeIfPresent(String.self, forKey: .colorHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelColorHex)
            ?? "#0A84FF"
        self.isSubscribed = try c.decodeIfPresent(Bool.self, forKey: .isSubscribed)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsSubscribed)
            ?? false
        self.isImmutable = try c.decodeIfPresent(Bool.self, forKey: .isImmutable)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsImmutable)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(title, forKey: .title)
        try c.encode(accountTitle, forKey: .accountTitle)
        try c.encode(colorHex, forKey: .colorHex)
        try c.encode(isSubscribed, forKey: .isSubscribed)
        try c.encode(isImmutable, forKey: .isImmutable)
    }
}

/// EventKit lifecycle status of a calendar event (`EKEventStatus`).
public enum ExtensionCalendarEventStatus: String, Codable, Equatable, Sendable {
    case none
    case confirmed
    case tentative
    case canceled
}

/// Current user's RSVP / attendance status for an invited calendar event (`EKParticipantStatus`).
public enum ExtensionCalendarAttendanceStatus: String, Codable, Equatable, Sendable {
    case none
    case pending
    case accepted
    case declined
    case tentative
}

/// Host-mediated action that can be performed on a calendar event from the preview UI or CLI.
public enum ExtensionCalendarEventAction: String, Codable, Equatable, Sendable, CaseIterable {
    case openInCalendar = "open_in_calendar"
    case remove
}

/// A single calendar event fetched from macOS EventKit (Apple Calendar).
public struct ExtensionCalendarEvent: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let calendarId: String
    public let calendarTitle: String
    public let calendarColorHex: String
    public let title: String
    public let startTimestamp: Double
    public let endTimestamp: Double
    public let isAllDay: Bool
    public let location: String?
    public let meetingURL: String?
    public let meetingProvider: String?
    public let eventStatus: ExtensionCalendarEventStatus
    public let attendanceStatus: ExtensionCalendarAttendanceStatus
    public let canRespond: Bool
    public let canRemove: Bool

    public var isCanceled: Bool { eventStatus == .canceled }
    public var isDeclined: Bool { attendanceStatus == .declined }

    enum CodingKeys: String, CodingKey {
        case id
        case calendarId = "calendar_id"
        case camelCalendarId = "calendarId"
        case calendarTitle = "calendar_title"
        case camelCalendarTitle = "calendarTitle"
        case calendarColorHex = "calendar_color_hex"
        case camelCalendarColorHex = "calendarColorHex"
        case title
        case startTimestamp = "start_timestamp"
        case camelStartTimestamp = "startTimestamp"
        case endTimestamp = "end_timestamp"
        case camelEndTimestamp = "endTimestamp"
        case isAllDay = "is_all_day"
        case camelIsAllDay = "isAllDay"
        case location
        case meetingURL = "meeting_url"
        case camelMeetingURL = "meetingURL"
        case meetingProvider = "meeting_provider"
        case camelMeetingProvider = "meetingProvider"
        case eventStatus = "event_status"
        case camelEventStatus = "eventStatus"
        case attendanceStatus = "attendance_status"
        case camelAttendanceStatus = "attendanceStatus"
        case canRespond = "can_respond"
        case camelCanRespond = "canRespond"
        case canRemove = "can_remove"
        case camelCanRemove = "canRemove"
    }

    public init(
        id: String,
        calendarId: String,
        calendarTitle: String,
        calendarColorHex: String,
        title: String,
        startTimestamp: Double,
        endTimestamp: Double,
        isAllDay: Bool = false,
        location: String? = nil,
        meetingURL: String? = nil,
        meetingProvider: String? = nil,
        eventStatus: ExtensionCalendarEventStatus = .none,
        attendanceStatus: ExtensionCalendarAttendanceStatus = .none,
        canRespond: Bool = false,
        canRemove: Bool = false
    ) {
        self.id = id
        self.calendarId = calendarId
        self.calendarTitle = calendarTitle
        self.calendarColorHex = calendarColorHex
        self.title = title
        self.startTimestamp = startTimestamp
        self.endTimestamp = endTimestamp
        self.isAllDay = isAllDay
        self.location = location
        self.meetingURL = meetingURL
        self.meetingProvider = meetingProvider
        self.eventStatus = eventStatus
        self.attendanceStatus = attendanceStatus
        self.canRespond = canRespond
        self.canRemove = canRemove
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(String.self, forKey: .id)
        self.calendarId = try c.decodeIfPresent(String.self, forKey: .calendarId)
            ?? c.decodeIfPresent(String.self, forKey: .camelCalendarId)
            ?? ""
        self.calendarTitle = try c.decodeIfPresent(String.self, forKey: .calendarTitle)
            ?? c.decodeIfPresent(String.self, forKey: .camelCalendarTitle)
            ?? ""
        self.calendarColorHex = try c.decodeIfPresent(String.self, forKey: .calendarColorHex)
            ?? c.decodeIfPresent(String.self, forKey: .camelCalendarColorHex)
            ?? "#0A84FF"
        self.title = try c.decode(String.self, forKey: .title)
        self.startTimestamp = try c.decodeIfPresent(Double.self, forKey: .startTimestamp)
            ?? c.decode(Double.self, forKey: .camelStartTimestamp)
        self.endTimestamp = try c.decodeIfPresent(Double.self, forKey: .endTimestamp)
            ?? c.decode(Double.self, forKey: .camelEndTimestamp)
        self.isAllDay = try c.decodeIfPresent(Bool.self, forKey: .isAllDay)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelIsAllDay)
            ?? false
        self.location = try c.decodeIfPresent(String.self, forKey: .location)
        self.meetingURL = try c.decodeIfPresent(String.self, forKey: .meetingURL)
            ?? c.decodeIfPresent(String.self, forKey: .camelMeetingURL)
        self.meetingProvider = try c.decodeIfPresent(String.self, forKey: .meetingProvider)
            ?? c.decodeIfPresent(String.self, forKey: .camelMeetingProvider)
        self.eventStatus = try c.decodeIfPresent(ExtensionCalendarEventStatus.self, forKey: .eventStatus)
            ?? c.decodeIfPresent(ExtensionCalendarEventStatus.self, forKey: .camelEventStatus)
            ?? .none
        self.attendanceStatus = try c.decodeIfPresent(ExtensionCalendarAttendanceStatus.self, forKey: .attendanceStatus)
            ?? c.decodeIfPresent(ExtensionCalendarAttendanceStatus.self, forKey: .camelAttendanceStatus)
            ?? .none
        self.canRespond = try c.decodeIfPresent(Bool.self, forKey: .canRespond)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanRespond)
            ?? false
        self.canRemove = try c.decodeIfPresent(Bool.self, forKey: .canRemove)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelCanRemove)
            ?? false
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(calendarId, forKey: .calendarId)
        try c.encode(calendarTitle, forKey: .calendarTitle)
        try c.encode(calendarColorHex, forKey: .calendarColorHex)
        try c.encode(title, forKey: .title)
        try c.encode(startTimestamp, forKey: .startTimestamp)
        try c.encode(endTimestamp, forKey: .endTimestamp)
        try c.encode(isAllDay, forKey: .isAllDay)
        try c.encodeIfPresent(location, forKey: .location)
        try c.encodeIfPresent(meetingURL, forKey: .meetingURL)
        try c.encodeIfPresent(meetingProvider, forKey: .meetingProvider)
        try c.encode(eventStatus, forKey: .eventStatus)
        try c.encode(attendanceStatus, forKey: .attendanceStatus)
        try c.encode(canRespond, forKey: .canRespond)
        try c.encode(canRemove, forKey: .canRemove)
    }
}

/// On-demand detail payload fetched for a single calendar event only when inspected (e.g. hover popover).
public struct ExtensionCalendarEventDetails: Codable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let notes: String?
    public let location: String?
    public let meetingURL: String?
    public let meetingProvider: String?
    public let organizerName: String?
    public let attendeeCount: Int

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case notes
        case location
        case meetingURL = "meeting_url"
        case meetingProvider = "meeting_provider"
        case organizerName = "organizer_name"
        case attendeeCount = "attendee_count"
    }

    public init(
        id: String,
        title: String,
        notes: String? = nil,
        location: String? = nil,
        meetingURL: String? = nil,
        meetingProvider: String? = nil,
        organizerName: String? = nil,
        attendeeCount: Int = 0
    ) {
        self.id = id
        self.title = title
        self.notes = notes
        self.location = location
        self.meetingURL = meetingURL
        self.meetingProvider = meetingProvider
        self.organizerName = organizerName
        self.attendeeCount = attendeeCount
    }
}

/// Snapshot of Apple Calendar sources and events delivered by `HostCalendarBridge`.
public struct ExtensionCalendarSnapshot: Codable, Equatable, Sendable {
    public let permissionGranted: Bool
    public let sources: [ExtensionCalendarSource]
    public let events: [ExtensionCalendarEvent]
    public let rangeStartTimestamp: Double
    public let rangeEndTimestamp: Double
    public let fetchedAtTimestamp: Double

    enum CodingKeys: String, CodingKey {
        case permissionGranted = "permission_granted"
        case camelPermissionGranted = "permissionGranted"
        case sources
        case events
        case rangeStartTimestamp = "range_start_timestamp"
        case camelRangeStartTimestamp = "rangeStartTimestamp"
        case rangeEndTimestamp = "range_end_timestamp"
        case camelRangeEndTimestamp = "rangeEndTimestamp"
        case fetchedAtTimestamp = "fetched_at_timestamp"
        case camelFetchedAtTimestamp = "fetchedAtTimestamp"
    }

    public init(
        permissionGranted: Bool,
        sources: [ExtensionCalendarSource],
        events: [ExtensionCalendarEvent],
        rangeStartTimestamp: Double,
        rangeEndTimestamp: Double,
        fetchedAtTimestamp: Double = Date().timeIntervalSince1970
    ) {
        self.permissionGranted = permissionGranted
        self.sources = sources
        self.events = events
        self.rangeStartTimestamp = rangeStartTimestamp
        self.rangeEndTimestamp = rangeEndTimestamp
        self.fetchedAtTimestamp = fetchedAtTimestamp
    }

    public init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.permissionGranted = try c.decodeIfPresent(Bool.self, forKey: .permissionGranted)
            ?? c.decodeIfPresent(Bool.self, forKey: .camelPermissionGranted)
            ?? false
        self.sources = try c.decodeIfPresent([ExtensionCalendarSource].self, forKey: .sources) ?? []
        self.events = try c.decodeIfPresent([ExtensionCalendarEvent].self, forKey: .events) ?? []
        self.rangeStartTimestamp = try c.decodeIfPresent(Double.self, forKey: .rangeStartTimestamp)
            ?? c.decodeIfPresent(Double.self, forKey: .camelRangeStartTimestamp)
            ?? 0
        self.rangeEndTimestamp = try c.decodeIfPresent(Double.self, forKey: .rangeEndTimestamp)
            ?? c.decodeIfPresent(Double.self, forKey: .camelRangeEndTimestamp)
            ?? 0
        self.fetchedAtTimestamp = try c.decodeIfPresent(Double.self, forKey: .fetchedAtTimestamp)
            ?? c.decodeIfPresent(Double.self, forKey: .camelFetchedAtTimestamp)
            ?? Date().timeIntervalSince1970
    }

    public func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(permissionGranted, forKey: .permissionGranted)
        try c.encode(sources, forKey: .sources)
        try c.encode(events, forKey: .events)
        try c.encode(rangeStartTimestamp, forKey: .rangeStartTimestamp)
        try c.encode(rangeEndTimestamp, forKey: .rangeEndTimestamp)
        try c.encode(fetchedAtTimestamp, forKey: .fetchedAtTimestamp)
    }
}

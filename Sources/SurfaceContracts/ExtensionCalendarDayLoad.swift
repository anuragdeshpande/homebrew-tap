import Foundation

/// One calendar source's proportional slice inside the daily meetings vs. free-time stacked bar.
public struct CalendarDayLoadSegment: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let calendarTitle: String
    public let colorHex: String
    public let minutes: Int
    public let meetingCount: Int

    public init(
        id: String,
        calendarTitle: String,
        colorHex: String,
        minutes: Int,
        meetingCount: Int
    ) {
        self.id = id
        self.calendarTitle = calendarTitle
        self.colorHex = colorHex
        self.minutes = minutes
        self.meetingCount = meetingCount
    }
}

/// One timed calendar event positioned along the day's 12h or 24h hourly timeline bar.
public struct CalendarDayTimelineBlock: Codable, Equatable, Identifiable, Sendable {
    public let id: String
    public let event: ExtensionCalendarEvent
    /// Start offset in minutes from `windowStartHour` (clamped to `[0, windowHours * 60]`).
    public let startMinuteOffset: Double
    /// End offset in minutes from `windowStartHour` (clamped to `[0, windowHours * 60]`).
    public let endMinuteOffset: Double
    /// Vertical lane index when meetings overlap (`0`-based).
    public let laneIndex: Int
    /// Total overlapping lanes in this block's overlap cluster (`>= 1`).
    public let laneCount: Int

    public init(
        id: String,
        event: ExtensionCalendarEvent,
        startMinuteOffset: Double,
        endMinuteOffset: Double,
        laneIndex: Int = 0,
        laneCount: Int = 1
    ) {
        self.id = id
        self.event = event
        self.startMinuteOffset = startMinuteOffset
        self.endMinuteOffset = endMinuteOffset
        self.laneIndex = laneIndex
        self.laneCount = max(1, laneCount)
    }
}

/// Interval-merged meetings vs. free-time summary and hourly timeline blocks for a single calendar day.
public struct CalendarDayLoadSummary: Codable, Equatable, Sendable {
    public let dayStartTimestamp: Double
    public let meetingCount: Int
    public let allDayCount: Int
    public let busyMinutes: Int
    public let freeMinutes: Int
    public let workdayMinutes: Int
    public let windowHours: Int
    public let windowStartHour: Int
    public let windowEndHour: Int
    public let windowFreeMinutes: Int
    public let segments: [CalendarDayLoadSegment]
    public let timelineBlocks: [CalendarDayTimelineBlock]

    public init(
        dayStartTimestamp: Double,
        meetingCount: Int,
        allDayCount: Int,
        busyMinutes: Int,
        freeMinutes: Int,
        workdayMinutes: Int,
        windowHours: Int = 12,
        windowStartHour: Int = 8,
        windowEndHour: Int = 20,
        windowFreeMinutes: Int? = nil,
        segments: [CalendarDayLoadSegment],
        timelineBlocks: [CalendarDayTimelineBlock] = []
    ) {
        self.dayStartTimestamp = dayStartTimestamp
        self.meetingCount = meetingCount
        self.allDayCount = allDayCount
        self.busyMinutes = busyMinutes
        self.freeMinutes = freeMinutes
        self.workdayMinutes = workdayMinutes
        self.windowHours = windowHours
        self.windowStartHour = windowStartHour
        self.windowEndHour = windowEndHour
        self.windowFreeMinutes = windowFreeMinutes ?? max(0, windowHours * 60 - busyMinutes)
        self.segments = segments
        self.timelineBlocks = timelineBlocks
    }

    public static func compute(
        events: [ExtensionCalendarEvent],
        enabledCalendarIds: [String],
        for date: Date,
        workdayMinutes: Int = 8 * 60,
        windowHours: Int = 12,
        calendar: Calendar = .current
    ) -> CalendarDayLoadSummary {
        let allowed = enabledCalendarIds.isEmpty ? nil : Set(enabledCalendarIds)
        let dayStart = calendar.startOfDay(for: date)
        let dayEnd = calendar.date(byAdding: .day, value: 1, to: dayStart) ?? dayStart.addingTimeInterval(86400)
        let dayStartTs = dayStart.timeIntervalSince1970
        let dayEndTs = dayEnd.timeIntervalSince1970

        var intervals: [(start: Double, end: Double)] = []
        var timedEventsForDay: [(event: ExtensionCalendarEvent, start: Double, end: Double)] = []
        var rawMinutesByCalendar: [String: (title: String, colorHex: String, minutes: Double, count: Int)] = [:]
        var meetingCount = 0
        var allDayCount = 0

        for event in events {
            if let allowed, !allowed.contains(event.calendarId) {
                continue
            }
            // Event overlaps [dayStartTs, dayEndTs)
            guard event.endTimestamp > dayStartTs && event.startTimestamp < dayEndTs else {
                continue
            }
            if event.isAllDay {
                allDayCount += 1
                continue
            }
            let clippedStart = max(dayStartTs, event.startTimestamp)
            let clippedEnd = min(dayEndTs, event.endTimestamp)
            let durationSec = clippedEnd - clippedStart
            guard durationSec > 0 else { continue }

            meetingCount += 1
            intervals.append((clippedStart, clippedEnd))
            timedEventsForDay.append((event, clippedStart, clippedEnd))
            let minutes = durationSec / 60.0
            let key = event.calendarId.isEmpty ? event.calendarColorHex : event.calendarId
            if var existing = rawMinutesByCalendar[key] {
                existing.minutes += minutes
                existing.count += 1
                rawMinutesByCalendar[key] = existing
            } else {
                rawMinutesByCalendar[key] = (
                    title: event.calendarTitle.isEmpty ? "Calendar" : event.calendarTitle,
                    colorHex: event.calendarColorHex,
                    minutes: minutes,
                    count: 1
                )
            }
        }

        // Merge overlapping intervals so concurrent meetings don't inflate total booked time.
        let mergedSeconds = Self.mergedDurationSeconds(intervals)
        let safeWorkday = max(60, workdayMinutes)
        let busyMinutes = min(24 * 60, Int(round(mergedSeconds / 60.0)))
        let freeMinutes = max(0, safeWorkday - busyMinutes)
        let totalRawMinutes = rawMinutesByCalendar.values.reduce(0.0) { $0 + $1.minutes }

        let segments: [CalendarDayLoadSegment] = rawMinutesByCalendar
            .map { key, entry in
                let scaledMinutes: Int
                if totalRawMinutes > 0 && busyMinutes > 0 {
                    scaledMinutes = max(1, Int(round((entry.minutes / totalRawMinutes) * Double(busyMinutes))))
                } else {
                    scaledMinutes = 0
                }
                return CalendarDayLoadSegment(
                    id: key,
                    calendarTitle: entry.title,
                    colorHex: entry.colorHex,
                    minutes: scaledMinutes,
                    meetingCount: entry.count
                )
            }
            .filter { $0.minutes > 0 }
            .sorted { lhs, rhs in
                if lhs.minutes != rhs.minutes { return lhs.minutes > rhs.minutes }
                return lhs.calendarTitle.localizedCaseInsensitiveCompare(rhs.calendarTitle) == .orderedAscending
            }

        // Compute 12h or 24h timeline window boundaries and lane-packed blocks.
        let normalizedWindowHours = (windowHours == 24) ? 24 : 12
        let windowStartHour: Int
        if normalizedWindowHours == 24 {
            windowStartHour = 0
        } else {
            // Default 8 AM – 8 PM; gently shift within [0, 12] if an early/late meeting falls outside.
            var startHour = 8
            if let earliestTs = timedEventsForDay.map(\.start).min(),
               let latestTs = timedEventsForDay.map(\.end).max() {
                let earliestHour = Int(floor((earliestTs - dayStartTs) / 3600.0))
                let latestHourCeil = Int(ceil((latestTs - dayStartTs) / 3600.0))
                if earliestHour < startHour {
                    startHour = max(0, earliestHour)
                } else if latestHourCeil > startHour + 12 {
                    startHour = min(12, max(startHour, latestHourCeil - 12))
                }
            }
            windowStartHour = startHour
        }
        let windowEndHour = windowStartHour + normalizedWindowHours
        let windowStartTs = dayStartTs + Double(windowStartHour) * 3600.0
        let windowEndTs = dayStartTs + Double(windowEndHour) * 3600.0

        var windowIntervals: [(start: Double, end: Double)] = []
        var rawBlocks: [(event: ExtensionCalendarEvent, startMin: Double, endMin: Double)] = []
        for item in timedEventsForDay.sorted(by: { $0.start < $1.start }) {
            let cs = max(windowStartTs, item.start)
            let ce = min(windowEndTs, item.end)
            guard ce > cs else { continue }
            windowIntervals.append((cs, ce))
            rawBlocks.append((
                event: item.event,
                startMin: (cs - windowStartTs) / 60.0,
                endMin: (ce - windowStartTs) / 60.0
            ))
        }

        let windowBusyMinutes = min(normalizedWindowHours * 60, Int(round(Self.mergedDurationSeconds(windowIntervals) / 60.0)))
        let windowFreeMinutes = max(0, normalizedWindowHours * 60 - windowBusyMinutes)
        let timelineBlocks = Self.assignOverlapLanes(rawBlocks)

        return CalendarDayLoadSummary(
            dayStartTimestamp: dayStartTs,
            meetingCount: meetingCount,
            allDayCount: allDayCount,
            busyMinutes: busyMinutes,
            freeMinutes: freeMinutes,
            workdayMinutes: safeWorkday,
            windowHours: normalizedWindowHours,
            windowStartHour: windowStartHour,
            windowEndHour: windowEndHour,
            windowFreeMinutes: windowFreeMinutes,
            segments: segments,
            timelineBlocks: timelineBlocks
        )
    }

    private static func mergedDurationSeconds(_ intervals: [(start: Double, end: Double)]) -> Double {
        let sorted = intervals.sorted { $0.start < $1.start }
        var mergedSeconds: Double = 0
        var currentStart: Double?
        var currentEnd: Double = 0

        for interval in sorted {
            if let cs = currentStart {
                if interval.start <= currentEnd {
                    currentEnd = max(currentEnd, interval.end)
                } else {
                    mergedSeconds += max(0, currentEnd - cs)
                    currentStart = interval.start
                    currentEnd = interval.end
                }
            } else {
                currentStart = interval.start
                currentEnd = interval.end
            }
        }
        if let cs = currentStart {
            mergedSeconds += max(0, currentEnd - cs)
        }
        return mergedSeconds
    }

    private static func assignOverlapLanes(
        _ blocks: [(event: ExtensionCalendarEvent, startMin: Double, endMin: Double)]
    ) -> [CalendarDayTimelineBlock] {
        guard !blocks.isEmpty else { return [] }
        // Group overlapping blocks into clusters and greedily assign vertical lanes per cluster.
        var result: [CalendarDayTimelineBlock] = []
        var cluster: [(event: ExtensionCalendarEvent, startMin: Double, endMin: Double)] = []
        var clusterMaxEnd: Double = -1

        func flushCluster() {
            guard !cluster.isEmpty else { return }
            var laneEndTimes: [Double] = []
            var assigned: [(event: ExtensionCalendarEvent, startMin: Double, endMin: Double, lane: Int)] = []
            for item in cluster {
                if let idx = laneEndTimes.firstIndex(where: { $0 <= item.startMin + 0.1 }) {
                    laneEndTimes[idx] = item.endMin
                    assigned.append((item.event, item.startMin, item.endMin, idx))
                } else {
                    let nextLane = laneEndTimes.count
                    laneEndTimes.append(item.endMin)
                    assigned.append((item.event, item.startMin, item.endMin, nextLane))
                }
            }
            let totalLanes = max(1, laneEndTimes.count)
            for item in assigned {
                result.append(
                    CalendarDayTimelineBlock(
                        id: item.event.id,
                        event: item.event,
                        startMinuteOffset: item.startMin,
                        endMinuteOffset: item.endMin,
                        laneIndex: item.lane,
                        laneCount: totalLanes
                    )
                )
            }
            cluster.removeAll(keepingCapacity: true)
            clusterMaxEnd = -1
        }

        for item in blocks {
            if !cluster.isEmpty && item.startMin >= clusterMaxEnd - 0.1 {
                flushCluster()
            }
            cluster.append(item)
            clusterMaxEnd = max(clusterMaxEnd, item.endMin)
        }
        flushCluster()
        return result
    }

    public static func formatDuration(minutes: Int) -> String {
        let clamped = max(0, minutes)
        let hours = clamped / 60
        let mins = clamped % 60
        if hours == 0 {
            return "\(mins)m"
        }
        if mins == 0 {
            return "\(hours)h"
        }
        return "\(hours)h \(mins)m"
    }
}

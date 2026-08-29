//
//  CalendarDay.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

/// A day on the calendar, not an instant. `Date` would make `task.day == today` compile
/// and silently return false, and every screen buckets tasks by day.
public struct CalendarDay: Hashable, Sendable, Comparable {
    public let year: Int
    public let month: Int
    public let day: Int
    
    public init?(year: Int, month: Int, day: Int) {
        guard (1...12).contains(month),
              (1...Self.daysIn(month: month, year: year)).contains(day)
        else { return nil }
        
        self.year = year
        self.month = month
        self.day = day
    }
    
    public init(_ date: Date, in calendar: Calendar = .current) {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        self.year = parts.year ?? 1
        self.month = parts.month ?? 1
        self.day = parts.day ?? 1
    }
    
    public static func today(in calendar: Calendar = .current, now: Date = Date()) -> CalendarDay {
        CalendarDay(now, in: calendar)
    }
    
    // Midnight local, or a specific slot within the day.
    public func date(at slot: ClockTime? = nil, in calendar: Calendar = .current) -> Date? {
        var parts = DateComponents()
        parts.year = year
        parts.month = month
        parts.day = day
        parts.hour = (slot?.minutesFromMidnight ?? 0) / 60
        parts.minute = (slot?.minutesFromMidnight ?? 0) % 60
        
        return calendar.date(from: parts)
    }
    
    public func weekday(in calendar: Calendar = .current) -> Weekday? {
        guard let date = date(in: calendar) else { return nil }
        
        return Weekday(calendarWeekday: calendar.component(.weekday, from: date))
    }
    
    public func adding(days: Int, in calendar: Calendar = .current) -> CalendarDay? {
        guard let date = date(in: calendar),
              let moved = calendar.date(byAdding: .day, value: days, to: date) else { return nil }
        
        return CalendarDay(moved, in: calendar)
    }
    
    public static func < (lhs: CalendarDay, rhs: CalendarDay) -> Bool {
        (lhs.year, lhs.month, lhs.day) < (rhs.year, rhs.month, rhs.day)
    }
    
    // Gregorian arithmetic rather than a Calendar lookup, so validation stays
    // deterministic and independent of the device's region
    private static func daysIn(month: Int, year: Int) -> Int {
        switch month {
        case 1, 3, 5, 7, 8, 10, 12: 31
            case 4, 6, 9, 11: 30
        default: isLeap(year) ? 29 : 28
        }
    }
    
    private static func isLeap(_ year: Int) -> Bool {
        (year % 4 == 0 && year % 100 != 0) || year % 400 == 0
    }
}

// `"2026-08-23"` — human-readable, timezone-free, and stable across devices.
extension CalendarDay: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let text = try container.decode(String.self)
        let parts = text.split(separator: "-").compactMap { Int($0) }

        guard parts.count == 3,
              let value = CalendarDay(year: parts[0], month: parts[1], day: parts[2])
        else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "\(text) is not a yyyy-MM-dd calendar day"
            )
        }
        self = value
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(String(format: "%04d-%02d-%02d", year, month, day))
    }
}

public extension CalendarDay {
    /// `3 August`, per meridian-spec.md 6.1.
    ///
    /// Month names are English, as `Minutes.formatted` hardcodes `h` and `m`. Localisation is
    /// deferred for the whole content layer, not just here.
    var formatted: String {
        "\(day) \(Self.monthNames[month - 1])"
    }
    
    private static let monthNames = [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
}

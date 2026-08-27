//
//  CalendarDayTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("CalendarDay")
struct CalendarDayTests {

    // Fixed Gregorian/UTC, never `.current`. A day type that shifts with the tester's
    // region has a hole, and reading the environment would hide it.
    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    @Test("rejects days that are not on the calendar", arguments: [
        (2026, 0,  1),    // month floor
        (2026, 13, 1),    // month ceiling
        (2026, 8,  0),    // day floor
        (2026, 8,  32),   // day ceiling
        (2026, 4,  31),   // April has 30
        (2026, 2,  29),   // 2026 is not a leap year
        (1900, 2,  29),   // divisible by 100, not 400 — not a leap year
        (2026, 6,  31)
    ])
    func rejectsInvalid(year: Int, month: Int, day: Int) {
        #expect(CalendarDay(year: year, month: month, day: day) == nil)
    }

    @Test("accepts real days, including leap days", arguments: [
        (2026, 1,  31),
        (2026, 8,  3),    // the Today frame's date
        (2026, 12, 31),
        (2024, 2,  29),   // divisible by 4 — a leap year
        (2000, 2,  29),   // divisible by 400 — a leap year
        (2026, 2,  28)
    ])
    func acceptsValid(year: Int, month: Int, day: Int) {
        #expect(CalendarDay(year: year, month: month, day: day) != nil)
    }

    @Test("orders chronologically")
    func ordering() throws {
        let third = try #require(CalendarDay(year: 2026, month: 8, day: 3))
        let fourth = try #require(CalendarDay(year: 2026, month: 8, day: 4))
        let september = try #require(CalendarDay(year: 2026, month: 9, day: 1))
        let nextYear = try #require(CalendarDay(year: 2027, month: 1, day: 1))

        #expect(third < fourth)
        #expect(fourth < september)     // day rolls under a later month
        #expect(september < nextYear)   // month rolls under a later year
        #expect(!(nextYear < third))
    }

    // The whole reason this type exists: `==` means what it looks like.
    @Test("equal days are equal, unlike two Dates in the same day")
    func equality() throws {
        let morning = Date(timeIntervalSince1970: 1_785_110_400)   // 2026-08-25 08:00 UTC
        let evening = morning.addingTimeInterval(11 * 3600)        // same day, 19:00 UTC

        #expect(morning != evening)
        #expect(CalendarDay(morning, in: Self.utc) == CalendarDay(evening, in: Self.utc))
    }

    @Test("round-trips through Date")
    func dateRoundTrip() throws {
        let day = try #require(CalendarDay(year: 2026, month: 8, day: 3))
        let date = try #require(day.date(in: Self.utc))
        #expect(CalendarDay(date, in: Self.utc) == day)
    }

    @Test("resolves a slot within the day")
    func dateAtSlot() throws {
        let day = try #require(CalendarDay(year: 2026, month: 8, day: 3))
        let slot = try #require(ClockTime(hour: 16, minute: 0))
        let at4pm = try #require(day.date(at: slot, in: Self.utc))

        #expect(Self.utc.component(.hour, from: at4pm) == 16)
        #expect(Self.utc.component(.minute, from: at4pm) == 0)
        #expect(CalendarDay(at4pm, in: Self.utc) == day)
    }

    // The Today frame reads "MONDAY / 3 August", so this pins the spec's own example.
    @Test("knows its weekday", arguments: [
        (2026, 8, 3,  Weekday.monday),
        (2026, 8, 4,  Weekday.tuesday),
        (2026, 8, 8,  Weekday.saturday),
        (2026, 8, 9,  Weekday.sunday),
        (2026, 8, 10, Weekday.monday)
    ])
    func weekday(year: Int, month: Int, day: Int, expected: Weekday) throws {
        let calendarDay = try #require(CalendarDay(year: year, month: month, day: day))
        #expect(calendarDay.weekday(in: Self.utc) == expected)
    }

    @Test("steps across month and year ends", arguments: [
        (2026, 8,  3,  1,   2026, 8,  4),
        (2026, 8,  31, 1,   2026, 9,  1),    // month end
        (2026, 12, 31, 1,   2027, 1,  1),    // year end
        (2026, 9,  1,  -1,  2026, 8,  31),   // backwards over a month end
        (2024, 2,  28, 1,   2024, 2,  29),   // into a leap day
        (2026, 8,  3,  7,   2026, 8,  10)
    ])
    func addingDays(
        year: Int, month: Int, day: Int, offset: Int,
        expectedYear: Int, expectedMonth: Int, expectedDay: Int
    ) throws {
        let start = try #require(CalendarDay(year: year, month: month, day: day))
        let expected = try #require(CalendarDay(year: expectedYear, month: expectedMonth, day: expectedDay))
        #expect(start.adding(days: offset, in: Self.utc) == expected)
    }

    @Test("encodes as an ISO calendar date")
    func encodesAsISO() throws {
        let day = try #require(CalendarDay(year: 2026, month: 8, day: 3))
        let data = try JSONEncoder().encode(day)
        #expect(String(decoding: data, as: UTF8.self) == "\"2026-08-03\"")
    }

    @Test("round-trips through Codable", arguments: [
        (2026, 8, 3), (2024, 2, 29), (2026, 12, 31), (2000, 1, 1)
    ])
    func codableRoundTrip(year: Int, month: Int, day: Int) throws {
        let day = try #require(CalendarDay(year: year, month: month, day: day))
        let data = try JSONEncoder().encode(day)
        #expect(try JSONDecoder().decode(CalendarDay.self, from: data) == day)
    }

    @Test("refuses a corrupt stored value", arguments: [
        "\"2026-13-01\"",   // no thirteenth month
        "\"2026-02-30\"",   // not a real day
        "\"2026-08\"",      // missing a component
        "\"not-a-date\""
    ])
    func rejectsCorruptJSON(json: String) {
        #expect(throws: DecodingError.self) {
            try JSONDecoder().decode(CalendarDay.self, from: Data(json.utf8))
        }
    }
}

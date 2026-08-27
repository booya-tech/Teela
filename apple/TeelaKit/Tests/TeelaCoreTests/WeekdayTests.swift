//
//  WeekdayTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("Weekday")
struct WeekdayTests {

    // The Calendar screen's strip reads M T W T F S S — "Week starts Monday."
    @Test("runs Monday to Sunday")
    func mondayFirst() {
        #expect(Weekday.allCases == [.monday, .tuesday, .wednesday, .thursday, .friday, .saturday, .sunday])
        #expect(Weekday.allCases.first == .monday)
        #expect(Weekday.allCases.last == .sunday)
        #expect(Weekday.allCases == Weekday.allCases.sorted())
    }

    // Foundation numbers weekdays Sunday-first, which is exactly the off-by-one this
    // conversion exists to absorb. Sunday is 7 here and 1 there.
    @Test("converts to Foundation's numbering", arguments: [
        (Weekday.sunday,    1),
        (Weekday.monday,    2),
        (Weekday.tuesday,   3),
        (Weekday.wednesday, 4),
        (Weekday.thursday,  5),
        (Weekday.friday,    6),
        (Weekday.saturday,  7)
    ])
    func toCalendarWeekday(weekday: Weekday, expected: Int) {
        #expect(weekday.calendarWeekday == expected)
    }

    @Test("converts from Foundation's numbering", arguments: [
        (1, Weekday.sunday),
        (2, Weekday.monday),
        (7, Weekday.saturday)
    ])
    func fromCalendarWeekday(raw: Int, expected: Weekday) {
        #expect(Weekday(calendarWeekday: raw) == expected)
    }

    @Test("round-trips through Foundation's numbering")
    func conversionRoundTrip() {
        for weekday in Weekday.allCases {
            #expect(Weekday(calendarWeekday: weekday.calendarWeekday) == weekday)
        }
    }

    @Test("rejects numbers outside Foundation's range", arguments: [0, -1, 8, 100])
    func rejectsOutOfRange(raw: Int) {
        #expect(Weekday(calendarWeekday: raw) == nil)
    }

    @Test("agrees with Calendar on a known date")
    func agreesWithFoundation() throws {
        // 3 August 2026 — the Today frame's "MONDAY".
        let day = try #require(CalendarDay(year: 2026, month: 8, day: 3))
        let date = try #require(day.date(in: CalendarDayTests.utc))
        let foundation = CalendarDayTests.utc.component(.weekday, from: date)

        #expect(Weekday(calendarWeekday: foundation) == .monday)
        #expect(Weekday.monday.calendarWeekday == foundation)
    }
}

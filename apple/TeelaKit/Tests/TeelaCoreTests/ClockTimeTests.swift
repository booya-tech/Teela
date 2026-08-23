//
//  ClockTimeTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("ClockTime")
struct ClockTimeTests {

    // Locales are built with an explicit hour cycle rather than taken from the environment,
    // so the suite gives the same answer on a machine set to 24-hour time as on one set to
    // 12-hour. Toggling Settings must never change a test result.
    static let twelveHour = hourCycle(.oneToTwelve)
    static let twentyFourHour = hourCycle(.zeroToTwentyThree)

    private static func hourCycle(_ cycle: Locale.HourCycle) -> Locale {
        var components = Locale.Components(identifier: "en_US")
        components.hourCycle = cycle
        return Locale(components: components)
    }

    @Test("formats 12-hour per Content rules", arguments: [
        (0,    "12:00 AM"),   // midnight is 12, not 0
        (1,    "12:01 AM"),
        (540,  "9:00 AM"),    // no leading zero on the hour
        (719,  "11:59 AM"),
        (720,  "12:00 PM"),   // noon is 12 PM, not 12 AM
        (721,  "12:01 PM"),
        (780,  "1:00 PM"),
        (960,  "4:00 PM"),
        (965,  "4:05 PM"),    // minutes always two digits
        (1260, "9:00 PM"),
        (1439, "11:59 PM")
    ])
    func twelveHourFormatting(minutes: Int, expected: String) throws {
        let time = try #require(ClockTime(minutesFromMidnight: minutes))
        #expect(time.formatted(locale: Self.twelveHour) == expected)
    }

    // Note the asymmetry against the table above, which is what the platform itself does:
    // 24-hour pads the hour, 12-hour does not.
    @Test("formats 24-hour when the locale asks for it", arguments: [
        (0,    "00:00"),
        (1,    "00:01"),
        (540,  "09:00"),
        (719,  "11:59"),
        (720,  "12:00"),
        (780,  "13:00"),
        (960,  "16:00"),
        (965,  "16:05"),
        (1260, "21:00"),
        (1439, "23:59")
    ])
    func twentyFourHourFormatting(minutes: Int, expected: String) throws {
        let time = try #require(ClockTime(minutesFromMidnight: minutes))
        #expect(time.formatted(locale: Self.twentyFourHour) == expected)
    }

    // Proves the preference is actually read, rather than one branch being dead code.
    @Test("renders the same moment differently under each hour cycle")
    func respectsHourCycle() throws {
        let time = try #require(ClockTime(hour: 16, minute: 0))
        #expect(time.formatted(locale: Self.twelveHour) == "4:00 PM")
        #expect(time.formatted(locale: Self.twentyFourHour) == "16:00")
    }

    @Test("rejects times outside the day", arguments: [-1, -60, 1440, 2000])
    func rejectsOutOfRange(raw: Int) {
        #expect(ClockTime(minutesFromMidnight: raw) == nil)
    }

    @Test("accepts both ends of the day")
    func acceptsBounds() {
        #expect(ClockTime(minutesFromMidnight: 0) != nil)
        #expect(ClockTime(minutesFromMidnight: 1439) != nil)
    }

    @Test("builds from an hour and a minute")
    func hourMinuteInit() throws {
        let time = try #require(ClockTime(hour: 16, minute: 5))
        #expect(time.minutesFromMidnight == 965)

        #expect(ClockTime(hour: 24, minute: 0) == nil)
        #expect(ClockTime(hour: 12, minute: 60) == nil)
        #expect(ClockTime(hour: -1, minute: 0) == nil)
        #expect(ClockTime(hour: 0, minute: -1) == nil)
    }

    // This subtraction is what the day-window clamp is built from:
    //   left today = clamp(end − max(now, start), 0 … end − start)
    @Test("subtracting two clock times gives the span between them")
    func subtraction() throws {
        let now = try #require(ClockTime(hour: 14, minute: 40))   // 2:40 PM
        let end = try #require(ClockTime(hour: 21, minute: 0))    // 9:00 PM
        #expect(end - now == Minutes(380))
        #expect((end - now).formatted == "6h 20m")
    }

    @Test("a backwards span is negative")
    func backwardsSubtraction() throws {
        let start = try #require(ClockTime(hour: 9, minute: 0))
        let early = try #require(ClockTime(hour: 7, minute: 0))
        #expect(early - start == Minutes(-120))
    }

    @Test("the default window is twelve hours long")
    func windowLength() throws {
        let start = try #require(ClockTime(hour: 9, minute: 0))
        let end = try #require(ClockTime(hour: 21, minute: 0))
        #expect((end - start).formatted == "12h")
    }

    @Test("adding minutes moves forward within the day")
    func addition() throws {
        let start = try #require(ClockTime(hour: 16, minute: 0))
        #expect(start + Minutes(45) == ClockTime(hour: 16, minute: 45))
        #expect(start + Minutes.zero == start)
    }

    // Slots belong to a day. Wrapping past midnight would silently produce an early-morning
    // time that looks valid and sorts wrongly, so it fails instead.
    @Test("running past either end of the day returns nil rather than wrapping")
    func additionLeavesTheDay() throws {
        let late = try #require(ClockTime(hour: 23, minute: 30))
        #expect(late + Minutes(45) == nil)

        let early = try #require(ClockTime(hour: 0, minute: 15))
        #expect(early + Minutes(-30) == nil)
    }

    @Test("orders across the AM/PM boundary")
    func ordering() throws {
        let morning = try #require(ClockTime(hour: 9, minute: 0))
        let noon = try #require(ClockTime(hour: 12, minute: 0))
        let afternoon = try #require(ClockTime(hour: 16, minute: 0))
        let evening = try #require(ClockTime(hour: 21, minute: 0))

        #expect(morning < noon)
        #expect(noon < afternoon)
        #expect(afternoon < evening)
        #expect(!(evening < morning))
    }

    @Test("round-trips through Codable", arguments: [0, 540, 960, 1260, 1439])
    func codableRoundTrip(raw: Int) throws {
        let time = try #require(ClockTime(minutesFromMidnight: raw))
        let data = try JSONEncoder().encode(time)
        let decoded = try JSONDecoder().decode(ClockTime.self, from: data)
        #expect(decoded == time)
    }

    // Every clock literal that appears in meridian-spec.md, in the reference 12-hour form.
    @Test("renders every clock literal in the spec")
    func specConformance() throws {
        let slot = try #require(ClockTime(hour: 16, minute: 0))
        let windowStart = try #require(ClockTime(hour: 9, minute: 0))
        let windowEnd = try #require(ClockTime(hour: 21, minute: 0))

        #expect(slot.formatted(locale: Self.twelveHour) == "4:00 PM")         // chips, attribute rows
        #expect(windowStart.formatted(locale: Self.twelveHour) == "9:00 AM")  // default window
        #expect(windowEnd.formatted(locale: Self.twelveHour) == "9:00 PM")
    }
}

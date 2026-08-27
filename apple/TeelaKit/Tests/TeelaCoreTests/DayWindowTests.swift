//
//  DayWindowTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("DayWindow")
struct DayWindowTests {

    static let standard = DayWindow.standard   // 9:00 AM – 9:00 PM

    private static func at(_ hour: Int, _ minute: Int = 0) -> ClockTime {
        ClockTime(hour: hour, minute: minute)!
    }

    // The clamp is the whole design — meridian-spec.md "The day window":
    //   left today = clamp(end − max(now, start), 0 … end − start)
    @Test("clamps remaining time to the window", arguments: [
        (7,  0,  "12h"),      // before it opens — the full length, not 14h
        (8,  59, "12h"),      // still capped one minute out
        (9,  0,  "12h"),      // opens; the number must not drop on its own here
        (9,  1,  "11h 59m"),
        (14, 40, "6h 20m"),   // the reference moment on the Today frame
        (20, 30, "30m"),
        (20, 59, "1m"),
        (21, 0,  "0m"),       // closes; floors
        (23, 0,  "0m")        // stays floored
    ])
    func remaining(hour: Int, minute: Int, expected: String) {
        #expect(Self.standard.remaining(at: Self.at(hour, minute)).formatted == expected)
    }

    // The pair either side of 9:00 AM is the one that matters: an unclamped count would
    // read 14h at 7:00 and 12h at 9:00, dropping two hours while the user did nothing.
    @Test("does not lose time when the window opens")
    func noDropAtOpen() {
        #expect(Self.standard.remaining(at: Self.at(7, 0)) == Self.standard.remaining(at: Self.at(9, 0)))
    }

    @Test("is twelve hours long by default")
    func length() {
        #expect(Self.standard.length == Minutes(720))
        #expect(Self.standard.length.formatted == "12h")
    }

    @Test("reports whether it is open", arguments: [
        (8,  59, false),
        (9,  0,  true),    // inclusive at the start
        (14, 40, true),
        (20, 59, true),
        (21, 0,  false),   // exclusive at the end
        (23, 0,  false)
    ])
    func isOpen(hour: Int, minute: Int, expected: Bool) {
        #expect(Self.standard.isOpen(at: Self.at(hour, minute)) == expected)
    }

    // hasClosed is the second trigger for TaskState.missed, so its boundary is load-bearing.
    @Test("closes exactly at the end, not before", arguments: [
        (20, 59, false),
        (21, 0,  true),
        (21, 1,  true)
    ])
    func hasClosed(hour: Int, minute: Int, expected: Bool) {
        #expect(Self.standard.hasClosed(at: Self.at(hour, minute)) == expected)
    }

    @Test("open and closed are never both true")
    func openAndClosedAreExclusive() {
        for minute in stride(from: 0, to: 1440, by: 17) {
            let now = ClockTime(minutesFromMidnight: minute)!
            #expect(!(Self.standard.isOpen(at: now) && Self.standard.hasClosed(at: now)))
        }
    }

    @Test("rejects a window that does not move forward")
    func rejectsInvalidRange() {
        #expect(DayWindow(start: Self.at(21, 0), end: Self.at(9, 0)) == nil)
        #expect(DayWindow(start: Self.at(9, 0), end: Self.at(9, 0)) == nil)
        #expect(DayWindow(start: Self.at(9, 0), end: Self.at(9, 1)) != nil)
    }

    @Test("a custom window clamps the same way")
    func customWindow() throws {
        let short = try #require(DayWindow(start: Self.at(9, 0), end: Self.at(17, 0)))
        #expect(short.length.formatted == "8h")
        #expect(short.remaining(at: Self.at(7, 0)).formatted == "8h")
        #expect(short.remaining(at: Self.at(13, 0)).formatted == "4h")
        #expect(short.remaining(at: Self.at(18, 0)).formatted == "0m")
    }

    @Test("round-trips through Codable")
    func codableRoundTrip() throws {
        let data = try JSONEncoder().encode(Self.standard)
        #expect(try JSONDecoder().decode(DayWindow.self, from: data) == Self.standard)
    }
}

@Suite("WeekWindows")
struct WeekWindowsTests {

    // "The model carries all seven from day one — they default to identical, so it costs
    // nothing and nothing is thrown away later." — meridian-spec.md, Not yet designed.
    @Test("gives every weekday the standard window")
    func defaultsAreIdentical() {
        let windows = WeekWindows.standard
        for weekday in Weekday.allCases {
            #expect(windows[weekday] == .standard)
        }
    }

    @Test("changing one weekday leaves the others alone")
    func overrideIsIsolated() throws {
        var windows = WeekWindows.standard
        let lieIn = try #require(
            DayWindow(start: ClockTime(hour: 11, minute: 0)!, end: ClockTime(hour: 20, minute: 0)!)
        )
        windows[.saturday] = lieIn

        #expect(windows[.saturday] == lieIn)
        #expect(windows[.saturday].length.formatted == "9h")
        for weekday in Weekday.allCases where weekday != .saturday {
            #expect(windows[weekday] == .standard)
        }
    }

    @Test("can be built from a single non-standard window")
    func initEvery() throws {
        let short = try #require(
            DayWindow(start: ClockTime(hour: 9, minute: 0)!, end: ClockTime(hour: 17, minute: 0)!)
        )
        let windows = WeekWindows(every: short)
        #expect(Weekday.allCases.allSatisfy { windows[$0] == short })
    }

    @Test("round-trips through Codable")
    func codableRoundTrip() throws {
        var windows = WeekWindows.standard
        windows[.sunday] = DayWindow(
            start: ClockTime(hour: 10, minute: 30)!,
            end: ClockTime(hour: 19, minute: 0)!
        )!

        let data = try JSONEncoder().encode(windows)
        let decoded = try JSONDecoder().decode(WeekWindows.self, from: data)

        #expect(decoded == windows)
        #expect(decoded[.sunday].start == ClockTime(hour: 10, minute: 30))
        #expect(decoded[.monday] == .standard)
    }
}

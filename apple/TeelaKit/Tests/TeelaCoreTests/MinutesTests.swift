//
//  MinutesTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/22/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("Minutes")
struct MinutesTests {

    // The table is the specification. meridian-spec.md "Content rules" fixes these strings,
    // all four screens print them, and Kotlin will be written against this same table.
    @Test("formats per Content rules", arguments: [
        (0,    "0m"),
        (1,    "1m"),
        (45,   "45m"),
        (59,   "59m"),
        (60,   "1h"),        // no "0m" tail
        (61,   "1h 1m"),     // no leading zero on the minutes
        (85,   "1h 25m"),
        (120,  "2h"),
        (140,  "2h 20m"),
        (335,  "5h 35m"),
        (380,  "6h 20m"),
        (720,  "12h"),       // a full default day window
        (1440, "24h")
    ])
    func formatting(raw: Int, expected: String) {
        #expect(Minutes(raw).formatted == expected)
    }

    @Test("carries a minus below zero", arguments: [
        (-1,   "-1m"),
        (-40,  "-40m"),
        (-60,  "-1h"),
        (-105, "-1h 45m")
    ])
    func negativeFormatting(raw: Int, expected: String) {
        #expect(Minutes(raw).formatted == expected)
    }

    // The over-capacity readout prints "40m over today", never "leaves -40m today" — a minus
    // in a sentence reads as a rendering fault. The type keeps the sign; the view drops it.
    @Test("magnitude drops the sign for the over-capacity readout")
    func magnitude() {
        #expect(Minutes(-40).magnitude.formatted == "40m")
        #expect(Minutes(-105).magnitude.formatted == "1h 45m")
        #expect(Minutes(40).magnitude == Minutes(40))
        #expect(Minutes.zero.magnitude == .zero)
    }

    @Test("reports its sign")
    func isNegative() {
        #expect(Minutes(-1).isNegative)
        #expect(!Minutes.zero.isNegative)
        #expect(!Minutes(1).isNegative)
    }

    @Test("builds from hours and minutes")
    func hoursAndMinutes() {
        #expect(Minutes(hours: 2, minutes: 20) == Minutes(140))
        #expect(Minutes(hours: 12) == Minutes(720))
        #expect(Minutes(hours: 0, minutes: 45) == Minutes(45))
    }

    @Test("adds and subtracts")
    func arithmetic() {
        #expect(Minutes(45) + Minutes(40) == Minutes(85))
        #expect(Minutes(380) - Minutes(85) == Minutes(295))
        #expect(Minutes.zero == Minutes(0))
        #expect(Minutes(45) - Minutes(45) == .zero)
    }

    // 8:30 PM against a 9–9 window leaves 30m; adding a 45m task must run past zero rather
    // than clamp, because "40m over today" is the signal the whole readout exists to give.
    @Test("subtraction runs past zero rather than clamping")
    func subtractionGoesNegative() {
        #expect(Minutes(30) - Minutes(45) == Minutes(-15))
        #expect(Minutes.zero - Minutes(105) == Minutes(-105))
    }

    @Test("sums a sequence")
    func summing() {
        // The four Daily rows from the reference frame: 25 + 30 + 45 + 40.
        #expect([Minutes(25), Minutes(30), Minutes(45), Minutes(40)].sum() == Minutes(140))
        #expect([Minutes]().sum() == .zero)
        #expect([Minutes(45)].sum() == Minutes(45))
    }

    @Test("orders across zero")
    func ordering() {
        #expect(Minutes(-15) < Minutes.zero)
        #expect(Minutes.zero < Minutes(15))
        #expect(Minutes(45) < Minutes(85))
        #expect(Minutes(-105) < Minutes(-15))
    }

    // Persistence is coming; the wire format should stay boring.
    @Test("encodes as a bare number")
    func encodesBare() throws {
        let data = try JSONEncoder().encode(Minutes(45))
        #expect(String(decoding: data, as: UTF8.self) == "45")
    }

    @Test("round-trips through Codable", arguments: [0, 45, 140, 720, -105, 1440])
    func codableRoundTrip(raw: Int) throws {
        let value = Minutes(raw)
        let data = try JSONEncoder().encode(value)
        let decoded = try JSONDecoder().decode(Minutes.self, from: data)
        #expect(decoded == value)
    }

    // Every duration literal that appears in meridian-spec.md. If the spec changes, this
    // fails before anything else does.
    @Test("renders every duration literal in the spec")
    func specConformance() {
        #expect(Minutes(45).formatted == "45m")            // task row, both sheets
        #expect(Minutes(140).formatted == "2h 20m")        // Content rules example
        #expect(Minutes(85).formatted == "1h 25m")         // Today, "ahead"
        #expect(Minutes(380).formatted == "6h 20m")        // Today, "left today"
        #expect(Minutes(250).formatted == "4h 10m")        // sheets, "leaves"
        #expect(Minutes(720).formatted == "12h")           // window length, before it opens
        #expect(Minutes(90).formatted == "1h 30m")         // the day-window worked example
        #expect(Minutes(40).magnitude.formatted == "40m")  // over-capacity readout
    }
}

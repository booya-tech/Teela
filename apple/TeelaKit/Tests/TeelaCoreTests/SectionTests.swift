//
//  SectionTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("Section")
struct SectionTests {

    // "Three, fixed order: Daily, Anytime, Weekly." Declaration order is screen order, so
    // reordering the enum silently reorders the Today screen.
    @Test("keeps the spec's order")
    func fixedOrder() {
        #expect(Section.allCases == [.daily, .anytime, .weekly])
        #expect(Section.allCases.count == 3)
    }

    // "Do not generalise this into 'sections have an optional now-rule'. Two of the three
    // can never have one."
    @Test("only daily is time-bound", arguments: [
        (Section.daily,   true),
        (Section.anytime, false),
        (Section.weekly,  false)
    ])
    func isTimeBound(section: Section, expected: Bool) {
        #expect(section.isTimeBound == expected)
    }

    @Test("names itself for the group pill", arguments: [
        (Section.daily,   "Daily"),
        (Section.anytime, "Anytime"),
        (Section.weekly,  "Weekly")
    ])
    func name(section: Section, expected: String) {
        #expect(section.name == expected)
    }

    @Test("round-trips through Codable")
    func codableRoundTrip() throws {
        for section in Section.allCases {
            let data = try JSONEncoder().encode(section)
            #expect(try JSONDecoder().decode(Section.self, from: data) == section)
        }
    }
}

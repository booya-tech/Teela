//
//  PriorityTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import Testing
@testable import TeelaCore

@Suite("Priority")
struct PriorityTests {
    @Test("orders from low to urgent")
    func ordering() {
        #expect(Priority.low < Priority.normal)
        #expect(Priority.normal < Priority.high)
        #expect(Priority.high < Priority.urgent)
    }

    @Test("allCases is declared in ascending order")
    func allCasesAscending() {
        #expect(Priority.allCases == Priority.allCases.sorted())
    }
}

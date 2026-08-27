//
//  TaskLoadTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

// `TaskItem` is otherwise plain storage and goes untested on purpose. `load(on:)` is not —
// it filters and sums, and the Calendar screen's bar is drawn from it.
@Suite("TaskItem.load")
struct TaskLoadTests {

    static let third = CalendarDay(year: 2026, month: 8, day: 3)!
    static let fourth = CalendarDay(year: 2026, month: 8, day: 4)!

    private static func task(
        _ minutes: Int?,
        on day: CalendarDay? = third,
        section: Section = .daily,
        deleted: Bool = false
    ) -> TaskItem {
        TaskItem(
            title: "Draft launch email",
            section: section,
            day: day,
            duration: minutes.map(Minutes.init),
            deletedAt: deleted ? Date(timeIntervalSince1970: 0) : nil
        )
    }

    @Test("sums the durations on one day")
    func sumsTheDay() {
        // The reference frame's Daily rows: 25 + 30 + 45 + 40.
        let tasks = [Self.task(25), Self.task(30), Self.task(45), Self.task(40)]
        #expect(tasks.load(on: Self.third) == Minutes(140))
        #expect(tasks.load(on: Self.third).formatted == "2h 20m")
    }

    @Test("ignores other days")
    func filtersByDay() {
        let tasks = [Self.task(45), Self.task(30, on: Self.fourth), Self.task(40, on: nil)]
        #expect(tasks.load(on: Self.third).formatted == "45m")
        #expect(tasks.load(on: Self.fourth).formatted == "30m")
    }

    // Soft delete is the deletion model on both platforms — android-idiom.md promises undo
    // is "a field flip, not a resurrection", so every query has to filter deletedAt.
    @Test("ignores deleted tasks")
    func excludesDeleted() {
        let tasks = [Self.task(45), Self.task(120, deleted: true)]
        #expect(tasks.load(on: Self.third).formatted == "45m")
    }

    @Test("skips tasks with no duration")
    func skipsDurationless() {
        #expect([Self.task(nil), Self.task(45)].load(on: Self.third).formatted == "45m")
    }

    @Test("an empty day carries no load")
    func emptyDay() {
        #expect([TaskItem]().load(on: Self.third) == .zero)
        #expect([Self.task(45, on: Self.fourth)].load(on: Self.third) == .zero)
    }
}

//
//  TaskItemTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 9/1/26.
//

import Foundation
import Testing
@testable import TeelaCore

// TaskItem's own fields are plain storage and go untested, as TaskLoadTests says. Two things
// here are not: the round trip composes four custom encodings — CalendarDay as a date string,
// Minutes and ClockTime as bare numbers — and a sync layer will trust every one of them; and
// the samples must not vary between runs now that they carry a timestamp.
@Suite("TaskItem")
struct TaskItemTests {

    private static func roundTrip(_ task: TaskItem) throws -> TaskItem {
        let data = try JSONEncoder().encode(task)

        return try JSONDecoder().decode(TaskItem.self, from: data)
    }

    @Test("round-trips every field through Codable")
    func roundTripsFully() throws {
        let task = TaskItem(
            title: "Draft launch email",
            note: "Second pass",
            section: .daily,
            day: CalendarDay(year: 2026, month: 8, day: 3),
            slot: ClockTime(hour: 16, minute: 0),
            duration: Minutes(45),
            tag: Tag.deepWork.id,
            subtasks: [Subtask(title: "Outline")],
            completedAt: Date(timeIntervalSince1970: 1_785_000_000),
            deletedAt: nil,
            updatedAt: Date(timeIntervalSince1970: 1_785_000_500)
        )

        #expect(try Self.roundTrip(task) == task)
    }

    @Test("round-trips a task with every optional empty")
    func roundTripsSparse() throws {
        let task = TaskItem(title: "Call Dad", section: .anytime)

        #expect(try Self.roundTrip(task) == task)
    }

    @Test("carries updatedAt across the round trip")
    func preservesUpdatedAt() throws {
        let stamp = Date(timeIntervalSince1970: 1_785_000_042)
        let task = TaskItem(title: "Water the plants", section: .anytime, updatedAt: stamp)

        #expect(try Self.roundTrip(task).updatedAt == stamp)
    }

    @Test("stamps updatedAt when the caller does not")
    func defaultsUpdatedAt() {
        let before = Date()
        let task = TaskItem(title: "Morning pages", section: .daily)

        #expect(task.updatedAt >= before)
        #expect(task.updatedAt <= Date())
    }

    @Test("samples do not vary between runs")
    func samplesAreDeterministic() {
        #expect(TaskItem.samples == TaskItem.samples)
    }

    @Test("samples carry distinct timestamps")
    func samplesAreOrderable() {
        let stamps = TaskItem.samples.map(\.updatedAt)

        #expect(Set(stamps).count == stamps.count)
        #expect(stamps == stamps.sorted())
    }
}

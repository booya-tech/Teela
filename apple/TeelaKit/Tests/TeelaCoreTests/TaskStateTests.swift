//
//  TaskStateTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/27/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("TaskState")
struct TaskStateTests {

    static let window = DayWindow.standard          // 9:00 AM – 9:00 PM
    static let duringTheDay = ClockTime(hour: 14, minute: 40)!
    static let afterClose = ClockTime(hour: 23, minute: 0)!

    private static func task(
        section: Section = .daily,
        slot: (Int, Int)? = nil,
        done: Bool = false
    ) -> TaskItem {
        TaskItem(
            title: "Draft launch email",
            section: section,
            slot: slot.map { ClockTime(hour: $0.0, minute: $0.1)! },
            duration: Minutes(45),
            completedAt: done ? Date(timeIntervalSince1970: 0) : nil
        )
    }

    // meridian-spec.md "Task row": Open is ahead of now; Missed is past its slot **or past
    // the day window**, and still unchecked.
    @Test("a daily task ahead of its slot is open")
    func openAheadOfSlot() {
        #expect(Self.task(slot: (16, 0)).state(at: Self.duringTheDay, window: Self.window) == .open)
    }

    @Test("a daily task past its slot is missed")
    func missedPastSlot() {
        #expect(Self.task(slot: (13, 0)).state(at: Self.duringTheDay, window: Self.window) == .missed)
    }

    // The slot boundary: at exactly 2:40 PM a 2:40 PM task has not yet been missed.
    @Test("the slot boundary is inclusive")
    func slotBoundary() {
        #expect(Self.task(slot: (14, 40)).state(at: Self.duringTheDay, window: Self.window) == .open)
        #expect(Self.task(slot: (14, 39)).state(at: Self.duringTheDay, window: Self.window) == .missed)
    }

    // "A 4:00 PM task and a task with no slot at all both read as missed at 11:00 PM,
    // because the day the user defined is over either way."
    @Test("a slotless daily task is open until the window closes")
    func slotlessFollowsTheWindow() {
        let slotless = Self.task(slot: nil)
        #expect(slotless.state(at: Self.duringTheDay, window: Self.window) == .open)
        #expect(slotless.state(at: Self.afterClose, window: Self.window) == .missed)
    }

    @Test("closing the window misses a task whose slot has not arrived")
    func windowClosesOverSlot() {
        #expect(Self.task(slot: (16, 0)).state(at: Self.afterClose, window: Self.window) == .missed)
    }

    // "and still unchecked" — done is terminal, whichever missed trigger would have fired.
    @Test("done beats both missed triggers", arguments: [
        (13, 0),    // slot already behind now
        (16, 0)     // slot ahead, but the window will have closed
    ])
    func doneWins(hour: Int, minute: Int) {
        let finished = Self.task(slot: (hour, minute), done: true)
        #expect(finished.state(at: Self.duringTheDay, window: Self.window) == .done)
        #expect(finished.state(at: Self.afterClose, window: Self.window) == .done)
    }

    @Test("a done task with no slot is still done")
    func doneWithoutSlot() {
        #expect(Self.task(slot: nil, done: true).state(at: Self.afterClose, window: Self.window) == .done)
    }

    // "Only Daily rows can be missed. The other two sections have no slots, so there is
    // nothing for a row to be late against. A Missed row in Anytime or Weekly is a bug."
    @Test("only daily tasks can be missed", arguments: [Section.anytime, .weekly])
    func othersNeverMiss(section: Section) {
        // Even given a slot in the past and a closed window — both triggers at once.
        let task = Self.task(section: section, slot: (13, 0))
        #expect(task.state(at: Self.duringTheDay, window: Self.window) == .open)
        #expect(task.state(at: Self.afterClose, window: Self.window) == .open)
    }

    @Test("non-daily tasks can still be completed", arguments: [Section.anytime, .weekly])
    func othersCanBeDone(section: Section) {
        #expect(Self.task(section: section, done: true).state(at: Self.afterClose, window: Self.window) == .done)
    }

    // A shorter window closes earlier, so the same task reads differently under each.
    @Test("the window in force decides when the day is over")
    func windowIsInjected() throws {
        let short = try #require(
            DayWindow(start: ClockTime(hour: 9, minute: 0)!, end: ClockTime(hour: 17, minute: 0)!)
        )
        let evening = ClockTime(hour: 18, minute: 0)!
        let slotless = Self.task(slot: nil)

        #expect(slotless.state(at: evening, window: Self.window) == .open)     // 9–9 still open
        #expect(slotless.state(at: evening, window: short) == .missed)         // 9–17 has closed
    }

    @Test("isDone follows completedAt")
    func isDoneMirrorsTimestamp() {
        #expect(!Self.task().isDone)
        #expect(Self.task(done: true).isDone)
    }
}

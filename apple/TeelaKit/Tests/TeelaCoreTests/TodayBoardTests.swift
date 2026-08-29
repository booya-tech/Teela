//
//  TodayBoardTests.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

import Foundation
import Testing
@testable import TeelaCore

@Suite("TodayBoard")
struct TodayBoardTests {

    static let day = CalendarDay.sampleDay              // Monday 3 August 2026
    static let window = DayWindow.standard              // 9:00 AM – 9:00 PM
    static let afternoon = ClockTime(hour: 14, minute: 40)!
    static let night = ClockTime(hour: 23, minute: 0)!

    // Fixed Gregorian/UTC — the weekday must not depend on where the test runs.
    static let utc: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return calendar
    }()

    private static func board(
        tasks: [TaskItem] = TaskItem.samples,
        at now: ClockTime = afternoon,
        window: DayWindow = window
    ) -> TodayBoard {
        todayBoard(
            tasks: tasks,
            tags: Tag.samples,
            now: now,
            today: day,
            window: window,
            calendar: utc
        )
    }

    private static func daily(_ board: TodayBoard) -> (spent: [TodayBoard.Row], ahead: [TodayBoard.Row], rule: Bool) {
        guard case let .daily(spent, ahead, rule) = board.groups[0].body else {
            return ([], [], false)
        }
        return (spent, ahead, rule)
    }

    // MARK: the frame

    // The whole reference frame in one assertion. If this passes, the projection agrees with
    // the design; everything below it is a detail of that agreement.
    @Test("reproduces the Today frame at 2:40 PM")
    func referenceFrame() {
        let board = Self.board()
        let split = Self.daily(board)

        #expect(board.weekday == .monday)
        #expect(board.day.formatted == "3 August")

        #expect(board.readout == .open(ahead: Minutes(85), left: Minutes(380)))
        if case let .open(ahead, left) = board.readout {
            #expect(ahead.formatted == "1h 25m")
            #expect(left.formatted == "6h 20m")
        }

        #expect(board.groups.map(\.section) == [.daily, .anytime, .weekly])
        #expect(board.groups.map(\.unchecked) == [3, 2, 0])

        #expect(split.spent.map(\.title) == ["Morning pages", "Review Nadia's pull request"])
        #expect(split.ahead.map(\.title) == ["Draft launch email", "Pick up prescription"])
        #expect(split.rule)

        #expect(board.groups[1].body == .rows(board.groups[1].rows))
        #expect(board.groups[2].body == .empty)
    }

    @Test("carries the three states onto its rows")
    func rowStates() {
        let split = Self.daily(Self.board())
        #expect(split.spent.map(\.state) == [.done, .missed])
        #expect(split.ahead.map(\.state) == [.open, .open])
    }

    @Test("resolves tag names so the view never sees an id")
    func tagNames() {
        let split = Self.daily(Self.board())
        #expect(split.spent.map(\.tagName) == ["Personal", "Work"])
        #expect(split.ahead.map(\.tagName) == ["Deep work", "Errands"])
    }

    @Test("leaves tagName nil when the tag is unknown")
    func danglingTag() {
        var orphan = TaskItem.samples[2]
        orphan.tag = UUID()
        let split = Self.daily(Self.board(tasks: [orphan]))
        #expect(split.ahead.first?.tagName == nil)
    }

    // MARK: ahead

    // Both header numbers answer "what's left?" — finishing work early has to move the left
    // one, or it is measuring booked time rather than demand.
    @Test("ahead drops when a task below the rule is completed")
    func completingAheadLowersDemand() {
        var tasks = TaskItem.samples
        tasks[2].completedAt = Date(timeIntervalSince1970: 1_785_000_000)   // Draft launch email, 45m

        let board = Self.board(tasks: tasks)
        #expect(board.readout == .open(ahead: Minutes(40), left: Minutes(380)))
        #expect(board.groups[0].unchecked == 2)
    }

    @Test("ahead ignores spent rows entirely")
    func aheadExcludesSpent() {
        // 25m done + 30m missed sit above the rule and must not reach the header.
        #expect(Self.board().readout == .open(ahead: Minutes(85), left: Minutes(380)))
    }

    @Test("ahead is zero when everything below the rule is done")
    func aheadCanEmpty() {
        var tasks = TaskItem.samples
        tasks[2].completedAt = Date(timeIntervalSince1970: 1_785_000_000)
        tasks[3].completedAt = Date(timeIntervalSince1970: 1_785_000_000)

        #expect(Self.board(tasks: tasks).readout == .open(ahead: .zero, left: Minutes(380)))
    }

    // MARK: placement and order

    @Test("a slotless daily task sits below the rule while the window is open")
    func slotlessIsAhead() {
        let split = Self.daily(Self.board())
        #expect(split.ahead.contains { $0.title == "Pick up prescription" && $0.slot == nil })
    }

    @Test("sorts by slot, slotless last", arguments: [
        ClockTime(hour: 9, minute: 5)!,     // nothing spent yet
        ClockTime(hour: 14, minute: 40)!,   // the reference moment
        ClockTime(hour: 20, minute: 0)!     // everything slotted is behind now
    ])
    func sortOrder(now: ClockTime) {
        let split = Self.daily(Self.board(at: now))

        for block in [split.spent, split.ahead] {
            let slots = block.compactMap(\.slot)
            #expect(slots == slots.sorted(), "slotted rows out of order")

            let firstSlotless = block.firstIndex { $0.slot == nil }
            if let firstSlotless {
                #expect(block[firstSlotless...].allSatisfy { $0.slot == nil }, "slotless row before a slotted one")
            }
        }
    }

    @Test("moves rows above the rule as the day passes")
    func rulePosition() {
        #expect(Self.daily(Self.board(at: ClockTime(hour: 9, minute: 5)!)).spent.isEmpty)
        #expect(Self.daily(Self.board(at: ClockTime(hour: 10, minute: 0)!)).spent.count == 1)
        #expect(Self.daily(Self.board(at: ClockTime(hour: 14, minute: 40)!)).spent.count == 2)
        #expect(Self.daily(Self.board(at: ClockTime(hour: 17, minute: 0)!)).spent.count == 3)
    }

    // MARK: the day closing

    @Test("drops the rule and spends the whole card once the window closes")
    func dayClosed() {
        let board = Self.board(at: Self.night)
        let split = Self.daily(board)

        #expect(!split.rule)
        #expect(split.ahead.isEmpty)
        #expect(split.spent.count == 4)
    }

    // "Day's done · 3 left" — three unchecked Daily rows, not the whole screen. Anytime and
    // Weekly were never bound to the day.
    @Test("replaces the readout rather than printing zero")
    func closedReadout() {
        #expect(Self.board(at: Self.night).readout == .closed(unchecked: 3))
    }

    @Test("says Day's done with nothing left when every daily row is checked")
    func closedAndFinished() {
        var tasks = TaskItem.samples
        for index in tasks.indices where tasks[index].section == .daily {
            tasks[index].completedAt = Date(timeIntervalSince1970: 1_785_000_000)
        }
        #expect(Self.board(tasks: tasks, at: Self.night).readout == .closed(unchecked: 0))
    }

    @Test("misses every unchecked daily row once the day is over")
    func everythingMissed() {
        let split = Self.daily(Self.board(at: Self.night))
        #expect(split.spent.filter { $0.state == .missed }.count == 3)
        #expect(split.spent.filter { $0.state == .done }.count == 1)
    }

    @Test("leaves anytime and weekly untouched by the day closing")
    func otherSectionsSurviveTheDay() {
        let board = Self.board(at: Self.night)
        #expect(board.groups[1].unchecked == 2)
        #expect(board.groups[1].rows.allSatisfy { $0.state == .open })
    }

    // MARK: filtering

    @Test("shows only today's daily tasks")
    func filtersByDay() {
        var tomorrow = TaskItem.samples[2]
        tomorrow.day = CalendarDay(year: 2026, month: 8, day: 4)

        let split = Self.daily(Self.board(tasks: [TaskItem.samples[1], tomorrow]))
        #expect(split.spent.map(\.title) == ["Review Nadia's pull request"])
        #expect(split.ahead.isEmpty)
    }

    @Test("hides deleted tasks in every section")
    func hidesDeleted() {
        var tasks = TaskItem.samples
        tasks[2].deletedAt = Date(timeIntervalSince1970: 1_785_000_000)   // daily
        tasks[4].deletedAt = Date(timeIntervalSince1970: 1_785_000_000)   // anytime

        let board = Self.board(tasks: tasks)
        #expect(Self.daily(board).ahead.map(\.title) == ["Pick up prescription"])
        #expect(board.groups[1].unchecked == 1)
    }

    @Test("keeps a daily task with no day off the board")
    func daylessDailyIsHidden() {
        var floating = TaskItem.samples[2]
        floating.day = nil

        let split = Self.daily(Self.board(tasks: [floating]))
        #expect(split.spent.isEmpty)
        #expect(split.ahead.isEmpty)
    }

    // MARK: groups

    @Test("always returns three groups in the spec's order")
    func groupsAreFixed() {
        for now in [ClockTime(hour: 7, minute: 0)!, Self.afternoon, Self.night] {
            #expect(Self.board(at: now).groups.map(\.section) == [.daily, .anytime, .weekly])
        }
        #expect(Self.board(tasks: []).groups.count == 3)
    }

    // An empty group and a finished group both report zero, but they are not the same shape:
    // empty draws the dashed row, finished draws struck-through rows.
    @Test("tells an empty group apart from a finished one")
    func emptyVersusFinished() {
        var finished = TaskItem.samples[4]                                  // anytime
        finished.completedAt = Date(timeIntervalSince1970: 1_785_000_000)

        let board = Self.board(tasks: [finished])
        #expect(board.groups[1].unchecked == 0)
        #expect(board.groups[1].body != .empty)
        #expect(board.groups[2].unchecked == 0)
        #expect(board.groups[2].body == .empty)
    }

    @Test("gives an all-empty board three empty groups")
    func nothingAtAll() {
        let board = Self.board(tasks: [])
        #expect(board.groups.allSatisfy { $0.body == .empty && $0.unchecked == 0 })
        #expect(board.readout == .open(ahead: .zero, left: Minutes(380)))
    }

    // MARK: window

    @Test("takes remaining time from the window it is given")
    func windowIsInjected() throws {
        let short = try #require(
            DayWindow(start: ClockTime(hour: 9, minute: 0)!, end: ClockTime(hour: 17, minute: 0)!)
        )
        let board = Self.board(at: ClockTime(hour: 14, minute: 40)!, window: short)
        #expect(board.readout == .open(ahead: Minutes(85), left: Minutes(140)))
    }

    @Test("holds remaining at the full window before it opens")
    func beforeTheWindowOpens() {
        // Nothing is spent yet, so every daily row is ahead — but `Morning pages` is already
        // done, so its 25m stays out of the demand figure. 30 + 45 + 40.
        let board = Self.board(at: ClockTime(hour: 7, minute: 0)!)
        #expect(board.readout == .open(ahead: Minutes(115), left: Minutes(720)))
        #expect(Self.daily(board).spent.isEmpty)
    }
}

// A small convenience so tests can read rows out of any body shape.
private extension TodayBoard.Group {
    var rows: [TodayBoard.Row] {
        switch body {
        case .empty: []
        case let .rows(rows): rows
        case let .daily(spent, ahead, _): spent + ahead
        }
    }
}

//
//  TodayBoard.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

import Foundation

/// Everything the Today screen draws, worked out from tasks that store none of it.
///
/// The nested types are load-bearing, not tidiness: `Group` and `Row` at module scope would
/// collide with `SwiftUI.Group` in the view layer — the same trap that produced `Minutes`
/// instead of `Duration` and `TaskItem` instead of `Task`. Do not flatten them.
public struct TodayBoard: Equatable, Sendable {
    public let day: CalendarDay
    public let weekday: Weekday
    public let readout: Readout
    public let groups: [Group]

    public enum Readout: Equatable, Sendable {
        case open(ahead: Minutes, left: Minutes)
        case closed(unchecked: Int)
    }

    public struct Group: Equatable, Sendable, Identifiable {
        public let section: Section
        /// Still unchecked. Zero means the view omits the count — `WEEKLY`, not `WEEKLY · 0`.
        public let unchecked: Int
        public let body: Body

        public var id: Section { section }
    }

    /// Only `.daily` can carry a now-rule. Two of the three sections never can, so the spec's
    /// warning against generalising is structural here rather than a convention.
    public enum Body: Equatable, Sendable {
        case empty
        case rows([Row])
        case daily(spent: [Row], ahead: [Row], showsNowRule: Bool)
    }

    public struct Row: Equatable, Sendable, Identifiable {
        public let id: UUID
        public let title: String
        public let tagName: String?
        public let duration: Minutes?
        public let slot: ClockTime?
        public let state: TaskState
    }
}

public func todayBoard(
    tasks: [TaskItem],
    tags: [Tag],
    now: ClockTime,
    today: CalendarDay,
    window: DayWindow,
    calendar: Calendar = .current
) -> TodayBoard {
    let names = Dictionary(tags.map { ($0.id, $0.name) }, uniquingKeysWith: { first, _ in first })
    let live = tasks.filter { !$0.isDeleted }
    let dayIsOver = window.hasClosed(at: now)
    
    func row(_ task: TaskItem) -> TodayBoard.Row {
        TodayBoard.Row(
            id: task.id,
            title: task.title,
            tagName: task.tag.flatMap { names[$0] },
            duration: task.duration,
            slot: task.slot,
            state: task.state(
                at: now,
                window: window)
        )
    }
    
    // Swift's sort is not stable, so ties fall back to the original position. Slotless rows
    // sort last within their block.
    func bySlot(_ rows: [TodayBoard.Row]) -> [TodayBoard.Row] {
        rows.enumerated()
            .sorted { lhs, rhs in
                switch (lhs.element.slot, rhs.element.slot) {
                case let (l?, r?): l == r ? lhs.offset < rhs.offset : l < r
                case (_?, nil): true
                case (nil, _?): false
                case (nil, nil): lhs.offset < rhs.offset
                }
            }
            .map(\.element)
    }
    
    func group(_ section: Section) -> TodayBoard.Group {
        // Daily is pinned to a date. Anytime and Weekly have nothing to filter on, so every
        // undeleted task shows — a list that only grows. Undesigned; see meridian-spec.md 8.
        let rows = live
            .filter { $0.section == section && (section != .daily || $0.day == today) }
            .map(row)
        
        var body: TodayBoard.Body = .empty
        
        if !rows.isEmpty {
            if section != .daily {
                body = .rows(rows)
            } else if dayIsOver {
                // The card becomes one continuous spent surface and the rule is not drawn.
                body = .daily(spent: bySlot(rows), ahead: [], showsNowRule: false)
            } else {
                let isSpent = { (row: TodayBoard.Row) in row.slot.map { $0 < now } ?? false }
                body = .daily(
                    spent: bySlot(rows.filter(isSpent)),
                    ahead: bySlot(rows.filter { !isSpent($0) }),
                    showsNowRule: true
                )
            }
        }
        
        return TodayBoard.Group(
            section: section,
            unchecked: rows.filter { $0.state != .done }.count,
            body: body
        )
    }
    
    let groups = Section.allCases.map(group)

    // Both header numbers describe the day, so both come from Daily alone — Anytime and
    // Weekly were never bound to it.
    let daily = groups.first { $0.section == .daily }

    let aheadRows: [TodayBoard.Row] = {
        guard case let .daily(_, ahead, _) = daily?.body else { return [] }

        return ahead
    }()

    // `ahead` is demand, so completed work stops counting — the same direction the pill count
    // moves. `left` is pure clock and never subtracts planned work.
    let readout: TodayBoard.Readout = dayIsOver
        ? .closed(unchecked: daily?.unchecked ?? 0)
        : .open(
            ahead: aheadRows.filter { $0.state != .done }.compactMap(\.duration).sum(),
            left: window.remaining(at: now)
        )

    return TodayBoard(
        day: today,
        // A valid CalendarDay always resolves in a Gregorian-like calendar; the fallback
        // exists only because `weekday(in:)` is failable, not because it is reachable.
        weekday: today.weekday(in: calendar) ?? .monday,
        readout: readout,
        groups: groups
    )
}

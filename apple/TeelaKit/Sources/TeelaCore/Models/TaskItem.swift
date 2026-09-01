//
//  TaskItem.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

/// Named `TaskItem` rather than `Task` so it cannot collide with the concurrency type.
public struct TaskItem: Identifiable, Hashable, Sendable, Codable {
    public let id: UUID
    public var title: String
    public var note: String?
    public var section: Section
    public var day: CalendarDay?
    public var slot: ClockTime?
    public var duration: Minutes?
    public var tag: Tag.ID?
    public var subtasks: [Subtask]
    public var completedAt: Date?
    public var deletedAt: Date?

    /// Lets a later sync layer tell which of two versions of the same `id` is newer.
    public var updatedAt: Date

    public init(
        id: UUID = UUID(),
        title: String,
        note: String? = nil,
        section: Section,
        day: CalendarDay? = nil,
        slot: ClockTime? = nil,
        duration: Minutes? = nil,
        tag: Tag.ID? = nil,
        subtasks: [Subtask] = [],
        completedAt: Date? = nil,
        deletedAt: Date? = nil,
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.note = note
        self.section = section
        self.day = day
        self.slot = slot
        self.duration = duration
        self.tag = tag
        self.subtasks = subtasks
        self.completedAt = completedAt
        self.deletedAt = deletedAt
        self.updatedAt = updatedAt
    }

    public var isDone: Bool { completedAt != nil }

    public var isDeleted: Bool { deletedAt != nil }
}

extension Sequence where Element == TaskItem {
    /// A day's load is the sum of its durations. Deliberately no `isFull` — that needs a
    /// capacity number the spec has not designed. See meridian-spec.md 6.4.
    ///
    /// Only `.daily` counts. Anytime and Weekly can carry a `day`, but the spec gives it no
    /// meaning there — the same way they can carry a `slot` that `state(at:window:)` ignores.
    /// Guarding at the read site rather than making the field unrepresentable, because
    /// Weekly's week-scoping is undesigned and the shape would be a guess.
    public func load(on day: CalendarDay) -> Minutes {
        lazy.filter { $0.section == .daily && $0.day == day && !$0.isDeleted }
            .compactMap(\.duration)
            .sum()
    }
}

//
//  Samples.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/29/26.
//

import Foundation

// The six tasks drawn on the Today reference frame, so tests and previews assert against the
// design rather than against invented data. DEBUG-only — sample data in a domain module has a
// habit of reaching production.
#if DEBUG

public extension Tag {
    static let personal = Tag(id: id(1), name: "Personal")
    static let work     = Tag(id: id(2), name: "Work")
    static let deepWork = Tag(id: id(3), name: "Deep work")
    static let errands  = Tag(id: id(4), name: "Errands")
    static let home     = Tag(id: id(5), name: "Home")

    static let samples: [Tag] = [.personal, .work, .deepWork, .errands, .home]

    private static func id(_ n: Int) -> UUID {
        UUID(uuidString: "00000000-0000-0000-0000-\(String(format: "%012d", n))")!
    }
}

public extension CalendarDay {
    /// 3 August 2026 — a Monday, which is what the frame's eyebrow reads.
    static let sampleDay = CalendarDay(year: 2026, month: 8, day: 3)!
}

public extension TaskItem {
    /// Slots are fixed so the frame reproduces exactly at 2:40 PM: two rows spent, two ahead,
    /// `1h 25m` of unchecked work below the rule.
    static let samples: [TaskItem] = [
        TaskItem(
            id: id(1),
            title: "Morning pages",
            section: .daily,
            day: .sampleDay,
            slot: ClockTime(hour: 9, minute: 30),
            duration: Minutes(25),
            tag: Tag.personal.id,
            completedAt: Date(timeIntervalSince1970: 1_785_000_000),
            updatedAt: updated(1)
        ),
        TaskItem(
            id: id(2),
            title: "Review Nadia's pull request",
            section: .daily,
            day: .sampleDay,
            slot: ClockTime(hour: 13, minute: 0),
            duration: Minutes(30),
            tag: Tag.work.id,
            updatedAt: updated(2)
        ),
        TaskItem(
            id: id(3),
            title: "Draft launch email",
            section: .daily,
            day: .sampleDay,
            slot: ClockTime(hour: 16, minute: 0),
            duration: Minutes(45),
            tag: Tag.deepWork.id,
            updatedAt: updated(3)
        ),
        // No slot on purpose — an errand you run when you get to it. Sits below the rule while
        // the window is open, and is missed once it closes.
        TaskItem(
            id: id(4),
            title: "Pick up prescription",
            section: .daily,
            day: .sampleDay,
            duration: Minutes(40),
            tag: Tag.errands.id,
            updatedAt: updated(4)
        ),
        TaskItem(
            id: id(5),
            title: "Call Dad",
            section: .anytime,
            duration: Minutes(30),
            tag: Tag.personal.id,
            updatedAt: updated(5)
        ),
        TaskItem(
            id: id(6),
            title: "Water the plants",
            section: .anytime,
            duration: Minutes(15),
            tag: Tag.home.id,
            updatedAt: updated(6)
        )
    ]

    private static func id(_ n: Int) -> UUID {
        UUID(uuidString: "11111111-0000-0000-0000-\(String(format: "%012d", n))")!
    }

    /// Fixed and distinct, so a sample never varies between runs and the six stay orderable.
    private static func updated(_ n: Int) -> Date {
        Date(timeIntervalSince1970: 1_785_000_000 + TimeInterval(n))
    }
}

#endif

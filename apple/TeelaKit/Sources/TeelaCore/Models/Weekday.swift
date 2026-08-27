//
//  Weekday.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

/// Monday-first, matching ISO-8601 and the Calendar screen's `M T W T F S S` strip.
/// Foundation's `Calendar` numbers weekdays Sunday-first, so conversion is explicit
/// in both directions rather than implied by the raw value.
public enum Weekday: Int, CaseIterable, Codable, Sendable, Comparable, Identifiable {
    case monday = 1
    case tuesday, wednesday, thursday, friday, saturday, sunday
    
    public var id: Int { rawValue }
    
    public static func < (lhs: Weekday, rhs: Weekday) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    /// `Calendar.component(.weekday, ...)` returns 1 for Sunday through 7 for Saturday.
    public init?(calendarWeekday: Int) {
        switch calendarWeekday {
        case 1: self = .sunday
        case 2...7: self.init(rawValue: calendarWeekday - 1)
        default: return nil
        }
    }
    
    public var calendarWeekday: Int {
        self == .sunday ? 1 : rawValue + 1
    }
}

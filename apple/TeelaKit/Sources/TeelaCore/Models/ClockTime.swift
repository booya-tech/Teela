//
//  ClockTime.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/23/26.
//

import Foundation

/// A moment within a single day, held as minutes from midnight. The storage type for the
/// day window — meridian-spec.md keeps a window as two clock times, never a start plus a
/// length.
public struct ClockTime: Hashable, Sendable, Comparable {
    private static let minutesPerday = 1440 // 24 hours
    
    public let minutesFromMidnight: Int
    
    public init?(minutesFromMidnight: Int) {
        guard (0..<Self.minutesPerday).contains(minutesFromMidnight) else { return nil }
        
        self.minutesFromMidnight = minutesFromMidnight
    }
    
    public init?(hour: Int, minute: Int) {
        guard (0..<24).contains(hour), (0..<60).contains(minute) else { return nil }
        
        self.init(minutesFromMidnight: hour * 60 + minute)
    }
    
    /// Fails rather than wrapping. A wrap would turn 11:30 PM plus 45m init 12:15 AM
    /// a value that looks valid and sorts to the top of the day.
    public static func + (lhs: ClockTime, rhs: Minutes) -> ClockTime? {
        ClockTime(minutesFromMidnight: lhs.minutesFromMidnight + rhs.rawValue)
    }
    
    public static func - (lhs: ClockTime, rhs: ClockTime) -> Minutes {
        Minutes(lhs.minutesFromMidnight - rhs.minutesFromMidnight)
    }
    
    public static func < (lhs: ClockTime, rhs: ClockTime) -> Bool {
        lhs.minutesFromMidnight < rhs.minutesFromMidnight
    }
    
    /// Built by hand rather than through `DateFormatter`: the spec fixes the shape, and ICU
    /// output shifts between OS versions. Only the 12-vs-24 preference comes from the locale.
    public func formatted(locale: Locale = .autoupdatingCurrent) -> String {
        let hour = minutesFromMidnight / 60
        let minute = String(format: "%02d", minutesFromMidnight % 60)
        
        guard locale.usesTwentyFourHourClock else {
            let twelve = hour % 12 == 0 ? 12 : hour % 12
            return "\(twelve):\(minute) \(hour < 12 ? "AM" : "PM")"
        }
        
        return "\(String(format: "%02d", hour)):\(minute)"
    }
}

/// Routed through the failable init so a corrupt value on disk fails loudly instead of
/// becoming a ClockTime that formats as nonsense. Synthesised Codable would assing diretly
/// and skip the check
extension ClockTime: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        let raw = try container.decode(Int.self)
        
        guard let value = ClockTime(minutesFromMidnight: raw) else {
            throw DecodingError.dataCorruptedError(in: container, debugDescription: "\(raw) is not a minute of the day (expected 0..<1440)")
        }
        
        self = value
    }
    
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(minutesFromMidnight)
    }
}

private extension Locale {
    var usesTwentyFourHourClock: Bool {
        switch hourCycle {
        case .zeroToTwentyThree, .oneToTwentyFour:
            true
        default: false
        }
    }
}

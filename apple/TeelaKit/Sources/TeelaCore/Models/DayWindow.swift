//
//  DayWindow.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

public struct DayWindow: Hashable, Sendable, Codable {
    public let start: ClockTime
    public let end: ClockTime
    
    public init?(start: ClockTime, end: ClockTime) {
        guard start < end else { return nil }
        
        self.start = start
        self.end = end
    }
    
    public static let standard = DayWindow(
        start: ClockTime(hour: 9, minute: 0)!,
        end: ClockTime(hour: 21, minute: 0)!
    )!
    
    public var length: Minutes { end - start }
    
    public func isOpen(at now: ClockTime) -> Bool { now >= start && now < end }
    
    public func hasClosed(at now: ClockTime) -> Bool { now >= end }
    
    /// `clamp(end − max(now, start), 0 … length)`.
    ///
    /// The clamp is the whole design. Before the window opens this returns the full length
    /// rather than counting the hours the user declared off — otherwise the number would
    /// drop by itself the moment the window opened. After it closes, it floors at zero.
    public func remaining(at now: ClockTime) -> Minutes {
        if now <= start { return length }
        if now >= end { return .zero }
        
        return end - now
    }
}

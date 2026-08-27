//
//  WeekWindows.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

/// Seven windows, one per weekday. All seven exist from day one and default to identical,
/// so per-weekday editing costs nothing to add later and nothing is thrown away.
public struct WeekWindows: Hashable, Sendable, Codable {
    private var windows: [Weekday: DayWindow]
    
    public init(every window: DayWindow = .standard) {
        self.windows = Dictionary(uniqueKeysWithValues: Weekday.allCases.map { ($0, window) })
    }
    
    public static let standard = WeekWindows()
    
    public subscript(weekday: Weekday) -> DayWindow {
        get { windows[weekday] ?? .standard }
        set { windows[weekday] = newValue }
    }
}

//
//  TaskState.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

public enum TaskState: String, CaseIterable, Sendable, Codable {
    case open
    case done
    case missed
}

extension TaskItem {
    public func state(at now: ClockTime, window: DayWindow) -> TaskState {
        if isDone { return .done }
        
        guard section.isTimeBound else { return .open }
        
        if window.hasClosed(at: now) { return .missed }
        
        if let slot, slot < now { return .missed }
        
        return .open
    }
}

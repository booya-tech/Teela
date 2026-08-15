//
//  Priority.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/9/26.
//

import Foundation

public enum Priority: Int, CaseIterable, Codable, Sendable, Comparable, Identifiable {
    case low = 0
    case normal = 1
    case high = 2
    case urgent = 3

    public var id: Int { rawValue }

    public static func < (lhs: Priority, rhs: Priority) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

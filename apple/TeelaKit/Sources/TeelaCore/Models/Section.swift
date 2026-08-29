//
//  Section.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

/// Three, in this order, always. Declaration order is the screen order.
public enum Section: String, CaseIterable, Codable, Sendable, Identifiable {
    case daily
    case anytime
    case weekly
    
    public var id: String { rawValue }
    
    /// Only Daily has slots, so only Daily can be spent, split by the now-rule, or missed.
    /// This is not "sections have an optional now-rule" — two of the three never can.
    public var isTimeBound: Bool { self == .daily }
    
    /// Views uppercase this themselves; the eyebrow type style already carries `.uppercase`.
    public var name: String { rawValue.capitalized }    
}

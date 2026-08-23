//
//  Minutes.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/23/26.
//

import Foundation

public struct Minutes: Hashable, Sendable, Comparable, AdditiveArithmetic {
    public let rawValue: Int
    
    public init(_ rawValue: Int) {
        self.rawValue = rawValue
    }
    
    public init(hours: Int, minutes: Int = 0) {
        self.rawValue = hours * 60 + minutes
    }
    
    public static let zero = Minutes(0)
    
    public var magnitude: Minutes { Minutes(abs(rawValue)) }
    
    public var isNegative: Bool { rawValue < 0 }
    
    public var formatted: String {
        let total = abs(rawValue)
        let hours = total / 60
        let minutes = total % 60
        
        let body = if hours > 0 {
            minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        } else {
            "\(minutes)m"
        }
        
        return isNegative ? "-\(body)" : body
    }
    
    public static func < (lhs: Minutes, rhs: Minutes) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
    
    public static func + (lhs: Minutes, rhs: Minutes) -> Minutes {
        Minutes(lhs.rawValue + rhs.rawValue)
    }
    
    public static func - (lhs: Minutes, rhs: Minutes) -> Minutes {
        Minutes(lhs.rawValue - rhs.rawValue)
    }
}

extension Minutes: Codable {
    public init(from decoder: any Decoder) throws {
        let container = try decoder.singleValueContainer()
        self.init(try container.decode(Int.self))
    }
    
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(rawValue)
    }
}

extension Sequence where Element == Minutes {
    public func sum() -> Minutes {
        reduce(.zero, +)
    }
}

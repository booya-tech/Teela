//
//  Subtask.swift
//  TeelaKit
//
//  Created by Panachai Sulsaksakul on 8/25/26.
//

import Foundation

public struct Subtask: Identifiable, Hashable, Sendable, Codable {
    public let id: UUID
    public var title: String
    public var isDone: Bool
    
    public init(id: UUID = UUID(), title: String, isDone: Bool = false) {
        self.id = id
        self.title = title
        self.isDone = isDone
    }
}

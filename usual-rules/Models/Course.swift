//
//  Course.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@Model
final class Course {
    var id: UUID
    var name: String
    var location: String
    var defaultTee: String
    var createdAt: Date
    
    @Relationship(deleteRule: .cascade)
    var holes: [Hole]
    
    init(
        id: UUID = UUID(),
        name: String,
        location: String,
        defaultTee: String = "Green",
        createdAt: Date = Date(),
        holes: [Hole] = []
    ) {
        self.id = id
        self.name = name
        self.location = location
        self.defaultTee = defaultTee
        self.createdAt = createdAt
        self.holes = holes
    }
}


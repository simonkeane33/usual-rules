//
//  Player.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@Model
final class Player {
    @Attribute(.unique) var id: UUID
    var name: String
    var handicap: Double
    var createdAt: Date
    var lastPlayedAt: Date?
    var gamesPlayed: Int
    var totalWinnings: Double
    var isGuest: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        handicap: Double = 0.0,
        createdAt: Date = Date(),
        lastPlayedAt: Date? = nil,
        gamesPlayed: Int = 0,
        totalWinnings: Double = 0.0,
        isGuest: Bool = false
    ) {
        self.id = id
        self.name = name
        self.handicap = handicap
        self.createdAt = createdAt
        self.lastPlayedAt = lastPlayedAt
        self.gamesPlayed = gamesPlayed
        self.totalWinnings = totalWinnings
        self.isGuest = isGuest
    }
    
    // Validation helpers
    func isValidName() -> Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    func isValidHandicap() -> Bool {
        handicap >= 0.0 && handicap <= 54.0
    }
}


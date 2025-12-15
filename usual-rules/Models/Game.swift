//
//  Game.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

enum GameStatus: String, Codable {
    case inProgress
    case completed
    case abandoned
}

@Model
final class Game {
    var id: UUID
    var gameType: GameType
    var course: Course
    var players: [Player]
    var startedAt: Date
    var completedAt: Date?
    var lastModifiedAt: Date
    var statusRaw: String
    var currentHole: Int
    var notes: String?
    var photoData: Data?
    var settingsData: Data?
    
    @Relationship(deleteRule: .cascade)
    var scores: [HoleScore]
    
    init(
        id: UUID = UUID(),
        gameType: GameType,
        course: Course,
        players: [Player] = [],
        startedAt: Date = Date(),
        completedAt: Date? = nil,
        lastModifiedAt: Date = Date(),
        status: GameStatus = .inProgress,
        currentHole: Int = 1,
        notes: String? = nil,
        photoData: Data? = nil,
        settings: GameSettings = GameSettings(),
        scores: [HoleScore] = []
    ) {
        self.id = id
        self.gameType = gameType
        self.course = course
        self.players = players
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.lastModifiedAt = lastModifiedAt
        self.statusRaw = status.rawValue
        self.currentHole = currentHole
        self.notes = notes
        self.photoData = photoData
        self.scores = scores
        
        // Encode settings to Data
        if let encoded = try? JSONEncoder().encode(settings) {
            self.settingsData = encoded
        } else {
            self.settingsData = nil
        }
    }
    
    var status: GameStatus {
        get {
            GameStatus(rawValue: statusRaw) ?? .inProgress
        }
        set {
            statusRaw = newValue.rawValue
        }
    }
    
    var settings: GameSettings {
        get {
            guard let data = settingsData,
                  let decoded = try? JSONDecoder().decode(GameSettings.self, from: data) else {
                return GameSettings()
            }
            return decoded
        }
        set {
            if let encoded = try? JSONEncoder().encode(newValue) {
                settingsData = encoded
            }
        }
    }
}


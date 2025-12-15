//
//  NewGameViewModel.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@MainActor
class NewGameViewModel: ObservableObject {
    @Published var selectedGameType: GameType?
    @Published var customSettings: GameSettings?
    @Published var isCustomizingSettings = false
    @Published var selectedCourse: Course?
    @Published var selectedPlayers: Set<UUID> = []
    
    var settings: GameSettings {
        if isCustomizingSettings, let custom = customSettings {
            return custom
        } else if let gameType = selectedGameType {
            return GameSettings(
                skinsValuePerPlayer: gameType.skinsValuePerPlayer,
                par3ValuePerPlayer: gameType.par3ValuePerPlayer
            )
        }
        return GameSettings()
    }
    
    var canProceedToCourse: Bool {
        selectedGameType != nil
    }
    
    var canProceedToPlayers: Bool {
        selectedCourse != nil
    }
    
    var canStartGame: Bool {
        selectedPlayers.count >= 2 && selectedPlayers.count <= 4
    }
    
    func createGame(context: ModelContext, players: [Player]) throws -> Game {
        guard let gameType = selectedGameType,
              let course = selectedCourse else {
            throw NewGameError.missingRequiredData
        }
        
        let gameSettings = settings
        
        // Create the game
        let game = Game(
            gameType: gameType,
            course: course,
            players: players,
            startedAt: Date(),
            status: .inProgress,
            currentHole: 1,
            settings: gameSettings
        )
        
        context.insert(game)
        
        // Pre-create HoleScores for every player × every hole
        let sortedHoles = course.holes.sorted { $0.number < $1.number }
        
        for hole in sortedHoles {
            for player in players {
                let strokesReceived = HandicapCalculator.strokesReceived(
                    handicap: player.handicap,
                    strokeIndex: hole.strokeIndex
                )
                
                let holeScore = HoleScore(
                    holeNumber: hole.number,
                    player: player,
                    game: game,
                    grossScore: nil,
                    strokesReceived: strokesReceived,
                    hitGreen: nil,
                    distanceToPin: nil
                )
                
                context.insert(holeScore)
            }
        }
        
        // Update player stats
        for player in players where !player.isGuest {
            player.lastPlayedAt = Date()
            player.gamesPlayed += 1
        }
        
        try context.save()
        
        return game
    }
}

enum NewGameError: LocalizedError {
    case missingRequiredData
    
    var errorDescription: String? {
        switch self {
        case .missingRequiredData:
            return "Missing required game data"
        }
    }
}


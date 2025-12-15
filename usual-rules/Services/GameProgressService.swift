//
//  GameProgressService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

/// Service for determining game progress and hole completion status
struct GameProgressService {
    /// Check if a specific hole is complete (all players have gross scores)
    static func isHoleComplete(game: Game, holeNumber: Int) -> Bool {
        let holeScores = game.scores.filter { $0.holeNumber == holeNumber }
        
        // Must have scores for all players
        guard holeScores.count == game.players.count else {
            return false
        }
        
        // All scores must have a gross score
        return holeScores.allSatisfy { $0.grossScore != nil }
    }
    
    /// Get list of completed hole numbers (sorted ascending)
    static func completedHoleNumbers(game: Game) -> [Int] {
        let sortedHoles = game.course.holes.sorted { $0.number < $1.number }
        var completed: [Int] = []
        
        for hole in sortedHoles {
            if isHoleComplete(game: game, holeNumber: hole.number) {
                completed.append(hole.number)
            } else {
                // Stop at first incomplete hole (holes must be completed sequentially)
                break
            }
        }
        
        return completed
    }
    
    /// Get editable hole numbers for a game
    static func editableHoleNumbers(game: Game) -> [Int] {
        if game.status == .completed {
            // Completed games: can edit all 18 holes
            return Array(1...18)
        } else {
            // In-progress games: can edit holes up to currentHole
            return Array(1...game.currentHole)
        }
    }
}


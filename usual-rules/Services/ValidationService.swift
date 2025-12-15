//
//  ValidationService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Service for validating game inputs and state
/// Rules reference: GAME_RULES.md
struct ValidationService {
    /// Validates a golf score is within acceptable range
    /// - Parameter score: The gross score to validate
    /// - Returns: true if score is between 1 and 15 (inclusive)
    func isValidScore(_ score: Int) -> Bool {
        score >= 1 && score <= 15
    }
    
    /// Validates a handicap is within WHS range
    /// - Parameter handicap: The handicap to validate
    /// - Returns: true if handicap is between 0.0 and 54.0 (inclusive)
    func isValidHandicap(_ handicap: Double) -> Bool {
        handicap >= 0.0 && handicap <= 54.0
    }
    
    /// Validates distance to pin measurement
    /// - Parameter distance: Distance in meters or yards
    /// - Returns: true if distance is between 0 and 100 (unit-agnostic)
    func isValidDistanceToPin(_ distance: Double) -> Bool {
        distance >= 0 && distance <= 100
    }
    
    /// Checks if a hole can be completed (all players have scores)
    /// - Parameters:
    ///   - players: All players in the game
    ///   - holeScores: Scores for the current hole
    ///   - hole: Optional hole info (needed for Par 3 validation)
    /// - Returns: true if every player has a non-nil grossScore and Par 3 requirements are met
    func canCompleteHole(players: [PlayerSnapshot], holeScores: [HoleScoreSnapshot], hole: Hole? = nil) -> Bool {
        // Must have scores for all players
        guard holeScores.count == players.count else {
            return false
        }
        
        // All scores must have a gross score
        guard holeScores.allSatisfy({ $0.grossScore != nil }) else {
            return false
        }
        
        // For Par 3 holes with 2+ eligible players, require closest selection
        if let hole = hole, hole.isPar3 {
            let eligible = holeScores.filter { score in
                guard let grossScore = score.grossScore,
                      score.hitGreen == true else {
                    return false
                }
                return grossScore <= hole.par
            }
            
            if eligible.count >= 2 {
                // Must have exactly one marked as closest (distanceToPin == 0)
                let closestCount = eligible.filter { $0.distanceToPin == 0 }.count
                return closestCount == 1
            }
        }
        
        return true
    }
}


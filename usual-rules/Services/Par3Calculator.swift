//
//  Par3Calculator.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Result for a single par 3 hole calculation
struct Par3Result: Equatable, Identifiable {
    var id: Int { holeNumber } // Use holeNumber as id
    let holeNumber: Int
    let winnerId: UUID?
    let potValue: Double
    let isRollover: Bool
}

/// Calculator for par 3 challenge logic
/// Rules reference: GAME_RULES.md - Par 3 Challenge Rules
struct Par3Calculator {
    /// Calculate base pot value for a single par 3 hole
    /// - Parameters:
    ///   - playersCount: Number of players in the game
    ///   - par3ValuePerPlayer: Entry fee per player per par 3
    /// - Returns: Total pot value for the par 3 (winner receives pot from losing players only)
    func potForPar3(playersCount: Int, par3ValuePerPlayer: Double) -> Double {
        par3ValuePerPlayer * Double(playersCount - 1)
    }
    
    /// Calculate all par 3 results for a game
    /// - Parameter game: Game snapshot with players, holes, settings, and scores
    /// - Returns: Array of Par3Result, one per par 3 hole (in order)
    ///
    /// Rules:
    /// - Only evaluates par 3 holes
    /// - Eligibility: hitGreen == true AND grossScore <= par
    /// - Winner: single eligible player OR closest distance if multiple eligible
    /// - Rollover: no eligible players OR tie on final par 3
    /// - Final par 3 rollover is forfeited
    func calculate(game: GameSnapshot) -> [Par3Result] {
        let basePot = potForPar3(playersCount: game.players.count, par3ValuePerPlayer: game.settings.par3ValuePerPlayer)
        let par3Holes = game.par3Holes()
        var rollover: Double = 0
        var results: [Par3Result] = []
        
        guard !par3Holes.isEmpty else {
            return results
        }
        
        for hole in par3Holes {
            let holeScores = game.scores(for: hole.number)
            
            // Find eligible players
            // Eligibility: hitGreen == true AND grossScore <= par
            let eligible = holeScores.filter { score in
                guard let grossScore = score.grossScore,
                      grossScore <= hole.par,
                      score.hitGreen == true else {
                    return false
                }
                return true
            }
            
            if eligible.isEmpty {
                // No eligible players - rollover
                rollover += basePot
                results.append(Par3Result(
                    holeNumber: hole.number,
                    winnerId: nil,
                    potValue: rollover,
                    isRollover: true
                ))
            } else if eligible.count == 1 {
                // Single eligible player wins
                let totalPot = basePot + rollover
                results.append(Par3Result(
                    holeNumber: hole.number,
                    winnerId: eligible[0].playerId,
                    potValue: totalPot,
                    isRollover: false
                ))
                rollover = 0 // Reset rollover
            } else {
                // Multiple eligible - closest marker (distanceToPin == 0) wins
                // If exactly one is marked closest, they win
                // Otherwise, no winner (defensive - UI should prevent this)
                let closest = eligible.filter { $0.distanceToPin == 0 }
                
                if closest.count == 1 {
                    let totalPot = basePot + rollover
                    results.append(Par3Result(
                        holeNumber: hole.number,
                        winnerId: closest[0].playerId,
                        potValue: totalPot,
                        isRollover: false
                    ))
                    rollover = 0 // Reset rollover
                } else {
                    // Invalid state: multiple eligible but no valid closest selection
                    // Return no winner (defensive)
                    rollover += basePot
                    results.append(Par3Result(
                        holeNumber: hole.number,
                        winnerId: nil,
                        potValue: rollover,
                        isRollover: true
                    ))
                }
            }
        }
        
        // Final par 3 rollover forfeiture
        // If the last par 3 ended with rollover, forfeit it
        if let lastResult = results.last, lastResult.isRollover {
            let forfeitedResult = Par3Result(
                holeNumber: lastResult.holeNumber,
                winnerId: nil,
                potValue: 0,
                isRollover: false
            )
            results[results.count - 1] = forfeitedResult
        }
        
        return results
    }
}


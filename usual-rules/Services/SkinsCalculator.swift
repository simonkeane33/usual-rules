//
//  SkinsCalculator.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Result for a single hole's skin calculation
struct SkinResult: Equatable, Identifiable {
    var id: Int { holeNumber } // Use holeNumber as id
    let holeNumber: Int
    let winnerId: UUID?
    let potValue: Double
    let isRollover: Bool
}

/// Calculator for skins game logic
/// Rules reference: GAME_RULES.md - Skins Game Rules
struct SkinsCalculator {
    /// Calculate base pot value for a single hole
    /// - Parameters:
    ///   - playersCount: Number of players in the game
    ///   - skinsValuePerPlayer: Entry fee per player per hole
    /// - Returns: Total pot value for the hole
    func potForHole(playersCount: Int, skinsValuePerPlayer: Double) -> Double {
        skinsValuePerPlayer * Double(playersCount)
    }
    
    /// Calculate all skin results for a game
    /// - Parameter game: Game snapshot with players, holes, settings, and scores
    /// - Returns: Array of SkinResult, one per hole (1-18)
    ///
    /// Rules:
    /// - Base pot per hole = skinsValuePerPlayer * players.count
    /// - Winner is player with lowest unique net score
    /// - Ties cause rollover to next hole
    /// - Hole 18 ties forfeit accumulated rollover
    func calculate(game: GameSnapshot) -> [SkinResult] {
        let basePot = potForHole(playersCount: game.players.count, skinsValuePerPlayer: game.settings.skinsValuePerPlayer)
        var rollover: Double = 0
        var results: [SkinResult] = []
        
        // Process holes in order (only holes that exist in the game)
        let sortedHoles = game.holes.sorted { $0.number < $1.number }
        
        for hole in sortedHoles {
            let holeNumber = hole.number
            
            let holeScores = game.scores(for: holeNumber)
            
            // Check if hole is complete (all players have scores)
            let allScoresPresent = holeScores.count == game.players.count &&
                holeScores.allSatisfy { $0.grossScore != nil }
            
            if !allScoresPresent {
                // Incomplete hole - no winner, no rollover
                results.append(SkinResult(holeNumber: holeNumber, winnerId: nil, potValue: 0, isRollover: false))
                continue
            }
            
            // Calculate net scores
            let netScores = holeScores.compactMap { score -> (playerId: UUID, netScore: Int)? in
                guard let net = score.netScore else { return nil }
                return (score.playerId, net)
            }
            
            guard !netScores.isEmpty else {
                // No valid net scores
                results.append(SkinResult(holeNumber: holeNumber, winnerId: nil, potValue: 0, isRollover: false))
                continue
            }
            
            // Find minimum net score
            let minNetScore = netScores.map { $0.netScore }.min()!
            let winners = netScores.filter { $0.netScore == minNetScore }
            
            // Check if this is the last hole in the game
            let isLastHole = holeNumber == sortedHoles.last?.number
            
            if winners.count == 1 {
                // Unique winner - award pot + rollover
                let totalPot = basePot + rollover
                results.append(SkinResult(
                    holeNumber: holeNumber,
                    winnerId: winners[0].playerId,
                    potValue: totalPot,
                    isRollover: false
                ))
                rollover = 0 // Reset rollover
            } else {
                // Tie - rollover (except last hole forfeits)
                if isLastHole {
                    // Last hole tie forfeits rollover
                    results.append(SkinResult(
                        holeNumber: holeNumber,
                        winnerId: nil,
                        potValue: 0,
                        isRollover: false
                    ))
                    rollover = 0
                } else {
                    // Add to rollover accumulator
                    rollover += basePot
                    results.append(SkinResult(
                        holeNumber: holeNumber,
                        winnerId: nil,
                        potValue: rollover,
                        isRollover: true
                    ))
                }
            }
        }
        
        return results
    }
}


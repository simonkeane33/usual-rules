//
//  PayoutCalculator.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Summary of payouts for a single player
struct PayoutSummary: Equatable, Identifiable {
    var id: UUID { playerId } // Use playerId as id
    let playerId: UUID
    let skinsWon: Double
    let par3Won: Double
    let totalWon: Double
    let entryFees: Double
    let net: Double
}

/// Calculator for final payouts per player
/// Rules reference: GAME_RULES.md - Payout Calculation
struct PayoutCalculator {
    /// Calculate payouts for all players
    /// - Parameters:
    ///   - game: Game snapshot with players, holes, and settings
    ///   - skins: Results from SkinsCalculator
    ///   - par3s: Results from Par3Calculator
    /// - Returns: Array of PayoutSummary, one per player
    ///
    /// Rules:
    /// - Entry fees = (skinsValuePerPlayer * 18) + (par3ValuePerPlayer * par3Count)
    /// - Winnings = sum of skins pots won + sum of par3 pots won
    /// - Net = totalWon - entryFees
    func calculate(game: GameSnapshot, skins: [SkinResult], par3s: [Par3Result]) -> [PayoutSummary] {
        let par3Count = game.par3Holes().count
        
        // Calculate entry fees per player
        let skinsEntry = game.settings.skinsValuePerPlayer * 18.0
        let par3Entry = game.settings.par3ValuePerPlayer * Double(par3Count)
        let totalEntryFees = skinsEntry + par3Entry
        
        // Calculate winnings per player
        var playerWinnings: [UUID: (skins: Double, par3s: Double)] = [:]
        
        // Initialize all players with zero winnings
        for player in game.players {
            playerWinnings[player.id] = (skins: 0.0, par3s: 0.0)
        }
        
        // Sum skins winnings (only where there's a winner, not rollovers)
        for skin in skins {
            if let winnerId = skin.winnerId, !skin.isRollover {
                playerWinnings[winnerId]?.skins += skin.potValue
            }
        }
        
        // Sum par3 winnings (only where there's a winner, not rollovers)
        for par3 in par3s {
            if let winnerId = par3.winnerId, !par3.isRollover {
                playerWinnings[winnerId]?.par3s += par3.potValue
            }
        }
        
        // Build payout summaries
        return game.players.map { player in
            let winnings = playerWinnings[player.id] ?? (skins: 0.0, par3s: 0.0)
            let totalWon = winnings.skins + winnings.par3s
            let net = totalWon - totalEntryFees
            
            return PayoutSummary(
                playerId: player.id,
                skinsWon: winnings.skins,
                par3Won: winnings.par3s,
                totalWon: totalWon,
                entryFees: totalEntryFees,
                net: net
            )
        }
    }
}


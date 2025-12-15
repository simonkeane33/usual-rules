//
//  PlayerStatsService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

/// Service for recalculating player statistics
struct PlayerStatsService {
    /// Recalculate stats for all non-guest players
    /// - Parameter context: ModelContext to query and update
    static func recalculate(context: ModelContext) throws {
        // Get all completed games
        let gameDescriptor = FetchDescriptor<Game>(
            predicate: #Predicate<Game> { $0.statusRaw == "completed" }
        )
        let completedGames = try context.fetch(gameDescriptor)
        
        // Get all non-guest players
        let playerDescriptor = FetchDescriptor<Player>(
            predicate: #Predicate<Player> { $0.isGuest == false }
        )
        let players = try context.fetch(playerDescriptor)
        
        // Initialize stats
        var playerStats: [UUID: (gamesPlayed: Int, totalWinnings: Double)] = [:]
        for player in players {
            playerStats[player.id] = (gamesPlayed: 0, totalWinnings: 0.0)
        }
        
        // Process each completed game
        for game in completedGames {
            // Build completed snapshot (all 18 holes)
            let snapshot = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 18)
            
            // Calculate payouts
            let skins = SkinsCalculator().calculate(game: snapshot)
            let par3s = Par3Calculator().calculate(game: snapshot)
            let payouts = PayoutCalculator().calculate(game: snapshot, skins: skins, par3s: par3s)
            
            // Update stats for players in this game
            for payout in payouts {
                if var stats = playerStats[payout.playerId] {
                    stats.gamesPlayed += 1
                    stats.totalWinnings += payout.net
                    playerStats[payout.playerId] = stats
                }
            }
        }
        
        // Apply stats to players
        for player in players {
            if let stats = playerStats[player.id] {
                player.gamesPlayed = stats.gamesPlayed
                player.totalWinnings = stats.totalWinnings
            } else {
                // Player not in any completed games
                player.gamesPlayed = 0
                player.totalWinnings = 0.0
            }
        }
        
        try context.save()
    }
}


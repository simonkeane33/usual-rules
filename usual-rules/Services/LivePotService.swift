//
//  LivePotService.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Service for calculating live pot values during game play
struct LivePotService {
    /// Calculate skins pot for the current hole
    /// Returns base pot + rollover from previous tied skins holes since last won skin
    func skinsPotForCurrentHole(game: Game) -> Double {
        let basePot = SkinsCalculator().potForHole(
            playersCount: game.players.count,
            skinsValuePerPlayer: game.settings.skinsValuePerPlayer
        )
        
        // Calculate rollover from completed holes only (up to currentHole - 1)
        let completedHole = game.currentHole - 1
        guard completedHole >= 1 else {
            return basePot
        }
        
        let snapshot = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: completedHole)
        let skinResults = SkinsCalculator().calculate(game: snapshot)
        
        // Count consecutive rollovers from the end
        var consecutiveRollovers = 0
        for result in skinResults.reversed() {
            if result.isRollover {
                consecutiveRollovers += 1
            } else {
                break
            }
        }
        
        return basePot + (Double(consecutiveRollovers) * basePot)
    }
    
    /// Calculate par 3 pot for the current hole (if it's a par 3)
    /// Returns nil if current hole is not a par 3
    func par3PotForCurrentHole(game: Game) -> Double? {
        guard let currentHole = game.course.holes.first(where: { $0.number == game.currentHole }),
              currentHole.isPar3 else {
            return nil
        }
        
        // Base pot is (playersCount - 1) because winner doesn't contribute to their own pot
        let basePot = Par3Calculator().potForPar3(
            playersCount: game.players.count,
            par3ValuePerPlayer: game.settings.par3ValuePerPlayer
        )
        
        // Find all par 3 holes before current hole
        let par3Holes = game.course.holes
            .filter { $0.isPar3 && $0.number < game.currentHole }
            .sorted { $0.number < $1.number }
        
        guard !par3Holes.isEmpty else {
            return basePot
        }
        
        // Calculate rollover from completed par 3 holes
        let lastCompletedPar3 = par3Holes.last!.number
        let snapshot = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: lastCompletedPar3)
        let par3Results = Par3Calculator().calculate(game: snapshot)
        
        // Find rollover from unwon par 3 holes
        var rollover: Double = 0
        for result in par3Results.reversed() {
            if result.isRollover {
                rollover += basePot
            } else if result.winnerId != nil {
                // Found a winner, stop here
                break
            }
        }
        
        return basePot + rollover
    }
}


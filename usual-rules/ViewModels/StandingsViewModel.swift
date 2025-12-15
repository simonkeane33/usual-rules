//
//  StandingsViewModel.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@MainActor
class StandingsViewModel: ObservableObject {
    let game: Game
    
    init(game: Game) {
        self.game = game
    }
    
    /// Build snapshot with only completed holes (all players have scores)
    private func buildCompletedSnapshot() -> GameSnapshot {
        let completedHoles = GameProgressService.completedHoleNumbers(game: game)
        
        if let highestCompleted = completedHoles.last {
            return SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: highestCompleted)
        }
        
        // No completed holes yet
        return SnapshotBridge.makeSnapshot(game: game)
    }
    
    /// Calculate current standings
    func calculateStandings() -> (skins: [SkinResult], par3s: [Par3Result], payouts: [PayoutSummary], settlements: [SettlementLine]) {
        let snapshot = buildCompletedSnapshot()
        
        let skins = SkinsCalculator().calculate(game: snapshot)
        let par3s = Par3Calculator().calculate(game: snapshot)
        let payouts = PayoutCalculator().calculate(game: snapshot, skins: skins, par3s: par3s)
        let settlements = SettlementCalculator().settlements(from: payouts)
        
        return (skins, par3s, payouts, settlements)
    }
    
    /// Get current skins rollover amount
    func currentSkinsRollover() -> Double {
        let snapshot = buildCompletedSnapshot()
        let skins = SkinsCalculator().calculate(game: snapshot)
        
        // Find the last rollover amount
        if let lastRollover = skins.last(where: { $0.isRollover }) {
            return lastRollover.potValue
        }
        
        return 0
    }
    
    /// Get current par 3 rollover amount
    func currentPar3Rollover() -> Double {
        let snapshot = buildCompletedSnapshot()
        let par3s = Par3Calculator().calculate(game: snapshot)
        
        // Find the last rollover amount
        if let lastRollover = par3s.last(where: { $0.isRollover }) {
            return lastRollover.potValue
        }
        
        return 0
    }
    
    /// Get completed holes count
    func completedHolesCount() -> Int {
        GameProgressService.completedHoleNumbers(game: game).count
    }
}


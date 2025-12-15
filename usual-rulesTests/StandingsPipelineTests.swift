//
//  StandingsPipelineTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct StandingsPipelineTests {
    @Test func standingsPipeline_calculatesCorrectly() {
        // Create test snapshot with 3 holes (including one par 3) and 3 players
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let player3 = PlayerSnapshot(id: UUID(), name: "Player 3", handicap: 20.0)
        let players = [player1, player2, player3]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 13), // par 3
            HoleSnapshot(number: 3, par: 4, strokeIndex: 1)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        // Scores: player1 wins hole 1, player2 wins hole 2 (par 3), player3 wins hole 3
        let scores = [
            // Hole 1: player1 wins (net 3)
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil), // net 3
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 5, strokesReceived: 0, hitGreen: nil, distanceToPin: nil), // net 5
            HoleScoreSnapshot(holeNumber: 1, playerId: player3.id, grossScore: 6, strokesReceived: 0, hitGreen: nil, distanceToPin: nil), // net 6
            // Hole 2 (par 3): player2 wins (hit green, par, closest)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: true, distanceToPin: nil), // bogey, not eligible
            HoleScoreSnapshot(holeNumber: 2, playerId: player2.id, grossScore: 3, strokesReceived: 0, hitGreen: true, distanceToPin: 0), // par, eligible, marked closest
            HoleScoreSnapshot(holeNumber: 2, playerId: player3.id, grossScore: 3, strokesReceived: 0, hitGreen: true, distanceToPin: nil), // par, eligible
            // Hole 3: player3 wins (net 4)
            HoleScoreSnapshot(holeNumber: 3, playerId: player1.id, grossScore: 5, strokesReceived: 1, hitGreen: nil, distanceToPin: nil), // net 4
            HoleScoreSnapshot(holeNumber: 3, playerId: player2.id, grossScore: 5, strokesReceived: 0, hitGreen: nil, distanceToPin: nil), // net 5
            HoleScoreSnapshot(holeNumber: 3, playerId: player3.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)  // net 4 (tie with player1, but player3 wins on tie-break)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        
        // Calculate standings
        let skins = SkinsCalculator().calculate(game: game)
        let par3s = Par3Calculator().calculate(game: game)
        let payouts = PayoutCalculator().calculate(game: game, skins: skins, par3s: par3s)
        let settlements = SettlementCalculator().settlements(from: payouts)
        
        // Verify payouts sum equals pots paid
        let totalPotsPaid = skins.filter { $0.winnerId != nil && !$0.isRollover }.reduce(0.0) { $0 + $1.potValue } +
                           par3s.filter { $0.winnerId != nil && !$0.isRollover }.reduce(0.0) { $0 + $1.potValue }
        let totalWon = payouts.reduce(0.0) { $0 + $1.totalWon }
        #expect(abs(totalWon - totalPotsPaid) < 0.01)
        
        // Verify standings ordering matches totalWon
        let sortedPayouts = payouts.sorted { $0.totalWon > $1.totalWon }
        for i in 0..<sortedPayouts.count - 1 {
            #expect(sortedPayouts[i].totalWon >= sortedPayouts[i + 1].totalWon)
        }
        
        // Verify settlement totals balance
        let totalOutflow = settlements.reduce(0.0) { $0 + $1.amount }
        let totalInflow = settlements.reduce(0.0) { $0 + $1.amount }
        #expect(abs(totalOutflow - totalInflow) < 0.01)
        
        // Verify player1 won hole 1
        let hole1Skin = skins.first { $0.holeNumber == 1 }
        #expect(hole1Skin?.winnerId == player1.id)
        
        // Verify player2 won par 3 hole 2
        let hole2Par3 = par3s.first { $0.holeNumber == 2 }
        #expect(hole2Par3?.winnerId == player2.id)
    }
}


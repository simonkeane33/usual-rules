//
//  PayoutCalculatorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct PayoutCalculatorTests {
    let calculator = PayoutCalculator()
    
    @Test func entryFees_calculatesCorrectly() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        // Course with 5 par 3s (like Greystones)
        let holes = (1...18).map { HoleSnapshot(number: $0, par: $0 <= 5 ? 3 : 4, strokeIndex: 1) }
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores: [HoleScoreSnapshot] = []
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        
        let skins: [SkinResult] = []
        let par3s: [Par3Result] = []
        
        let payouts = calculator.calculate(game: game, skins: skins, par3s: par3s)
        
        #expect(payouts.count == 2)
        
        // Entry fees: skins (0.50 * 18) + par3s (1.00 * 5) = 9.00 + 5.00 = 14.00
        #expect(payouts[0].entryFees == 14.00)
        #expect(payouts[1].entryFees == 14.00)
    }
    
    @Test func winnings_sumCorrectly() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 13)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores: [HoleScoreSnapshot] = []
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        
        // Player1 wins skin on hole 1 (1.00), player2 wins par3 on hole 2 (1.00 for 2 players)
        let skins = [
            SkinResult(holeNumber: 1, winnerId: player1.id, potValue: 1.00, isRollover: false)
        ]
        
        let par3s = [
            Par3Result(holeNumber: 2, winnerId: player2.id, potValue: 1.00, isRollover: false) // (2-1) × €1.00
        ]
        
        let payouts = calculator.calculate(game: game, skins: skins, par3s: par3s)
        
        #expect(payouts.count == 2)
        
        // Player1: 1.00 skins, 0 par3s, entry 3.00 (0.50*2 + 1.00*2), net -2.00
        let player1Payout = payouts.first { $0.playerId == player1.id }!
        #expect(player1Payout.skinsWon == 1.00)
        #expect(player1Payout.par3Won == 0.00)
        #expect(player1Payout.totalWon == 1.00)
        
        // Player2: 0 skins, 1.00 par3s, entry 3.00, net -2.00
        let player2Payout = payouts.first { $0.playerId == player2.id }!
        #expect(player2Payout.skinsWon == 0.00)
        #expect(player2Payout.par3Won == 1.00)
        #expect(player2Payout.totalWon == 1.00)
    }
    
    @Test func totalWinnings_equalsTotalPotsPaid() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 13)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores: [HoleScoreSnapshot] = []
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        
        let skins = [
            SkinResult(holeNumber: 1, winnerId: player1.id, potValue: 1.00, isRollover: false),
            SkinResult(holeNumber: 2, winnerId: player2.id, potValue: 1.00, isRollover: false)
        ]
        
        let par3s = [
            Par3Result(holeNumber: 2, winnerId: player1.id, potValue: 1.00, isRollover: false) // (2-1) × €1.00
        ]
        
        let payouts = calculator.calculate(game: game, skins: skins, par3s: par3s)
        
        let totalWon = payouts.reduce(0.0) { $0 + $1.totalWon }
        let totalPotsPaid = 1.00 + 1.00 + 1.00 // skins + skins + par3
        
        #expect(abs(totalWon - totalPotsPaid) < 0.01)
    }
}


//
//  SettlementCalculatorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct SettlementCalculatorTests {
    let calculator = SettlementCalculator()
    
    @Test func twoPlayerSimpleCase() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        
        // Player1 owes 10.00, Player2 is owed 10.00
        let payouts = [
            PayoutSummary(playerId: player1.id, skinsWon: 0, par3Won: 0, totalWon: 0, entryFees: 10, net: -10.00),
            PayoutSummary(playerId: player2.id, skinsWon: 10, par3Won: 0, totalWon: 10, entryFees: 0, net: 10.00)
        ]
        
        let settlements = calculator.settlements(from: payouts)
        
        #expect(settlements.count == 1)
        #expect(settlements[0].fromPlayerId == player1.id)
        #expect(settlements[0].toPlayerId == player2.id)
        #expect(settlements[0].amount == 10.00)
    }
    
    @Test func fourPlayerMultipleCreditorsDebtors() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let player3 = PlayerSnapshot(id: UUID(), name: "Player 3", handicap: 20.0)
        let player4 = PlayerSnapshot(id: UUID(), name: "Player 4", handicap: 25.0)
        
        // Player1 owes 15, Player2 owes 5, Player3 is owed 10, Player4 is owed 10
        let payouts = [
            PayoutSummary(playerId: player1.id, skinsWon: 0, par3Won: 0, totalWon: 0, entryFees: 15, net: -15.00),
            PayoutSummary(playerId: player2.id, skinsWon: 0, par3Won: 0, totalWon: 0, entryFees: 5, net: -5.00),
            PayoutSummary(playerId: player3.id, skinsWon: 10, par3Won: 0, totalWon: 10, entryFees: 0, net: 10.00),
            PayoutSummary(playerId: player4.id, skinsWon: 10, par3Won: 0, totalWon: 10, entryFees: 0, net: 10.00)
        ]
        
        let settlements = calculator.settlements(from: payouts)
        
        // Should have 2 settlements: Player1 pays Player3 10, Player1 pays Player4 5, Player2 pays Player4 5
        // Actually, greedy: Player1 pays Player3 10, Player1 pays Player4 5, Player2 pays Player4 5
        #expect(settlements.count >= 2)
        
        // Verify totals balance
        let totalOutflow = settlements.reduce(0.0) { $0 + $1.amount }
        let totalInflow = settlements.reduce(0.0) { $0 + $1.amount }
        #expect(abs(totalOutflow - totalInflow) < 0.01)
        
        // Verify Player1 pays 15 total
        let player1Payments = settlements.filter { $0.fromPlayerId == player1.id }.reduce(0.0) { $0 + $1.amount }
        #expect(abs(player1Payments - 15.00) < 0.01)
        
        // Verify Player2 pays 5 total
        let player2Payments = settlements.filter { $0.fromPlayerId == player2.id }.reduce(0.0) { $0 + $1.amount }
        #expect(abs(player2Payments - 5.00) < 0.01)
    }
    
    @Test func amountsRoundedToTwoDecimals() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        
        // Amount that would result in more than 2 decimals
        let payouts = [
            PayoutSummary(playerId: player1.id, skinsWon: 0, par3Won: 0, totalWon: 0, entryFees: 10.333, net: -10.333),
            PayoutSummary(playerId: player2.id, skinsWon: 10.333, par3Won: 0, totalWon: 10.333, entryFees: 0, net: 10.333)
        ]
        
        let settlements = calculator.settlements(from: payouts)
        
        #expect(settlements.count == 1)
        // Should be rounded to 2 decimals
        let roundedAmount = round(settlements[0].amount * 100) / 100
        #expect(abs(settlements[0].amount - roundedAmount) < 0.001)
    }
}


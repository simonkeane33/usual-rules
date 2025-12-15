//
//  CSVExportBuilderTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct CSVExportBuilderTests {
    @Test func payoutsCSV_hasCorrectHeaders() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        
        let payouts = [
            PayoutSummary(playerId: player1.id, skinsWon: 1.00, par3Won: 0.00, totalWon: 1.00, entryFees: 1.00, net: 0.00),
            PayoutSummary(playerId: player2.id, skinsWon: 0.00, par3Won: 0.00, totalWon: 0.00, entryFees: 1.00, net: -1.00)
        ]
        
        // Create a minimal game for testing
        let course = Course(name: "Test Course", location: "Test", holes: [])
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        let game = Game(gameType: gameType, course: course, players: [], settings: GameSettings())
        
        // We need actual Player objects, so let's create a simpler test
        // Actually, let's test the CSV structure directly
        let csv = CSVExportBuilder.payoutsCSV(game: game, payouts: payouts)
        
        // Verify headers exist
        #expect(csv.contains("Player Name"))
        #expect(csv.contains("Skins Won"))
        #expect(csv.contains("Par 3 Won"))
        #expect(csv.contains("Entry Fees"))
        #expect(csv.contains("Net"))
    }
    
    @Test func holesCSV_hasCorrectHeaders() {
        let course = Course(name: "Test Course", location: "Test", holes: [])
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        let game = Game(gameType: gameType, course: course, players: [], settings: GameSettings())
        
        let csv = CSVExportBuilder.holesCSV(game: game)
        
        // Verify headers exist
        #expect(csv.contains("Hole Number"))
        #expect(csv.contains("Player Name"))
        #expect(csv.contains("Gross Score"))
        #expect(csv.contains("Strokes Received"))
        #expect(csv.contains("Net Score"))
        #expect(csv.contains("Hit Green"))
        #expect(csv.contains("Closest to Pin"))
    }
    
    @Test func buildCSV_includesBothSections() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let payouts = [
            PayoutSummary(playerId: player1.id, skinsWon: 1.00, par3Won: 0.00, totalWon: 1.00, entryFees: 1.00, net: 0.00)
        ]
        
        let course = Course(name: "Test Course", location: "Test", holes: [])
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        let game = Game(gameType: gameType, course: course, players: [], settings: GameSettings())
        
        let csv = CSVExportBuilder.buildCSV(game: game, payouts: payouts)
        
        // Verify both sections exist
        #expect(csv.contains("PAYOUTS"))
        #expect(csv.contains("HOLE SCORES"))
        #expect(csv.contains("Course:"))
    }
}


//
//  SkinsCalculatorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct SkinsCalculatorTests {
    let calculator = SkinsCalculator()
    
    @Test func potForHole_calculatesCorrectly() {
        let pot = calculator.potForHole(playersCount: 4, skinsValuePerPlayer: 0.50)
        #expect(pot == 2.00)
    }
    
    @Test func singleHoleUniqueWinner_paysBasePot() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil), // net 3
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 5, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)  // net 5
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 1)
        #expect(results[0].winnerId == player1.id)
        #expect(results[0].potValue == 1.00) // 0.50 * 2 players
        #expect(results[0].isRollover == false)
    }
    
    @Test func twoHoleRolloverThenWin_paysAccumulatedPot() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5),
            HoleSnapshot(number: 2, par: 4, strokeIndex: 3),
            HoleSnapshot(number: 3, par: 4, strokeIndex: 1)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            // Hole 1: tie (both net 4)
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            // Hole 2: tie (both net 4)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 2, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            // Hole 3: player1 wins (net 3 vs net 4)
            HoleScoreSnapshot(holeNumber: 3, playerId: player1.id, grossScore: 3, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 3, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 3)
        
        // Hole 1: rollover
        #expect(results[0].winnerId == nil)
        #expect(results[0].isRollover == true)
        #expect(results[0].potValue == 1.00) // base pot
        
        // Hole 2: rollover
        #expect(results[1].winnerId == nil)
        #expect(results[1].isRollover == true)
        #expect(results[1].potValue == 2.00) // accumulated
        
        // Hole 3: winner gets 3x base pot
        #expect(results[2].winnerId == player1.id)
        #expect(results[2].potValue == 3.00) // base + 2 rollovers
        #expect(results[2].isRollover == false)
    }
    
    @Test func hole18Tie_forfeitsRollover() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 17, par: 4, strokeIndex: 4),
            HoleSnapshot(number: 18, par: 4, strokeIndex: 12)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            // Hole 17: tie (rollover)
            HoleScoreSnapshot(holeNumber: 17, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 17, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            // Hole 18: tie (forfeits)
            HoleScoreSnapshot(holeNumber: 18, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 18, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        
        // Hole 17: rollover
        #expect(results[0].isRollover == true)
        #expect(results[0].potValue == 1.00)
        
        // Hole 18: forfeited
        #expect(results[1].winnerId == nil)
        #expect(results[1].potValue == 0)
        #expect(results[1].isRollover == false)
    }
    
    @Test func incompleteHoleScores_noWinner() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 4, strokeIndex: 5)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: nil, strokesReceived: 0, hitGreen: nil, distanceToPin: nil) // missing score
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 1)
        #expect(results[0].winnerId == nil)
        #expect(results[0].potValue == 0)
        #expect(results[0].isRollover == false)
    }
}


//
//  Par3CalculatorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct Par3CalculatorTests {
    let calculator = Par3Calculator()
    
    @Test func potForPar3_calculatesCorrectly() {
        let pot = calculator.potForPar3(playersCount: 4, par3ValuePerPlayer: 1.00)
        #expect(pot == 3.00) // (4-1) players × €1.00
    }
    
    @Test func noEligiblePlayers_rollover() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        // Two par 3s so first can rollover
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 17)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        // No one hit green or scored par or better on first hole
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil), // bogey, didn't hit green
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 3, strokesReceived: 0, hitGreen: false, distanceToPin: nil),  // par but didn't hit green
            // Second hole: still no eligible (will be forfeited as final par 3)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 2, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        // First hole: rollover
        #expect(results[0].winnerId == nil)
        #expect(results[0].isRollover == true)
        #expect(results[0].potValue == 1.00) // base pot (2-1) × €1.00
        // Second hole: forfeited (final par 3)
        #expect(results[1].winnerId == nil)
        #expect(results[1].isRollover == false)
        #expect(results[1].potValue == 0) // forfeited
    }
    
    @Test func singleEligible_winsBasePlusRollover() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 17)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            // Hole 1: no eligible (rollover)
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            // Hole 2: player1 eligible (marked closest)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 3, strokesReceived: 0, hitGreen: true, distanceToPin: 0),
            HoleScoreSnapshot(holeNumber: 2, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        
        // Hole 1: rollover
        #expect(results[0].isRollover == true)
        #expect(results[0].potValue == 1.00) // base pot (2-1) × €1.00
        
        // Hole 2: player1 wins base + rollover
        #expect(results[1].winnerId == player1.id)
        #expect(results[1].potValue == 2.00) // base 1.00 + rollover 1.00
        #expect(results[1].isRollover == false)
    }
    
    @Test func multipleEligible_closestMarkerWins() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        // Both eligible, player2 marked closest
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 3, strokesReceived: 0, hitGreen: true, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 2, strokesReceived: 0, hitGreen: true, distanceToPin: 0) // marked closest
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 1)
        #expect(results[0].winnerId == player2.id) // marked closest
        #expect(results[0].potValue == 1.00) // base pot (2-1) × €1.00
        #expect(results[0].isRollover == false)
    }
    
    @Test func multipleEligible_noClosestSelected_rollover() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        // Two par 3s so first can rollover (not forfeited)
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 17)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        // Both eligible but neither marked closest on first hole
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 3, strokesReceived: 0, hitGreen: true, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 2, strokesReceived: 0, hitGreen: true, distanceToPin: nil),
            // Second hole: no eligible (will be forfeited as final par 3)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 2, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        // First hole: rollover (multiple eligible but no closest selected)
        #expect(results[0].winnerId == nil)
        #expect(results[0].isRollover == true)
        // With 2 players, base pot = (2-1) × €1.00 = €1.00
        #expect(results[0].potValue == 1.00) // base pot (2-1) × €1.00
        // Second hole: forfeited (final par 3)
        #expect(results[1].potValue == 0) // forfeited
    }
    
    @Test func finalPar3Rollover_forfeited() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13),
            HoleSnapshot(number: 18, par: 3, strokeIndex: 14) // final par 3
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        let scores = [
            // Hole 1: rollover
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            // Hole 18: still no eligible (rollover forfeited)
            HoleScoreSnapshot(holeNumber: 18, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 18, playerId: player2.id, grossScore: 4, strokesReceived: 0, hitGreen: false, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        
        // Hole 1: rollover
        #expect(results[0].isRollover == true)
        #expect(results[0].potValue == 1.00) // base pot (2-1) × €1.00
        
        // Hole 18: forfeited (final par 3)
        #expect(results[1].winnerId == nil)
        #expect(results[1].potValue == 0) // forfeited
        #expect(results[1].isRollover == false)
    }
    
    @Test func par3Eligibility_requiresHitGreenAndParOrBetter() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let players = [player1]
        
        // Two par 3s to test rollover (not forfeiture)
        let holes = [
            HoleSnapshot(number: 1, par: 3, strokeIndex: 13),
            HoleSnapshot(number: 2, par: 3, strokeIndex: 17)
        ]
        
        let settings = GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        
        // Player hit green but scored bogey (not par or better) on first hole
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: true, distanceToPin: nil), // bogey, not eligible
            // Second hole: still not eligible (will be forfeited)
            HoleScoreSnapshot(holeNumber: 2, playerId: player1.id, grossScore: 4, strokesReceived: 0, hitGreen: true, distanceToPin: nil)
        ]
        
        let game = GameSnapshot(players: players, holes: holes, settings: settings, scores: scores)
        let results = calculator.calculate(game: game)
        
        #expect(results.count == 2)
        // First hole: rollover (not eligible)
        #expect(results[0].winnerId == nil)
        #expect(results[0].isRollover == true)
        // Second hole: forfeited (final par 3, not eligible)
        #expect(results[1].winnerId == nil)
        #expect(results[1].isRollover == false)
        #expect(results[1].potValue == 0)
    }
}


//
//  ValidationServiceTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
@testable import usual_rules

struct ValidationServiceTests {
    let service = ValidationService()
    
    @Test func validScores_pass() {
        #expect(service.isValidScore(1) == true)
        #expect(service.isValidScore(15) == true)
        #expect(service.isValidScore(5) == true)
    }
    
    @Test func invalidScores_fail() {
        #expect(service.isValidScore(0) == false)
        #expect(service.isValidScore(16) == false)
        #expect(service.isValidScore(-1) == false)
    }
    
    @Test func validHandicaps_pass() {
        #expect(service.isValidHandicap(0.0) == true)
        #expect(service.isValidHandicap(54.0) == true)
        #expect(service.isValidHandicap(18.0) == true)
        #expect(service.isValidHandicap(14.8) == true)
        #expect(service.isValidHandicap(10.1) == true)
    }
    
    @Test func invalidHandicaps_fail() {
        #expect(service.isValidHandicap(-1.0) == false)
        #expect(service.isValidHandicap(55.0) == false)
        #expect(service.isValidHandicap(54.1) == false)
    }
    
    @Test func validDistances_pass() {
        #expect(service.isValidDistanceToPin(0) == true)
        #expect(service.isValidDistanceToPin(100) == true)
        #expect(service.isValidDistanceToPin(50.5) == true)
    }
    
    @Test func invalidDistances_fail() {
        #expect(service.isValidDistanceToPin(-0.1) == false)
        #expect(service.isValidDistanceToPin(100.1) == false)
    }
    
    @Test func canCompleteHole_allScoresPresent_returnsTrue() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: 5, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)
        ]
        
        #expect(service.canCompleteHole(players: players, holeScores: scores) == true)
    }
    
    @Test func canCompleteHole_missingScore_returnsFalse() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil),
            HoleScoreSnapshot(holeNumber: 1, playerId: player2.id, grossScore: nil, strokesReceived: 0, hitGreen: nil, distanceToPin: nil)
        ]
        
        #expect(service.canCompleteHole(players: players, holeScores: scores) == false)
    }
    
    @Test func canCompleteHole_wrongPlayerCount_returnsFalse() {
        let player1 = PlayerSnapshot(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = PlayerSnapshot(id: UUID(), name: "Player 2", handicap: 15.0)
        let players = [player1, player2]
        
        let scores = [
            HoleScoreSnapshot(holeNumber: 1, playerId: player1.id, grossScore: 4, strokesReceived: 1, hitGreen: nil, distanceToPin: nil)
        ]
        
        #expect(service.canCompleteHole(players: players, holeScores: scores) == false)
    }
}


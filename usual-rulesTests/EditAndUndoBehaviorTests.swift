//
//  EditAndUndoBehaviorTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
import SwiftData
@testable import usual_rules

struct EditAndUndoBehaviorTests {
    @Test @MainActor func undoClearsPreviousHole() async throws {
        // Create in-memory container
        let container = PreviewContainerFactory.makePreviewContainer()
        let context = container.mainContext
        
        // Create test data: 2 players, 3 holes
        let player1 = Player(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = Player(id: UUID(), name: "Player 2", handicap: 15.0)
        context.insert(player1)
        context.insert(player2)
        
        let hole1 = Hole(number: 1, par: 4, strokeIndex: 5, yardage: 300)
        let hole2 = Hole(number: 2, par: 4, strokeIndex: 3, yardage: 350)
        let hole3 = Hole(number: 3, par: 4, strokeIndex: 1, yardage: 400)
        context.insert(hole1)
        context.insert(hole2)
        context.insert(hole3)
        
        let course = Course(name: "Test Course", location: "Test Location", holes: [hole1, hole2, hole3])
        context.insert(course)
        
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        context.insert(gameType)
        
        let game = Game(
            gameType: gameType,
            course: course,
            players: [player1, player2],
            currentHole: 2, // Started on hole 2
            settings: GameSettings()
        )
        context.insert(game)
        
        // Create scores for hole 1 (completed)
        let score1_1 = HoleScore(
            holeNumber: 1,
            player: player1,
            game: game,
            grossScore: 4,
            strokesReceived: 1,
            hitGreen: nil,
            distanceToPin: nil
        )
        let score1_2 = HoleScore(
            holeNumber: 1,
            player: player2,
            game: game,
            grossScore: 5,
            strokesReceived: 0,
            hitGreen: nil,
            distanceToPin: nil
        )
        context.insert(score1_1)
        context.insert(score1_2)
        
        try context.save()
        
        // Verify hole 1 is complete
        #expect(GameProgressService.isHoleComplete(game: game, holeNumber: 1) == true)
        #expect(game.currentHole == 2)
        
        // Undo last hole
        let viewModel = GameViewModel(game: game)
        viewModel.undoLastHole(context: context)
        
        // Verify hole 1 scores are cleared
        #expect(score1_1.grossScore == nil)
        #expect(score1_2.grossScore == nil)
        #expect(game.currentHole == 1)
        #expect(GameProgressService.isHoleComplete(game: game, holeNumber: 1) == false)
    }
    
    @Test @MainActor func editImpactsStandings() async throws {
        // Create in-memory container
        let container = PreviewContainerFactory.makePreviewContainer()
        let context = container.mainContext
        
        // Create test data: 2 players, 1 hole
        let player1 = Player(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = Player(id: UUID(), name: "Player 2", handicap: 15.0)
        context.insert(player1)
        context.insert(player2)
        
        let hole1 = Hole(number: 1, par: 4, strokeIndex: 5, yardage: 300)
        context.insert(hole1)
        
        let course = Course(name: "Test Course", location: "Test Location", holes: [hole1])
        context.insert(course)
        
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        context.insert(gameType)
        
        let game = Game(
            gameType: gameType,
            course: course,
            players: [player1, player2],
            currentHole: 1,
            settings: GameSettings()
        )
        context.insert(game)
        
        // Initial scores: player1 wins (net 3 vs net 5)
        let score1_1 = HoleScore(
            holeNumber: 1,
            player: player1,
            game: game,
            grossScore: 4,
            strokesReceived: 1, // net 3
            hitGreen: nil,
            distanceToPin: nil
        )
        let score1_2 = HoleScore(
            holeNumber: 1,
            player: player2,
            game: game,
            grossScore: 5,
            strokesReceived: 0, // net 5
            hitGreen: nil,
            distanceToPin: nil
        )
        context.insert(score1_1)
        context.insert(score1_2)
        
        try context.save()
        
        // Calculate initial standings
        let snapshot1 = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 1)
        let skins1 = SkinsCalculator().calculate(game: snapshot1)
        let payouts1 = PayoutCalculator().calculate(game: snapshot1, skins: skins1, par3s: [])
        
        // Verify player1 won
        #expect(skins1.first?.winnerId == player1.id)
        let player1Payout1 = payouts1.first { $0.playerId == player1.id }
        #expect(player1Payout1?.skinsWon == 1.00) // 0.50 * 2 players
        
        // Edit score: player2 now wins (net 4 vs net 5)
        score1_1.grossScore = 5 // net 4 (5 - 1)
        score1_2.grossScore = 4 // net 4 (4 - 0), but player2 wins on tie-break or we can make it net 3
        // Actually, let's make player2 clearly win
        score1_2.grossScore = 3 // net 3 (3 - 0)
        
        try context.save()
        
        // Recalculate standings
        let snapshot2 = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 1)
        let skins2 = SkinsCalculator().calculate(game: snapshot2)
        let payouts2 = PayoutCalculator().calculate(game: snapshot2, skins: skins2, par3s: [])
        
        // Verify player2 now wins
        #expect(skins2.first?.winnerId == player2.id)
        let player2Payout2 = payouts2.first { $0.playerId == player2.id }
        #expect(player2Payout2?.skinsWon == 1.00)
        
        // Verify player1 no longer wins
        let player1Payout2 = payouts2.first { $0.playerId == player1.id }
        #expect(player1Payout2?.skinsWon == 0.00)
    }
}


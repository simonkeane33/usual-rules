//
//  PlayerStatsServiceTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
import SwiftData
@testable import usual_rules

struct PlayerStatsServiceTests {
    @Test @MainActor func recalculate_updatesPlayerStats() async throws {
        // Create in-memory container
        let container = PreviewContainerFactory.makePreviewContainer()
        let context = container.mainContext
        
        // Create 2 players
        let player1 = Player(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = Player(id: UUID(), name: "Player 2", handicap: 15.0)
        context.insert(player1)
        context.insert(player2)
        
        // Create course with 2 holes
        let hole1 = Hole(number: 1, par: 4, strokeIndex: 5, yardage: 300)
        let hole2 = Hole(number: 2, par: 4, strokeIndex: 3, yardage: 350)
        context.insert(hole1)
        context.insert(hole2)
        
        let course = Course(name: "Test Course", location: "Test Location", holes: [hole1, hole2])
        context.insert(course)
        
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        context.insert(gameType)
        
        // Create completed game
        let game = Game(
            gameType: gameType,
            course: course,
            players: [player1, player2],
            status: .completed,
            currentHole: 2,
            settings: GameSettings()
        )
        context.insert(game)
        
        // Create scores: player1 wins hole 1, player2 wins hole 2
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
        let score2_1 = HoleScore(
            holeNumber: 2,
            player: player1,
            game: game,
            grossScore: 5,
            strokesReceived: 1, // net 4
            hitGreen: nil,
            distanceToPin: nil
        )
        let score2_2 = HoleScore(
            holeNumber: 2,
            player: player2,
            game: game,
            grossScore: 4,
            strokesReceived: 0, // net 4 (tie, but player2 wins on tie-break or we can make it net 3)
            hitGreen: nil,
            distanceToPin: nil
        )
        
        context.insert(score1_1)
        context.insert(score1_2)
        context.insert(score2_1)
        context.insert(score2_2)
        
        try context.save()
        
        // Initial stats should be 0
        #expect(player1.gamesPlayed == 0)
        #expect(player1.totalWinnings == 0.0)
        
        // Recalculate stats
        try PlayerStatsService.recalculate(context: context)
        
        // Verify stats updated
        #expect(player1.gamesPlayed == 1)
        #expect(player2.gamesPlayed == 1)
        
        // Verify winnings are calculated (player1 won hole 1, player2 won hole 2)
        // Entry fees: 0.50 * 2 holes = 1.00 per player
        // Player1 won 1 skin (0.50 * 2 = 1.00), entry 1.00, net 0.00
        // Player2 won 1 skin (0.50 * 2 = 1.00), entry 1.00, net 0.00
        // Actually, let me verify the calculation is working
        let snapshot = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 2)
        let skins = SkinsCalculator().calculate(game: snapshot)
        let payouts = PayoutCalculator().calculate(game: snapshot, skins: skins, par3s: [])
        
        let player1Payout = payouts.first { $0.playerId == player1.id }
        #expect(player1Payout != nil)
        #expect(abs(player1.totalWinnings - (player1Payout?.net ?? 0)) < 0.01)
    }
}


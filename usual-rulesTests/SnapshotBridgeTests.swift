//
//  SnapshotBridgeTests.swift
//  usual-rulesTests
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import Testing
import SwiftData
@testable import usual_rules

struct SnapshotBridgeTests {
    @Test @MainActor func makeSnapshot_createsCorrectSnapshot() async throws {
        // Create in-memory container
        let container = PreviewContainerFactory.makePreviewContainer()
        let context = container.mainContext
        
        // Create test data
        let player1 = Player(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = Player(id: UUID(), name: "Player 2", handicap: 15.0)
        context.insert(player1)
        context.insert(player2)
        
        let hole1 = Hole(number: 1, par: 4, strokeIndex: 5, yardage: 300)
        let hole2 = Hole(number: 2, par: 3, strokeIndex: 13, yardage: 150)
        context.insert(hole1)
        context.insert(hole2)
        
        let course = Course(name: "Test Course", location: "Test Location", holes: [hole1, hole2])
        context.insert(course)
        
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        context.insert(gameType)
        
        let game = Game(
            gameType: gameType,
            course: course,
            players: [player1, player2],
            currentHole: 1,
            settings: GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        )
        context.insert(game)
        
        // Create scores
        let score1 = HoleScore(
            holeNumber: 1,
            player: player1,
            game: game,
            grossScore: 4,
            strokesReceived: 1,
            hitGreen: nil,
            distanceToPin: nil
        )
        let score2 = HoleScore(
            holeNumber: 1,
            player: player2,
            game: game,
            grossScore: 5,
            strokesReceived: 0,
            hitGreen: nil,
            distanceToPin: nil
        )
        context.insert(score1)
        context.insert(score2)
        
        try context.save()
        
        // Create snapshot
        let snapshot = SnapshotBridge.makeSnapshot(game: game)
        
        // Verify snapshot
        #expect(snapshot.players.count == 2)
        #expect(snapshot.holes.count == 2)
        #expect(snapshot.scores.count == 2)
        
        // Verify players
        let player1Snapshot = snapshot.players.first { $0.id == player1.id }
        #expect(player1Snapshot?.name == "Player 1")
        #expect(player1Snapshot?.handicap == 10)
        
        // Verify scores
        let score1Snapshot = snapshot.scores.first { $0.playerId == player1.id && $0.holeNumber == 1 }
        #expect(score1Snapshot?.grossScore == 4)
        #expect(score1Snapshot?.strokesReceived == 1)
        #expect(score1Snapshot?.netScore == 3) // 4 - 1
    }
    
    @Test @MainActor func completedSnapshot_onlyIncludesCompletedHoles() async throws {
        // Create in-memory container
        let container = PreviewContainerFactory.makePreviewContainer()
        let context = container.mainContext
        
        // Create test data
        let player1 = Player(id: UUID(), name: "Player 1", handicap: 10.0)
        let player2 = Player(id: UUID(), name: "Player 2", handicap: 15.0)
        context.insert(player1)
        context.insert(player2)
        
        let hole1 = Hole(number: 1, par: 4, strokeIndex: 5, yardage: 300)
        let hole2 = Hole(number: 2, par: 3, strokeIndex: 13, yardage: 150)
        context.insert(hole1)
        context.insert(hole2)
        
        let course = Course(name: "Test Course", location: "Test Location", holes: [hole1, hole2])
        context.insert(course)
        
        let gameType = GameType(name: "Test Type", skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        context.insert(gameType)
        
        let game = Game(
            gameType: gameType,
            course: course,
            players: [player1, player2],
            currentHole: 2,
            settings: GameSettings(skinsValuePerPlayer: 0.50, par3ValuePerPlayer: 1.00)
        )
        context.insert(game)
        
        // Create scores for hole 1 (complete) and hole 2 (incomplete)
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
        // Hole 2 incomplete (missing player2 score)
        let score2_1 = HoleScore(
            holeNumber: 2,
            player: player1,
            game: game,
            grossScore: 3,
            strokesReceived: 0,
            hitGreen: true,
            distanceToPin: 2.5
        )
        
        context.insert(score1_1)
        context.insert(score1_2)
        context.insert(score2_1)
        
        try context.save()
        
        // Create completed snapshot up to hole 1
        let snapshot = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 1)
        
        // Should only include hole 1 scores (complete)
        #expect(snapshot.scores.count == 2)
        #expect(snapshot.scores.allSatisfy { $0.holeNumber == 1 })
        
        // Create completed snapshot up to hole 2
        let snapshot2 = SnapshotBridge.completedSnapshot(game: game, upToHoleInclusive: 2)
        
        // Should still only include hole 1 scores (hole 2 is incomplete)
        #expect(snapshot2.scores.count == 2)
        #expect(snapshot2.scores.allSatisfy { $0.holeNumber == 1 })
    }
}


//
//  SnapshotBridge.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Bridge between SwiftData models and Phase 2 snapshot structures
struct SnapshotBridge {
    /// Convert a Game model to a GameSnapshot
    static func makeSnapshot(game: Game) -> GameSnapshot {
        let players = game.players.map { player in
            PlayerSnapshot(id: player.id, name: player.name, handicap: player.handicap)
        }
        
        let holes = game.course.holes.sorted { $0.number < $1.number }.map { hole in
            HoleSnapshot(number: hole.number, par: hole.par, strokeIndex: hole.strokeIndex)
        }
        
        let scores = game.scores.map { score in
            HoleScoreSnapshot(
                holeNumber: score.holeNumber,
                playerId: score.player.id,
                grossScore: score.grossScore,
                strokesReceived: score.strokesReceived,
                hitGreen: score.hitGreen,
                distanceToPin: score.distanceToPin
            )
        }
        
        return GameSnapshot(
            players: players,
            holes: holes,
            settings: game.settings,
            scores: scores
        )
    }
    
    /// Create a snapshot with only completed holes (up to and including specified hole)
    static func completedSnapshot(game: Game, upToHoleInclusive: Int) -> GameSnapshot {
        let players = game.players.map { player in
            PlayerSnapshot(id: player.id, name: player.name, handicap: player.handicap)
        }
        
        let holes = game.course.holes
            .sorted { $0.number < $1.number }
            .filter { $0.number <= upToHoleInclusive }
            .map { hole in
                HoleSnapshot(number: hole.number, par: hole.par, strokeIndex: hole.strokeIndex)
            }
        
        // Only include scores for completed holes where all players have gross scores
        let completedHoleNumbers = Set(holes.map { $0.number })
        var scores: [HoleScoreSnapshot] = []
        
        for holeNumber in completedHoleNumbers {
            let holeScores = game.scores.filter { $0.holeNumber == holeNumber }
            // Check if hole is complete (all players have scores)
            if holeScores.count == game.players.count,
               holeScores.allSatisfy({ $0.grossScore != nil }) {
                scores.append(contentsOf: holeScores.map { score in
                    HoleScoreSnapshot(
                        holeNumber: score.holeNumber,
                        playerId: score.player.id,
                        grossScore: score.grossScore,
                        strokesReceived: score.strokesReceived,
                        hitGreen: score.hitGreen,
                        distanceToPin: score.distanceToPin
                    )
                })
            }
        }
        
        return GameSnapshot(
            players: players,
            holes: holes,
            settings: game.settings,
            scores: scores
        )
    }
}


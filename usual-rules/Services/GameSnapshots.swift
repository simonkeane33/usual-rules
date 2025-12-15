//
//  GameSnapshots.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// Lightweight snapshot structures for pure calculation logic
/// These are used instead of SwiftData models to keep calculators testable and deterministic

struct HoleSnapshot: Hashable {
    let number: Int
    let par: Int
    let strokeIndex: Int
    let isPar3: Bool
    
    init(number: Int, par: Int, strokeIndex: Int) {
        self.number = number
        self.par = par
        self.strokeIndex = strokeIndex
        self.isPar3 = par == 3
    }
}

struct PlayerSnapshot: Hashable {
    let id: UUID
    let name: String
    let handicap: Double
}

struct HoleScoreSnapshot: Hashable {
    let holeNumber: Int
    let playerId: UUID
    var grossScore: Int?
    var strokesReceived: Int
    var hitGreen: Bool?
    var distanceToPin: Double?
    
    var netScore: Int? {
        guard let grossScore else { return nil }
        return grossScore - strokesReceived
    }
}

struct GameSnapshot {
    let players: [PlayerSnapshot]
    let holes: [HoleSnapshot]
    let settings: GameSettings
    let scores: [HoleScoreSnapshot]
    
    /// Get all scores for a specific hole number
    func scores(for holeNumber: Int) -> [HoleScoreSnapshot] {
        scores.filter { $0.holeNumber == holeNumber }
    }
    
    /// Get hole snapshot by number
    func hole(_ number: Int) -> HoleSnapshot? {
        holes.first { $0.number == number }
    }
    
    /// Get all par 3 holes, sorted by number
    func par3Holes() -> [HoleSnapshot] {
        holes.filter { $0.isPar3 }.sorted { $0.number < $1.number }
    }
}


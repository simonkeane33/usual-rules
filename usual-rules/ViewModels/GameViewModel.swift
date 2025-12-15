//
//  GameViewModel.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@MainActor
class GameViewModel: ObservableObject {
    let game: Game
    private let validationService = ValidationService()
    private let livePotService = LivePotService()
    
    @Published var selectedHole: Int
    
    init(game: Game) {
        self.game = game
        self.selectedHole = game.currentHole
    }
    
    var currentHole: Hole? {
        game.course.holes.first { $0.number == game.currentHole }
    }
    
    var selectedHoleInfo: Hole? {
        game.course.holes.first { $0.number == selectedHole }
    }
    
    var scoresForCurrentHole: [HoleScore] {
        game.scores
            .filter { $0.holeNumber == game.currentHole }
            .sorted { $0.player.name < $1.player.name }
    }
    
    var scoresForSelectedHole: [HoleScore] {
        game.scores
            .filter { $0.holeNumber == selectedHole }
            .sorted { $0.player.name < $1.player.name }
    }
    
    var isViewingCurrentHole: Bool {
        selectedHole == game.currentHole
    }
    
    var isViewingCompletedHole: Bool {
        selectedHole < game.currentHole && GameProgressService.isHoleComplete(game: game, holeNumber: selectedHole)
    }
    
    var isViewingFutureHole: Bool {
        selectedHole > game.currentHole
    }
    
    var canCompleteHole: Bool {
        // Only allow completing the current hole
        guard isViewingCurrentHole else { return false }
        
        let holeScores = scoresForCurrentHole
        let players = game.players
        
        return validationService.canCompleteHole(
            players: players.map { PlayerSnapshot(id: $0.id, name: $0.name, handicap: $0.handicap) },
            holeScores: holeScores.map { score in
                HoleScoreSnapshot(
                    holeNumber: score.holeNumber,
                    playerId: score.player.id,
                    grossScore: score.grossScore,
                    strokesReceived: score.strokesReceived,
                    hitGreen: score.hitGreen,
                    distanceToPin: score.distanceToPin
                )
            },
            hole: currentHole
        )
    }
    
    /// Check if closest selection is required for selected hole
    var requiresClosestSelection: Bool {
        guard let hole = selectedHoleInfo, hole.isPar3 else { return false }
        let eligible = eligiblePar3PlayersForSelectedHole()
        return eligible.count >= 2
    }
    
    var skinsPot: Double {
        livePotService.skinsPotForCurrentHole(game: game)
    }
    
    var par3Pot: Double? {
        livePotService.par3PotForCurrentHole(game: game)
    }
    
    func updateScore(_ holeScore: HoleScore, grossScore: Int?, context: ModelContext) {
        if let score = grossScore {
            guard validationService.isValidScore(score) else {
                return
            }
            holeScore.grossScore = score
        } else {
            holeScore.grossScore = nil
        }
        holeScore.lastEditedAt = Date()
        game.lastModifiedAt = Date()
        try? context.save()
    }
    
    func updateHitGreen(_ holeScore: HoleScore, hitGreen: Bool?, context: ModelContext) {
        holeScore.hitGreen = hitGreen
        holeScore.lastEditedAt = Date()
        game.lastModifiedAt = Date()
        try? context.save()
    }
    
    func updateDistanceToPin(_ holeScore: HoleScore, distance: Double?, context: ModelContext) {
        if let dist = distance {
            guard validationService.isValidDistanceToPin(dist) else {
                return
            }
            holeScore.distanceToPin = dist
        } else {
            holeScore.distanceToPin = nil
        }
        holeScore.lastEditedAt = Date()
        game.lastModifiedAt = Date()
        try? context.save()
    }
    
    /// Get eligible Par 3 players for the current hole
    func eligiblePar3PlayersForCurrentHole() -> [HoleScore] {
        guard let hole = currentHole, hole.isPar3 else { return [] }
        return scoresForCurrentHole.filter { score in
            guard let grossScore = score.grossScore,
                  score.hitGreen == true else {
                return false
            }
            return grossScore <= hole.par
        }
    }
    
    /// Get eligible Par 3 players for the selected hole
    func eligiblePar3PlayersForSelectedHole() -> [HoleScore] {
        guard let hole = selectedHoleInfo, hole.isPar3 else { return [] }
        return scoresForSelectedHole.filter { score in
            guard let grossScore = score.grossScore,
                  score.hitGreen == true else {
                return false
            }
            return grossScore <= hole.par
        }
    }
    
    /// Set a player as closest to pin (mutually exclusive)
    func setClosestToPin(playerId: UUID, holeNumber: Int, context: ModelContext) {
        // Get all scores for this hole
        let holeScores = game.scores.filter { $0.holeNumber == holeNumber }
        
        // Set selected player's distanceToPin = 0 (marker for closest)
        // Clear all others (set to nil)
        for score in holeScores {
            if score.player.id == playerId {
                score.distanceToPin = 0
            } else {
                score.distanceToPin = nil
            }
            score.lastEditedAt = Date()
        }
        
        game.lastModifiedAt = Date()
        try? context.save()
    }
    
    /// Clear closest to pin marker if this player is currently marked
    func clearClosestToPinIfSelected(playerId: UUID, holeNumber: Int, context: ModelContext) {
        let holeScores = game.scores.filter { $0.holeNumber == holeNumber }
        
        if let score = holeScores.first(where: { $0.player.id == playerId }),
           score.distanceToPin == 0 {
            score.distanceToPin = nil
            score.lastEditedAt = Date()
            game.lastModifiedAt = Date()
            try? context.save()
        }
    }
    
    /// Check if a player is eligible for Par 3 closest selection
    func isPlayerEligibleForPar3Closest(_ holeScore: HoleScore) -> Bool {
        guard let hole = selectedHoleInfo, hole.isPar3 else { return false }
        guard let grossScore = holeScore.grossScore else { return false }
        return holeScore.hitGreen == true && grossScore <= hole.par
    }
    
    func completeHole(context: ModelContext) -> Bool {
        guard canCompleteHole else { return false }
        
        // Save current state
        game.lastModifiedAt = Date()
        try? context.save()
        
        // Advance to next hole
        if game.currentHole < 18 {
            game.currentHole += 1
            // Update selected hole to match current hole
            selectedHole = game.currentHole
        } else {
            // Hole 18 completed - mark game as completed
            game.status = .completed
            game.completedAt = Date()
            try? context.save()
            
            // Recalculate player stats
            try? PlayerStatsService.recalculate(context: context)
            
            return true // Game completed
        }
        
        try? context.save()
        return false // Game still in progress
    }
    
    var canGoToPreviousHole: Bool {
        game.currentHole > 1
    }
    
    func goToPreviousHole() {
        guard canGoToPreviousHole else { return }
        game.currentHole -= 1
        selectedHole = game.currentHole
    }
    
    var canUndoLastHole: Bool {
        guard game.status == .inProgress else { return false }
        guard game.currentHole > 1 else { return false }
        return GameProgressService.isHoleComplete(game: game, holeNumber: game.currentHole - 1)
    }
    
    func undoLastHole(context: ModelContext) {
        guard canUndoLastHole else { return }
        
        let undoHole = game.currentHole - 1
        
        // Clear all scores for that hole
        let holeScores = game.scores.filter { $0.holeNumber == undoHole }
        for score in holeScores {
            score.grossScore = nil
            score.hitGreen = nil
            score.distanceToPin = nil
            score.lastEditedAt = Date()
        }
        
        // Move back to that hole
        game.currentHole = undoHole
        selectedHole = undoHole
        game.lastModifiedAt = Date()
        
        try? context.save()
    }
}


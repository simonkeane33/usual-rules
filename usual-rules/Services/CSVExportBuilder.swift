//
//  CSVExportBuilder.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

struct CSVExportBuilder {
    /// Build CSV text for payouts
    static func payoutsCSV(game: Game, payouts: [PayoutSummary]) -> String {
        var csv = "Player Name,Skins Won,Par 3 Won,Entry Fees,Net\n"
        
        let sortedPayouts = payouts.sorted { $0.totalWon > $1.totalWon }
        for payout in sortedPayouts {
            let playerName = game.players.first { $0.id == payout.playerId }?.name ?? "Unknown"
            csv += String(format: "%@,%.2f,%.2f,%.2f,%.2f\n",
                         escapeCSV(playerName),
                         payout.skinsWon,
                         payout.par3Won,
                         payout.entryFees,
                         payout.net)
        }
        
        return csv
    }
    
    /// Build CSV text for hole scores
    static func holesCSV(game: Game) -> String {
        var csv = "Hole Number,Player Name,Gross Score,Strokes Received,Net Score,Hit Green,Closest to Pin\n"
        
        let sortedScores = game.scores.sorted { score1, score2 in
            if score1.holeNumber != score2.holeNumber {
                return score1.holeNumber < score2.holeNumber
            }
            return score1.player.name < score2.player.name
        }
        
        for score in sortedScores {
            let playerName = score.player.name
            let grossScore = score.grossScore.map { String($0) } ?? ""
            let netScore: String
            if let gross = score.grossScore {
                netScore = String(gross - score.strokesReceived)
            } else {
                netScore = ""
            }
            let hitGreen = score.hitGreen.map { $0 ? "Yes" : "No" } ?? ""
            let closestToPin = (score.distanceToPin == 0) ? "Yes" : "No"
            
            csv += String(format: "%d,%@,%@,%d,%@,%@,%@\n",
                         score.holeNumber,
                         escapeCSV(playerName),
                         grossScore,
                         score.strokesReceived,
                         netScore,
                         hitGreen,
                         closestToPin)
        }
        
        return csv
    }
    
    /// Build combined CSV with both payouts and hole scores
    static func buildCSV(game: Game, payouts: [PayoutSummary]) -> String {
        var csv = "=== GOLF SKINS GAME RESULTS ===\n"
        csv += "Course: \(game.course.name)\n"
        csv += "Date: \(game.startedAt.formatted(date: .abbreviated, time: .shortened))\n\n"
        
        csv += "=== PAYOUTS ===\n"
        csv += payoutsCSV(game: game, payouts: payouts)
        csv += "\n"
        
        csv += "=== HOLE SCORES ===\n"
        csv += holesCSV(game: game)
        
        return csv
    }
    
    /// Escape CSV field (handle commas and quotes)
    private static func escapeCSV(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            return "\"" + field.replacingOccurrences(of: "\"", with: "\"\"") + "\""
        }
        return field
    }
}


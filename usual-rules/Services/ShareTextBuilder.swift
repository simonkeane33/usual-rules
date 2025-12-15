//
//  ShareTextBuilder.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

struct ShareTextBuilder {
    static func build(
        game: Game,
        payouts: [PayoutSummary],
        settlements: [SettlementLine],
        skins: [SkinResult],
        par3s: [Par3Result]
    ) -> String {
        var text = "Golf Skins Game Results\n"
        text += "=====================\n\n"
        
        // Course and date
        text += "Course: \(game.course.name)\n"
        text += "Date: \(game.startedAt.formatted(date: .abbreviated, time: .shortened))\n\n"
        
        // Player results
        text += "Final Results:\n"
        text += "-------------\n"
        
        let sortedPayouts = payouts.sorted { $0.totalWon > $1.totalWon }
        for payout in sortedPayouts {
            let playerName = game.players.first { $0.id == payout.playerId }?.name ?? "Unknown"
            text += "\(playerName):\n"
            text += String(format: "  Total Won: €%.2f\n", payout.totalWon)
            text += String(format: "  Entry Fees: €%.2f\n", payout.entryFees)
            text += String(format: "  Net: €%.2f\n\n", payout.net)
        }
        
        // Settlements
        if !settlements.isEmpty {
            text += "Settlements:\n"
            text += "-----------\n"
            for settlement in settlements {
                let fromName = game.players.first { $0.id == settlement.fromPlayerId }?.name ?? "Unknown"
                let toName = game.players.first { $0.id == settlement.toPlayerId }?.name ?? "Unknown"
                text += String(format: "%@ pays %@ €%.2f\n", fromName, toName, settlement.amount)
            }
            text += "\n"
        }
        
        return text
    }
}


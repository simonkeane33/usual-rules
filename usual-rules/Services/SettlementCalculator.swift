//
//  SettlementCalculator.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

/// A single settlement transaction
struct SettlementLine: Equatable {
    let fromPlayerId: UUID
    let toPlayerId: UUID
    let amount: Double
}

/// Calculator for minimizing settlement transactions
/// Uses greedy algorithm to minimize number of payments
struct SettlementCalculator {
    /// Calculate settlement transactions from payouts
    /// - Parameter payouts: Array of PayoutSummary per player
    /// - Returns: Array of SettlementLine representing who pays whom
    ///
    /// Rules:
    /// - Players with negative net pay players with positive net
    /// - Greedy approach: sort debtors (most negative first), creditors (most positive first)
    /// - Pay min(owed, due) until balanced
    /// - All amounts rounded to 2 decimals
    func settlements(from payouts: [PayoutSummary]) -> [SettlementLine] {
        var settlements: [SettlementLine] = []
        
        // Separate debtors (negative net) and creditors (positive net)
        var debtors = payouts.filter { $0.net < 0 }.sorted { $0.net < $1.net } // most negative first
        var creditors = payouts.filter { $0.net > 0 }.sorted { $0.net > $1.net } // most positive first
        
        // Process each debtor
        var debtorIndex = 0
        var creditorIndex = 0
        
        while debtorIndex < debtors.count && creditorIndex < creditors.count {
            var debtor = debtors[debtorIndex]
            var creditor = creditors[creditorIndex]
            
            // Calculate amount to transfer
            let amountOwed = abs(debtor.net)
            let amountDue = creditor.net
            let transferAmount = min(amountOwed, amountDue)
            
            // Round to 2 decimals
            let roundedAmount = round(transferAmount * 100) / 100
            
            if roundedAmount > 0 {
                settlements.append(SettlementLine(
                    fromPlayerId: debtor.playerId,
                    toPlayerId: creditor.playerId,
                    amount: roundedAmount
                ))
            }
            
            // Update balances (debtor pays, so their net becomes less negative)
            // Creditor receives, so their net becomes less positive
            let newDebtorNet = debtor.net + roundedAmount
            let newCreditorNet = creditor.net - roundedAmount
            
            debtor = PayoutSummary(
                playerId: debtor.playerId,
                skinsWon: debtor.skinsWon,
                par3Won: debtor.par3Won,
                totalWon: debtor.totalWon,
                entryFees: debtor.entryFees,
                net: newDebtorNet
            )
            
            creditor = PayoutSummary(
                playerId: creditor.playerId,
                skinsWon: creditor.skinsWon,
                par3Won: creditor.par3Won,
                totalWon: creditor.totalWon,
                entryFees: creditor.entryFees,
                net: newCreditorNet
            )
            
            // Update arrays
            debtors[debtorIndex] = debtor
            creditors[creditorIndex] = creditor
            
            // Move to next debtor/creditor if balanced
            if abs(newDebtorNet) < 0.01 {
                debtorIndex += 1
            }
            if newCreditorNet < 0.01 {
                creditorIndex += 1
            }
        }
        
        return settlements
    }
}


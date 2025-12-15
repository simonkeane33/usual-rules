//
//  HandicapCalculator.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

struct HandicapCalculator {
    /// Calculates the number of strokes received on a hole based on handicap and stroke index.
    /// - Parameters:
    ///   - handicap: Player's handicap (0.0...54.0), rounded for calculation
    ///   - strokeIndex: Hole's stroke index (1...18)
    /// - Returns: Number of strokes received on this hole
    ///
    /// Rules:
    /// - Handicap is rounded to nearest integer for stroke calculation (WHS standard)
    /// - Handicap 0...18: 1 stroke on holes where SI ≤ rounded handicap
    /// - Handicap 19...36: 1 stroke on all holes + extra stroke on holes where SI ≤ (rounded handicap - 18)
    /// - Handicap 37...54: 2 strokes on all holes + extra stroke on holes where SI ≤ (rounded handicap - 36)
    static func strokesReceived(handicap: Double, strokeIndex: Int) -> Int {
        // WHS handicaps are applied based on rounded value
        let roundedHandicap = Int(handicap.rounded())
        
        guard roundedHandicap >= 0 && roundedHandicap <= 54 else {
            return 0
        }
        
        guard strokeIndex >= 1 && strokeIndex <= 18 else {
            return 0
        }
        
        if roundedHandicap <= 18 {
            // 0...18: 1 stroke on SI ≤ rounded handicap
            return strokeIndex <= roundedHandicap ? 1 : 0
        } else if roundedHandicap <= 36 {
            // 19...36: 1 stroke on all holes + extra on SI ≤ (rounded handicap - 18)
            let extraStrokes = strokeIndex <= (roundedHandicap - 18) ? 1 : 0
            return 1 + extraStrokes
        } else {
            // 37...54: 2 strokes on all holes + extra on SI ≤ (rounded handicap - 36)
            let extraStrokes = strokeIndex <= (roundedHandicap - 36) ? 1 : 0
            return 2 + extraStrokes
        }
    }
}


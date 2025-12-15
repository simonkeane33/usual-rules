//
//  HoleScore.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@Model
final class HoleScore {
    var id: UUID
    var holeNumber: Int
    var player: Player
    var game: Game?
    var grossScore: Int?
    var strokesReceived: Int
    var netScore: Int?
    var hitGreen: Bool?
    var distanceToPin: Double?
    var lastEditedAt: Date?
    
    init(
        id: UUID = UUID(),
        holeNumber: Int,
        player: Player,
        game: Game? = nil,
        grossScore: Int? = nil,
        strokesReceived: Int = 0,
        netScore: Int? = nil,
        hitGreen: Bool? = nil,
        distanceToPin: Double? = nil,
        lastEditedAt: Date? = nil
    ) {
        self.id = id
        self.holeNumber = holeNumber
        self.player = player
        self.game = game
        self.grossScore = grossScore
        self.strokesReceived = strokesReceived
        self.netScore = netScore
        self.hitGreen = hitGreen
        self.distanceToPin = distanceToPin
        self.lastEditedAt = lastEditedAt
    }
    
    // Computed net score if grossScore is available
    func calculateNetScore() -> Int? {
        guard let gross = grossScore else { return nil }
        return gross - strokesReceived
    }
}


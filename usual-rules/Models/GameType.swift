//
//  GameType.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@Model
final class GameType {
    var id: UUID
    var name: String
    var skinsValuePerPlayer: Double
    var par3ValuePerPlayer: Double
    var descriptionText: String
    var isDefault: Bool
    var createdAt: Date
    
    init(
        id: UUID = UUID(),
        name: String,
        skinsValuePerPlayer: Double = 0.50,
        par3ValuePerPlayer: Double = 1.00,
        descriptionText: String = "",
        isDefault: Bool = false,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.skinsValuePerPlayer = skinsValuePerPlayer
        self.par3ValuePerPlayer = par3ValuePerPlayer
        self.descriptionText = descriptionText
        self.isDefault = isDefault
        self.createdAt = createdAt
    }
}


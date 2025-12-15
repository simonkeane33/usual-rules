//
//  GameSettings.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation

struct GameSettings: Codable, Hashable {
    var skinsValuePerPlayer: Double
    var par3ValuePerPlayer: Double
    var currency: String
    var distanceUnit: String
    
    init(
        skinsValuePerPlayer: Double = 0.50,
        par3ValuePerPlayer: Double = 1.00,
        currency: String = "EUR",
        distanceUnit: String = "meters"
    ) {
        self.skinsValuePerPlayer = skinsValuePerPlayer
        self.par3ValuePerPlayer = par3ValuePerPlayer
        self.currency = currency
        self.distanceUnit = distanceUnit
    }
}


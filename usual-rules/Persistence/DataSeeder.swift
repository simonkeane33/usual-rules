//
//  DataSeeder.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

struct DataSeeder {
    static func seedIfNeeded(context: ModelContext) throws {
        // Check if GameTypes exist
        let gameTypeDescriptor = FetchDescriptor<GameType>()
        let existingGameTypes = try context.fetch(gameTypeDescriptor)
        
        if existingGameTypes.isEmpty {
            let usualRules = GameType(
                name: "Usual Rules",
                skinsValuePerPlayer: 0.50,
                par3ValuePerPlayer: 1.00,
                descriptionText: "Standard skins and par-3 challenge game",
                isDefault: true
            )
            context.insert(usualRules)
        }
        
        // Check if Courses exist
        let courseDescriptor = FetchDescriptor<Course>()
        let existingCourses = try context.fetch(courseDescriptor)
        
        if existingCourses.isEmpty {
            let greystones = Course(
                name: "Greystones Golf Club",
                location: "Co. Wicklow, Ireland",
                defaultTee: "Green"
            )
            
            // Add all 18 holes
            let holes: [(Int, String, Int, Int, Int)] = [
                (1, "Pigs Hollow", 3, 13, 150),
                (2, "Crowe Abbey", 4, 5, 382),
                (3, "Sugar Loaf", 4, 1, 355),
                (4, "Garden", 4, 11, 322),
                (5, "La Touche", 3, 17, 107),
                (6, "Campbells", 4, 3, 325),
                (7, "View Rock", 4, 9, 276),
                (8, "Burnaby", 4, 15, 324),
                (9, "The Bell", 5, 7, 400),
                (10, "Ridge", 4, 2, 399),
                (11, "Oozler", 3, 16, 151),
                (12, "Spinney", 4, 8, 293),
                (13, "Narrows", 4, 10, 297),
                (14, "Dolly", 3, 18, 122),
                (15, "Mill", 5, 6, 468),
                (16, "Rookery", 3, 14, 134),
                (17, "Big Tree", 4, 4, 349),
                (18, "Farm", 4, 12, 330)
            ]
            
            for (number, name, par, strokeIndex, yardage) in holes {
                let hole = Hole(
                    number: number,
                    name: name,
                    par: par,
                    strokeIndex: strokeIndex,
                    yardage: yardage
                )
                greystones.holes.append(hole)
            }
            
            context.insert(greystones)
        }
        
        // Save context
        try context.save()
    }
}


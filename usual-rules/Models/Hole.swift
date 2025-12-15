//
//  Hole.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

@Model
final class Hole {
    var id: UUID
    var number: Int
    var name: String?
    var par: Int
    var strokeIndex: Int
    var yardage: Int
    
    init(
        id: UUID = UUID(),
        number: Int,
        name: String? = nil,
        par: Int,
        strokeIndex: Int,
        yardage: Int
    ) {
        self.id = id
        self.number = number
        self.name = name
        self.par = par
        self.strokeIndex = strokeIndex
        self.yardage = yardage
    }
    
    var isPar3: Bool {
        par == 3
    }
}


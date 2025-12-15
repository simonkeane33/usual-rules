//
//  PreviewContainerFactory.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import Foundation
import SwiftData

struct PreviewContainerFactory {
    static func makePreviewContainer() -> ModelContainer {
        let schema = Schema([
            Player.self,
            Course.self,
            Hole.self,
            GameType.self,
            Game.self,
            HoleScore.self
        ])
        
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create Preview ModelContainer: \(error)")
        }
    }
}


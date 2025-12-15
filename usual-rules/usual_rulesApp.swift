//
//  usual_rulesApp.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

@main
struct usual_rulesApp: App {
    let container: ModelContainer
    
    init() {
        container = ModelContainerFactory.makeMainContainer()
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .modelContainer(container)
                .task {
                    do {
                        let context = container.mainContext
                        try DataSeeder.seedIfNeeded(context: context)
                    } catch {
                        print("Failed to seed data: \(error)")
                    }
                }
        }
    }
}

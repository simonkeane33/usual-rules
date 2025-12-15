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
    @AppStorage("appearanceMode") private var appearanceMode: Int = AppearanceMode.system.rawValue
    
    init() {
        container = ModelContainerFactory.makeMainContainer()
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .modelContainer(container)
                .preferredColorScheme(AppearanceMode(rawValue: appearanceMode)?.colorScheme)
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

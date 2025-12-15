//
//  AppRootView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct AppRootView: View {
    @AppStorage("selectedGameTypeId") private var selectedGameTypeId: String?
    @AppStorage("didCompleteOnboarding") private var didCompleteOnboarding = false
    @Query private var gameTypes: [GameType]
    @State private var hasSelectedGameType = false
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    
    var body: some View {
        NavigationStack {
            Group {
                if !didCompleteOnboarding {
                    OnboardingView()
                } else if hasSelectedGameType {
                    HomeView()
                } else {
                    SplashGameTypeView(onGameTypeSelected: {
                        hasSelectedGameType = true
                    })
                }
            }
            .task {
                // Check if we have a valid selected game type
                if let gameTypeId = selectedGameTypeId,
                   let uuid = UUID(uuidString: gameTypeId),
                   gameTypes.contains(where: { $0.id == uuid }) {
                    hasSelectedGameType = true
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .background {
                    // Auto-save on background
                    try? modelContext.save()
                }
            }
        }
    }
}


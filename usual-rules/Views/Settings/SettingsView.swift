//
//  SettingsView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var showingPlayers = false
    @State private var showingCourses = false
    @State private var showingDeleteAllConfirmation = false
    @AppStorage("appearanceMode") private var appearanceMode: Int = AppearanceMode.system.rawValue
    
    var body: some View {
        List {
            Section {
                NavigationLink {
                    PlayersListView()
                } label: {
                    Label("Players", systemImage: "person.2")
                }
                
                NavigationLink {
                    CoursesListView()
                } label: {
                    Label("Courses", systemImage: "flag")
                }
            }
            
            Section("Game Types") {
                NavigationLink {
                    GameTypesListView()
                } label: {
                    Label("Game Types", systemImage: "list.bullet")
                }
            }
            
            Section {
                Picker("Appearance", selection: $appearanceMode) {
                    ForEach(AppearanceMode.allCases) { mode in
                        Text(mode.title).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.segmented)
            } header: {
                Text("Display")
            } footer: {
                Text("Choose how the app should appear. System follows your device settings.")
            }
            
            Section("Preferences") {
                // Placeholder for future preferences
                HStack {
                    Text("Default Currency")
                    Spacer()
                    Text("EUR")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Default Distance Unit")
                    Spacer()
                    Text("Meters")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Help & Info") {
                NavigationLink {
                    HelpView()
                } label: {
                    Label("How to Use the App", systemImage: "questionmark.circle")
                }
                
                NavigationLink {
                    RulesView()
                } label: {
                    Label("Game Rules", systemImage: "book.fill")
                }
            }
            
            #if DEBUG
            Section("Developer") {
                Button {
                    showingDeleteAllConfirmation = true
                } label: {
                    Label("Delete All Games (Debug)", systemImage: "trash")
                }
                .foregroundStyle(.red)
            }
            #endif
        }
        .navigationTitle("Settings")
        .alert("Delete All Games?", isPresented: $showingDeleteAllConfirmation) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All", role: .destructive) {
                deleteAllGames()
            }
        } message: {
            Text("This will permanently delete ALL games from the database. This action cannot be undone.")
        }
    }
    
    private func deleteAllGames() {
        let descriptor = FetchDescriptor<Game>()
        if let allGames = try? modelContext.fetch(descriptor) {
            print("🐛 DEBUG: Deleting \(allGames.count) games from database")
            for game in allGames {
                modelContext.delete(game)
            }
            do {
                try modelContext.save()
                print("🐛 DEBUG: All games deleted successfully")
                
                // Recalculate player stats since games were deleted
                do {
                    try PlayerStatsService.recalculate(context: modelContext)
                    print("🐛 DEBUG: Player stats recalculated after deleting all games")
                } catch {
                    print("🐛 DEBUG: Stats recalculation failed: \(error)")
                }
            } catch {
                print("🐛 DEBUG: Failed to save deletion: \(error)")
            }
        } else {
            print("🐛 DEBUG: Failed to fetch games for deletion")
        }
    }
}

struct GameTypesListView: View {
    @Query private var gameTypes: [GameType]
    
    var body: some View {
        List {
            ForEach(gameTypes) { gameType in
                VStack(alignment: .leading, spacing: 4) {
                    Text(gameType.name)
                        .font(.headline)
                    Text("Skins: €\(gameType.skinsValuePerPlayer, specifier: "%.2f") per player")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Par 3s: €\(gameType.par3ValuePerPlayer, specifier: "%.2f") per player")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle("Game Types")
    }
}



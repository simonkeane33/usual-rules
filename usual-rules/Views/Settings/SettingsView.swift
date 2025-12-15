//
//  SettingsView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @State private var showingPlayers = false
    @State private var showingCourses = false
    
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
        }
        .navigationTitle("Settings")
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



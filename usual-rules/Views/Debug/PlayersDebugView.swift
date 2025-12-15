//
//  PlayersDebugView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct PlayersDebugView: View {
    @Query(sort: \Player.name) private var players: [Player]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddPlayer = false
    
    var body: some View {
        List {
            ForEach(players) { player in
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.headline)
                    HStack {
                        Text("Handicap: \(player.handicap, specifier: "%.1f")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        if player.isGuest {
                            Text("(Guest)")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .onDelete(perform: deletePlayers)
        }
        .navigationTitle("Players")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddPlayer = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddPlayer) {
            AddPlayerView()
        }
    }
    
    private func deletePlayers(offsets: IndexSet) {
        withAnimation {
            for index in offsets {
                modelContext.delete(players[index])
            }
        }
    }
}

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var name: String = ""
    @State private var handicap: Double = 0.0
    @State private var handicapText: String = "0.0"
    @State private var isGuest: Bool = false
    @State private var showingValidationError: String?
    
    var body: some View {
        NavigationStack {
            Form {
                TextField("Name", text: $name)
                
                VStack(alignment: .leading, spacing: 4) {
                    TextField("Handicap", text: $handicapText)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: handicapText) { _, newValue in
                            // Allow decimal input
                            if let value = Double(newValue) {
                                if value >= 0.0 && value <= 54.0 {
                                    handicap = value
                                    showingValidationError = nil
                                } else {
                                    showingValidationError = "Handicap must be between 0.0 and 54.0"
                                }
                            } else if newValue.isEmpty {
                                handicap = 0.0
                                showingValidationError = nil
                            } else {
                                showingValidationError = "Please enter a valid number"
                            }
                        }
                    
                    if let error = showingValidationError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                Toggle("Guest Player", isOn: $isGuest)
            }
            .navigationTitle("Add Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        savePlayer()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || showingValidationError != nil)
                }
            }
        }
    }
    
    private func savePlayer() {
        let player = Player(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            handicap: handicap,
            isGuest: isGuest
        )
        modelContext.insert(player)
        dismiss()
    }
}


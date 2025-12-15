//
//  NewGamePlayersStepView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct NewGamePlayersStepView: View {
    @ObservedObject var viewModel: NewGameViewModel
    let recentPlayers: [Player]
    let allPlayers: [Player]
    let onAddPlayer: () -> Void
    let onStartGame: () -> Void
    @Environment(\.modelContext) private var modelContext
    
    var body: some View {
        List {
            if !recentPlayers.isEmpty {
                Section("Recent Players") {
                    ForEach(recentPlayers) { player in
                        PlayerSelectionRow(
                            player: player,
                            isSelected: viewModel.selectedPlayers.contains(player.id),
                            onToggle: {
                                togglePlayer(player.id)
                            }
                        )
                    }
                }
            }
            
            Section("All Players") {
                ForEach(allPlayers) { player in
                    PlayerSelectionRow(
                        player: player,
                        isSelected: viewModel.selectedPlayers.contains(player.id),
                        onToggle: {
                            togglePlayer(player.id)
                        }
                    )
                }
            }
            
            Section {
                Button {
                    onAddPlayer()
                } label: {
                    Label("Add New Player", systemImage: "plus.circle")
                }
            }
        }
        .onChange(of: allPlayers.count) { _, _ in
            // Auto-select newly added player if only one was added
            if allPlayers.count == viewModel.selectedPlayers.count + 1 {
                if let newPlayer = allPlayers.first(where: { !viewModel.selectedPlayers.contains($0.id) }) {
                    if viewModel.selectedPlayers.count < 4 {
                        viewModel.selectedPlayers.insert(newPlayer.id)
                    }
                }
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Start Game") {
                    onStartGame()
                }
                .disabled(!viewModel.canStartGame)
            }
        }
    }
    
    private func togglePlayer(_ playerId: UUID) {
        if viewModel.selectedPlayers.contains(playerId) {
            viewModel.selectedPlayers.remove(playerId)
        } else {
            // Enforce 2-4 player limit
            if viewModel.selectedPlayers.count < 4 {
                viewModel.selectedPlayers.insert(playerId)
            }
        }
    }
}

struct PlayerSelectionRow: View {
    let player: Player
    let isSelected: Bool
    let onToggle: () -> Void
    
    var body: some View {
        Button {
            onToggle()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("Handicap: \(player.handicap)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.blue)
                } else {
                    Image(systemName: "circle")
                        .foregroundColor(.secondary)
                }
            }
        }
    }
}


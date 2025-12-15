//
//  PlayersListView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct PlayersListView: View {
    @Query(filter: #Predicate<Player> { $0.isGuest == false }, sort: \Player.name) private var players: [Player]
    @Environment(\.modelContext) private var modelContext
    @State private var selectedPlayer: Player?
    @State private var showEditPlayer = false
    @State private var playerToEdit: Player?
    @State private var playerToDelete: Player?
    @State private var showDeleteConfirmation = false
    @State private var deleteError: String?
    @State private var showDeleteError = false
    
    var body: some View {
        playerList
            .navigationTitle("Players")
            .sheet(isPresented: $showEditPlayer) {
                if let player = playerToEdit {
                    EditPlayerView(player: player)
                }
            }
            .alert("Delete Player?", isPresented: $showDeleteConfirmation) {
                Button("Cancel", role: .cancel) {
                    playerToDelete = nil
                }
                Button("Delete", role: .destructive) {
                    if let player = playerToDelete {
                        deletePlayer(player)
                    }
                    playerToDelete = nil
                }
            } message: {
                if let player = playerToDelete {
                    Text("Delete \(player.name)? This action cannot be undone.")
                }
            }
            .alert("Cannot Delete Player", isPresented: $showDeleteError) {
                Button("OK", role: .cancel) {
                    deleteError = nil
                    playerToDelete = nil
                }
            } message: {
                if let error = deleteError {
                    Text(error)
                }
            }
    }
    
    private var playerList: some View {
        List {
            if players.isEmpty {
                ContentUnavailableView {
                    Label("No Players", systemImage: "person.2")
                } description: {
                    Text("Add your first player to start tracking games.")
                }
            } else {
                ForEach(players) { player in
                    playerRow(player: player)
                }
            }
        }
    }
    
    private func playerRow(player: Player) -> some View {
        Button {
            playerToEdit = player
            showEditPlayer = true
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(player.name)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    HStack {
                        Text("Handicap: \(player.handicap, specifier: "%.1f")")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("•")
                            .foregroundColor(.secondary)
                        Text("Games: \(player.gamesPlayed)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("•")
                            .foregroundColor(.secondary)
                        Text("Net: €\(player.totalWinnings, specifier: "%.2f")")
                            .font(.caption)
                            .foregroundColor(player.totalWinnings >= 0 ? .green : .red)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                playerToDelete = player
                showDeleteConfirmation = true
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
    
    private func deletePlayer(_ player: Player) {
        // Check if player has any games
        let descriptor = FetchDescriptor<Game>()
        
        do {
            let allGames = try modelContext.fetch(descriptor)
            let playerGames = allGames.filter { game in
                game.players.contains { $0.id == player.id }
            }
            
            if !playerGames.isEmpty {
                deleteError = "\(player.name) has \(playerGames.count) game(s) in history and cannot be deleted. You can only delete players who haven't played any games."
                showDeleteError = true
                return
            }
            
            // No games, safe to delete
            withAnimation {
                modelContext.delete(player)
                try? modelContext.save()
            }
        } catch {
            deleteError = "Failed to check player's games. Please try again."
            showDeleteError = true
        }
    }
}

struct PlayerDetailView: View {
    let player: Player
    @Query private var allGames: [Game]
    @State private var showEditPlayer = false
    
    private var playerGames: [Game] {
        allGames.filter { game in
            game.players.contains { $0.id == player.id }
        }
        .sorted { $0.startedAt > $1.startedAt }
    }
    
    var body: some View {
        List {
            Section("Player Info") {
                HStack {
                    Text("Name:")
                    Spacer()
                    Text(player.name)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Handicap:")
                    Spacer()
                    Text("\(player.handicap, specifier: "%.1f")")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Games Played:")
                    Spacer()
                    Text("\(player.gamesPlayed)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Lifetime Net:")
                    Spacer()
                    Text("€\(player.totalWinnings, specifier: "%.2f")")
                        .foregroundColor(player.totalWinnings >= 0 ? .green : .red)
                }
            }
            
            Section("Recent Games") {
                if playerGames.isEmpty {
                    Text("No games yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(playerGames.prefix(10)) { game in
                        NavigationLink(value: game) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(game.course.name)
                                    .font(.headline)
                                Text(game.startedAt.formatted(date: .abbreviated, time: .shortened))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle(player.name)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showEditPlayer = true
                } label: {
                    Text("Edit")
                }
            }
        }
        .sheet(isPresented: $showEditPlayer) {
            EditPlayerView(player: player)
        }
        .navigationDestination(for: Game.self) { game in
            if game.status == .completed {
                GameSummaryView(game: game)
            } else {
                GameShellView(game: game)
            }
        }
    }
}


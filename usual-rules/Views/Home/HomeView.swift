//
//  HomeView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Query(sort: \Game.lastModifiedAt, order: .reverse) private var allGames: [Game]
    @Environment(\.modelContext) private var modelContext
    @State private var showingNewGame = false
    @State private var showingDebug = false
    @State private var gameToNavigate: Game?
    @State private var gameToDelete: Game?
    @State private var showingDeleteAlert = false
    @State private var gameToAbandon: Game?
    @State private var showingAbandonAlert = false
    @State private var showingErrorAlert = false
    @State private var errorType: ErrorAlertService.ErrorType?
    
    private var inProgressGames: [Game] {
        allGames.filter { $0.status == .inProgress }
    }
    
    private var completedGames: [Game] {
        allGames.filter { $0.status == .completed }
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Existing content (empty state or game list)
            Group {
                if allGames.isEmpty {
                    emptyStateView
                } else {
                    gameListView
                }
            }
            
            // Floating Action Button (only show when games exist)
            if !allGames.isEmpty {
                Button {
                    showingNewGame = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.accentColor)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Golf Skins")
        .navigationDestination(for: Game.self) { game in
            if game.status == .inProgress {
                GameView(game: game)
            } else if game.status == .completed {
                GameSummaryView(game: game)
            } else {
                GameShellView(game: game)
            }
        }
        .navigationDestination(item: $gameToNavigate) { game in
            GameShellView(game: game)
        }
        .toolbar {
            #if DEBUG
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    showingDebug = true
                } label: {
                    Text("Debug")
                }
            }
            #endif
            
            // Rules button
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    RulesView()
                } label: {
                    Label("Rules", systemImage: "book.fill")
                }
            }
            
            // Settings button
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Label("Settings", systemImage: "gear")
                }
            }
        }
        .sheet(isPresented: $showingNewGame) {
            NewGameFlowView { game in
                gameToNavigate = game
            }
        }
        .sheet(isPresented: $showingDebug) {
            NavigationStack {
                Phase1RootView()
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Done") {
                                showingDebug = false
                            }
                        }
                    }
            }
        }
        .alert("Delete Game?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {
                gameToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let game = gameToDelete {
                    deleteGame(game)
                    gameToDelete = nil
                }
            }
        } message: {
            Text("This will permanently delete this game and all its scores. This action cannot be undone.")
        }
        .alert("Abandon Game?", isPresented: $showingAbandonAlert) {
            Button("Cancel", role: .cancel) {
                gameToAbandon = nil
            }
            Button("Abandon", role: .destructive) {
                if let game = gameToAbandon {
                    abandonGame(game)
                    gameToAbandon = nil
                }
            }
        } message: {
            Text("This will mark the game as abandoned. You can still view it later.")
        }
        .alert(isPresented: $showingErrorAlert) {
            if let errorType = errorType {
                ErrorAlertService.alert(for: errorType)
            } else {
                Alert(title: Text("Error"))
            }
        }
    }
    
    private func abandonGame(_ game: Game) {
        game.status = .abandoned
        game.lastModifiedAt = Date()
        try? modelContext.save()
    }
    
    private func deleteGame(_ game: Game) {
        withAnimation {
            // Delete the game (cascade delete will handle HoleScores)
            modelContext.delete(game)
            
            // Save the deletion
            do {
                try modelContext.save()
                
                // Recalculate player stats since this game contributed to their stats
                do {
                    try PlayerStatsService.recalculate(context: modelContext)
                } catch {
                    // Stats recalculation failed, but game was deleted
                    // Show error alert
                    errorType = .statsRecalculationFailure
                    showingErrorAlert = true
                }
            } catch {
                // Deletion failed
                errorType = .saveFailure
                showingErrorAlert = true
            }
        }
    }
    
    // MARK: - Computed Views
    
    private var emptyStateView: some View {
        ContentUnavailableView {
            Label("No Games Yet", systemImage: "figure.golf")
        } description: {
            Text("Start your first game to begin tracking scores and winnings")
        } actions: {
            Button {
                showingNewGame = true
            } label: {
                Text("Start New Game")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            
            NavigationLink {
                RulesView()
            } label: {
                Text("View Game Rules")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
        }
    }
    
    private var gameListView: some View {
        List {
            if !inProgressGames.isEmpty {
                Section("In Progress") {
                    ForEach(inProgressGames) { game in
                        NavigationLink(value: game) {
                            GameRowView(game: game)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                gameToAbandon = game
                                showingAbandonAlert = true
                            } label: {
                                Label("Abandon", systemImage: "xmark.circle")
                            }
                            
                            Button(role: .destructive) {
                                gameToDelete = game
                                showingDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
            
            if !completedGames.isEmpty {
                Section("Completed") {
                    ForEach(completedGames) { game in
                        NavigationLink(value: game) {
                            GameRowView(game: game)
                        }
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                gameToDelete = game
                                showingDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                }
            }
        }
    }
}

struct GameRowView: View {
    let game: Game
    
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(game.course.name)
                    .font(.headline)
                
                Spacer()
                
                if game.status == .inProgress {
                    Label("Resume", systemImage: "arrow.right.circle.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            HStack {
                Text(game.startedAt, style: .date)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text("•")
                    .foregroundColor(.secondary)
                
                Text("\(game.players.count) players")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if game.status == .inProgress {
                    Text("•")
                        .foregroundColor(.secondary)
                    
                    Text("Hole \(game.currentHole) of 18")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            if game.status == .inProgress {
                Text("In Progress")
                    .font(.caption)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.blue.opacity(0.2))
                    .foregroundColor(.blue)
                    .cornerRadius(4)
            }
        }
        .padding(.vertical, 4)
    }
}


//
//  NewGameFlowView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct NewGameFlowView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var gameTypes: [GameType]
    @Query private var courses: [Course]
    @Query(sort: \Player.lastPlayedAt, order: .reverse) private var allPlayers: [Player]
    @StateObject private var viewModel = NewGameViewModel()
    @State private var currentStep: NewGameStep = .settings
    @State private var showingAddPlayer = false
    var onGameCreated: ((Game) -> Void)?
    
    private var recentPlayers: [Player] {
        Array(allPlayers.filter { !$0.isGuest }.prefix(10))
    }
    
    private var sortedAllPlayers: [Player] {
        allPlayers.sorted { $0.name < $1.name }
    }
    
    var body: some View {
        NavigationStack {
            Group {
                switch currentStep {
                case .settings:
                    NewGameSettingsStepView(
                        viewModel: viewModel,
                        gameTypes: gameTypes,
                        onNext: { currentStep = .course }
                    )
                case .course:
                    NewGameCourseStepView(
                        viewModel: viewModel,
                        courses: courses,
                        onNext: { currentStep = .players }
                    )
                case .players:
                    NewGamePlayersStepView(
                        viewModel: viewModel,
                        recentPlayers: recentPlayers,
                        allPlayers: sortedAllPlayers,
                        onAddPlayer: { showingAddPlayer = true },
                        onStartGame: {
                            startGame()
                        }
                    )
                }
            }
            .navigationTitle("New Game")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if currentStep != .settings {
                        Button("Back") {
                            switch currentStep {
                            case .course:
                                currentStep = .settings
                            case .players:
                                currentStep = .course
                            case .settings:
                                break
                            }
                        }
                    } else {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
            }
            .sheet(isPresented: $showingAddPlayer) {
                AddPlayerView()
            }
        }
    }
    
    private func startGame() {
        let selectedPlayerObjects = sortedAllPlayers.filter { viewModel.selectedPlayers.contains($0.id) }
        
        do {
            let game = try viewModel.createGame(context: modelContext, players: selectedPlayerObjects)
            dismiss()
            onGameCreated?(game)
        } catch {
            print("Failed to create game: \(error)")
        }
    }
}

enum NewGameStep {
    case settings
    case course
    case players
}


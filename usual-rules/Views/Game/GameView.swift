//
//  GameView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct GameView: View {
    @StateObject private var viewModel: GameViewModel
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingQuitAlert = false
    
    init(game: Game) {
        _viewModel = StateObject(wrappedValue: GameViewModel(game: game))
    }
    
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            ScoreEntryView(viewModel: viewModel)
                .tabItem {
                    Label("Score", systemImage: "pencil")
                }
                .tag(0)
            
            LiveStandingsView(
                game: viewModel.game,
                onQuit: {
                    showingQuitAlert = true
                }
            )
            .tabItem {
                Label("Standings", systemImage: "list.bullet")
            }
            .tag(1)
        }
        .navigationTitle("Game")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Quit") {
                    showingQuitAlert = true
                }
                .foregroundStyle(.red)
            }
        }
        .alert("Quit Game?", isPresented: $showingQuitAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Quit", role: .destructive) {
                dismiss()
            }
        } message: {
            Text("Your progress will be saved. You can resume later.")
        }
    }
}

struct PlayerScoreCard: View {
    let holeScore: HoleScore
    let isPar3: Bool
    let viewModel: GameViewModel
    let modelContext: ModelContext
    let onScoreChanged: (Int?) -> Void
    let onHitGreenChanged: (Bool?) -> Void
    
    @State private var scoreText: String = ""
    @FocusState private var isScoreFocused: Bool
    
    var netScore: Int? {
        guard let gross = holeScore.grossScore else { return nil }
        return gross - holeScore.strokesReceived
    }
    
    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                // Player name and handicap
                HStack {
                    Text(holeScore.player.name)
                        .font(.headline)
                    Spacer()
                    Text("Handicap: \(holeScore.player.handicap, specifier: "%.1f")")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                // Strokes received
                Text("Strokes received: \(holeScore.strokesReceived)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Gross score input
                HStack {
                    Text("Gross Score:")
                    Spacer()
                    TextField("Score", text: $scoreText)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 80)
                        .focused($isScoreFocused)
                        .accessibilityLabel("Gross score for \(holeScore.player.name) on hole \(holeScore.holeNumber)")
                        .accessibilityHint("Enter the number of strokes")
                        .onChange(of: scoreText) { _, newValue in
                            if let score = Int(newValue), !newValue.isEmpty {
                                onScoreChanged(score)
                            } else if newValue.isEmpty {
                                onScoreChanged(nil)
                            }
                        }
                        .onChange(of: holeScore.grossScore) { _, newValue in
                            if let score = newValue {
                                scoreText = String(score)
                            } else {
                                scoreText = ""
                            }
                        }
                }
                
                // Net score display
                if let net = netScore {
                    HStack {
                        Text("Net Score:")
                        Spacer()
                        Text("\(net)")
                            .font(.headline)
                            .foregroundColor(.green)
                    }
                }
                
                // Par 3 specific inputs
                if isPar3 {
                    Divider()
                    
                    Toggle("Hit green", isOn: Binding(
                        get: { holeScore.hitGreen ?? false },
                        set: { onHitGreenChanged($0 ? true : nil) }
                    ))
                    
                    Toggle("Closest to pin", isOn: Binding(
                        get: { holeScore.distanceToPin == 0 },
                        set: { isClosest in
                            if isClosest {
                                viewModel.setClosestToPin(
                                    playerId: holeScore.player.id,
                                    holeNumber: holeScore.holeNumber,
                                    context: modelContext
                                )
                            } else {
                                viewModel.clearClosestToPinIfSelected(
                                    playerId: holeScore.player.id,
                                    holeNumber: holeScore.holeNumber,
                                    context: modelContext
                                )
                            }
                        }
                    ))
                    .disabled(!viewModel.isPlayerEligibleForPar3Closest(holeScore))
                    .accessibilityLabel("Closest to pin for \(holeScore.player.name) on hole \(holeScore.holeNumber)")
                }
            }
            .padding(8)
        }
        .onAppear {
            if let score = holeScore.grossScore {
                scoreText = String(score)
            }
        }
    }
}


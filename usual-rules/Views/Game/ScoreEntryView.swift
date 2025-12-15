//
//  ScoreEntryView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct ScoreEntryView: View {
    @ObservedObject var viewModel: GameViewModel
    @Environment(\.modelContext) private var modelContext
    @State private var showingEditScores = false
    @State private var showingUndoAlert = false
    @State private var showingSummary = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Hole selector at top
            HoleSelectorView(game: viewModel.game, selectedHole: $viewModel.selectedHole)
            
            // Scrollable content
            ScrollView {
                VStack(spacing: 16) {
                    // Hole info section for selected hole
                    holeInfoSection
                    
                    // Player entry section for selected hole
                    playersSection
                }
                .padding()
                .padding(.bottom, 8) // Extra padding at bottom for button bar
            }
            
            // Bottom button bar (sticky, always visible)
            bottomButtonBar
                .background(Color(uiColor: .systemBackground))
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit Scores") {
                    showingEditScores = true
                }
            }
        }
        .sheet(isPresented: $showingEditScores) {
            EditScoresView(game: viewModel.game)
        }
        .alert("Undo hole \(viewModel.game.currentHole - 1)?", isPresented: $showingUndoAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Confirm", role: .destructive) {
                viewModel.undoLastHole(context: modelContext)
            }
        } message: {
            Text("This will clear entered scores for that hole.")
        }
        .fullScreenCover(isPresented: $showingSummary) {
            NavigationStack {
                GameSummaryView(game: viewModel.game)
            }
        }
    }
    
    private var holeInfoSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Hole \(viewModel.selectedHole) of \(viewModel.game.course.holes.count)")
                .font(.title2)
                .fontWeight(.bold)
            
            if let hole = viewModel.selectedHoleInfo {
                if let name = hole.name {
                    Text(name)
                        .font(.headline)
                }
                
                HStack {
                    Text("Par \(hole.par)")
                    Text("•")
                    Text("SI \(hole.strokeIndex)")
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            
            // Show warning if viewing non-current hole
            if !viewModel.isViewingCurrentHole {
                Label(
                    viewModel.isViewingCompletedHole ? "Viewing completed hole" : "Viewing future hole",
                    systemImage: viewModel.isViewingCompletedHole ? "checkmark.circle" : "clock"
                )
                .font(.caption)
                .foregroundColor(viewModel.isViewingCompletedHole ? .green : .orange)
                .padding(.top, 4)
            }
            
            // Pot display (only for current hole)
            if viewModel.isViewingCurrentHole {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Skins Pot: €\(viewModel.skinsPot, specifier: "%.2f")")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if let par3Pot = viewModel.par3Pot {
                        Text("Par 3 Pot: €\(par3Pot, specifier: "%.2f")")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }
                .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var playersSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Players")
                .font(.headline)
                .padding(.top, 8)
            
            ForEach(viewModel.scoresForSelectedHole) { holeScore in
                PlayerScoreCard(
                    holeScore: holeScore,
                    isPar3: viewModel.selectedHoleInfo?.isPar3 ?? false,
                    viewModel: viewModel,
                    modelContext: modelContext,
                    onScoreChanged: { score in
                        viewModel.updateScore(holeScore, grossScore: score, context: modelContext)
                    },
                    onHitGreenChanged: { hitGreen in
                        viewModel.updateHitGreen(holeScore, hitGreen: hitGreen, context: modelContext)
                    }
                )
            }
            
            // Show hint if closest selection is required
            if viewModel.isViewingCurrentHole && viewModel.requiresClosestSelection && !viewModel.canCompleteHole {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.orange)
                    Text("Select closest to pin winner")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
                .padding(.top, 4)
            }
        }
    }
    
    private var bottomButtonBar: some View {
        VStack(spacing: 8) {
            Divider()
            
            HStack(spacing: 12) {
                // Undo Last Hole button - only when viewing current hole
                if viewModel.isViewingCurrentHole && viewModel.canUndoLastHole {
                    Button {
                        showingUndoAlert = true
                    } label: {
                        Label("Undo", systemImage: "arrow.uturn.backward")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                }
                
                // Complete Hole - only when viewing current hole
                if viewModel.isViewingCurrentHole {
                    Button {
                        let gameCompleted = viewModel.completeHole(context: modelContext)
                        
                        // Haptic feedback
                        let generator = UINotificationFeedbackGenerator()
                        generator.notificationOccurred(.success)
                        
                        // If game just completed, show summary
                        if gameCompleted {
                            showingSummary = true
                        }
                    } label: {
                        Label("Complete Hole", systemImage: "checkmark.circle.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!viewModel.canCompleteHole)
                } else if viewModel.isViewingCompletedHole {
                    // Show "Jump to Current" button when viewing a completed hole
                    Button {
                        withAnimation {
                            viewModel.selectedHole = viewModel.game.currentHole
                        }
                    } label: {
                        Label("Jump to Current Hole", systemImage: "arrow.forward")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                } else {
                    // Viewing future hole - show "Jump to Current" button
                    Button {
                        withAnimation {
                            viewModel.selectedHole = viewModel.game.currentHole
                        }
                    } label: {
                        Label("Jump to Current Hole", systemImage: "arrow.forward")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8)
        }
    }
}


//
//  EditScoresView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct EditScoresView: View {
    let game: Game
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @State private var selectedHole: Int
    @State private var showingSaveConfirmation = false
    @State private var scoreInputs: [UUID: String] = [:]
    @State private var hitGreenStates: [UUID: Bool] = [:]
    @State private var validationErrors: [UUID: String] = [:]
    @State private var isSaving = false
    
    private let validationService = ValidationService()
    
    init(game: Game) {
        self.game = game
        // Default to previous hole if available, else hole 1
        if game.currentHole > 1 {
            _selectedHole = State(initialValue: game.currentHole - 1)
        } else {
            _selectedHole = State(initialValue: 1)
        }
    }
    
    private var editableHoles: [Int] {
        GameProgressService.editableHoleNumbers(game: game)
    }
    
    private var selectedHoleScores: [HoleScore] {
        game.scores
            .filter { $0.holeNumber == selectedHole }
            .sorted { $0.player.name < $1.player.name }
    }
    
    private var selectedHoleInfo: Hole? {
        game.course.holes.first { $0.number == selectedHole }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Select Hole") {
                    Picker("Hole", selection: $selectedHole) {
                        ForEach(editableHoles, id: \.self) { holeNumber in
                            Text("Hole \(holeNumber)").tag(holeNumber)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                if let hole = selectedHoleInfo {
                    Section {
                        Text("Par \(hole.par) • SI \(hole.strokeIndex)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    
                    Section("Players") {
                        ForEach(selectedHoleScores) { holeScore in
                            EditableScoreCard(
                                holeScore: holeScore,
                                isPar3: hole.isPar3,
                                game: game,
                                scoreText: Binding(
                                    get: { scoreInputs[holeScore.player.id] ?? (holeScore.grossScore.map { String($0) } ?? "") },
                                    set: { newValue in
                                        scoreInputs[holeScore.player.id] = newValue
                                        validateScore(playerId: holeScore.player.id, text: newValue)
                                    }
                                ),
                                hitGreen: Binding(
                                    get: { hitGreenStates[holeScore.player.id] ?? (holeScore.hitGreen ?? false) },
                                    set: { hitGreenStates[holeScore.player.id] = $0 }
                                ),
                                validationError: validationErrors[holeScore.player.id]
                            )
                        }
                    }
                }
            }
            .navigationTitle("Edit Scores")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if game.status == .completed {
                            showingSaveConfirmation = true
                        } else {
                            saveChanges()
                        }
                    }
                    .disabled(isSaving)
                }
            }
            .alert("Update a completed game?", isPresented: $showingSaveConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Confirm") {
                    saveChanges()
                }
            } message: {
                Text("Editing a completed game will update all payouts and standings.")
            }
            .onAppear {
                loadCurrentValues()
            }
        }
    }
    
    private func loadCurrentValues() {
        for score in selectedHoleScores {
            if let grossScore = score.grossScore {
                scoreInputs[score.player.id] = String(grossScore)
            }
            hitGreenStates[score.player.id] = score.hitGreen ?? false
        }
    }
    
    private func validateScore(playerId: UUID, text: String) {
        if text.isEmpty {
            validationErrors.removeValue(forKey: playerId)
            return
        }
        
        if let score = Int(text) {
            if validationService.isValidScore(score) {
                validationErrors.removeValue(forKey: playerId)
            } else {
                validationErrors[playerId] = "Score must be between 1 and 15"
            }
        } else {
            validationErrors[playerId] = "Invalid number"
        }
    }
    
    private func eligiblePar3Players(for hole: Hole) -> [HoleScore] {
        guard hole.isPar3 else { return [] }
        return selectedHoleScores.filter { score in
            guard let grossScore = score.grossScore,
                  score.hitGreen == true else {
                return false
            }
            return grossScore <= hole.par
        }
    }
    
    private func saveChanges() {
        isSaving = true
        
        for score in selectedHoleScores {
            // Update gross score
            if let scoreText = scoreInputs[score.player.id], !scoreText.isEmpty {
                if let grossScore = Int(scoreText), validationService.isValidScore(grossScore) {
                    score.grossScore = grossScore
                }
            } else {
                score.grossScore = nil
            }
            
            // Update hit green (par 3 only)
            if selectedHoleInfo?.isPar3 == true {
                if let hitGreen = hitGreenStates[score.player.id] {
                    score.hitGreen = hitGreen ? true : nil
                }
            } else {
                score.hitGreen = nil
            }
            
            // Distance to pin is handled by closest toggle (par 3 only)
            // Keep existing value (0 = closest, nil = not closest)
            // This is set by the toggle in EditableScoreCard
            
            score.lastEditedAt = Date()
        }
        
        game.lastModifiedAt = Date()
        try? modelContext.save()
        
        // If editing a completed game, recalculate stats
        if game.status == .completed {
            try? PlayerStatsService.recalculate(context: modelContext)
        }
        
        isSaving = false
        dismiss()
    }
}

struct EditableScoreCard: View {
    let holeScore: HoleScore
    let isPar3: Bool
    let game: Game
    @Binding var scoreText: String
    @Binding var hitGreen: Bool
    let validationError: String?
    @Environment(\.modelContext) private var modelContext
    
    var netScore: Int? {
        guard let gross = Int(scoreText), !scoreText.isEmpty else { return nil }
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
                
                // Strokes received (read-only)
                Text("Strokes received: \(holeScore.strokesReceived)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Gross score input
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text("Gross Score:")
                        Spacer()
                        TextField("Score", text: $scoreText)
                            .keyboardType(.numberPad)
                            .textFieldStyle(.roundedBorder)
                            .frame(width: 80)
                            .accessibilityLabel("Gross score for \(holeScore.player.name) on hole \(holeScore.holeNumber)")
                            .accessibilityHint("Enter the number of strokes")
                    }
                    
                    if let error = validationError {
                        Text(error)
                            .font(.caption)
                            .foregroundColor(.red)
                    }
                }
                
                // Net score display (read-only)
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
                    
                    Toggle("Hit green", isOn: $hitGreen)
                    
                    // Closest to pin toggle
                    let isEligible: Bool = {
                        guard let grossScore = Int(scoreText), !scoreText.isEmpty else { return false }
                        guard let hole = game.course.holes.first(where: { $0.number == holeScore.holeNumber }) else { return false }
                        return hitGreen && grossScore <= hole.par
                    }()
                    
                    Toggle("Closest to pin", isOn: Binding(
                        get: { holeScore.distanceToPin == 0 },
                        set: { isClosest in
                            let viewModel = GameViewModel(game: game)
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
                    .disabled(!isEligible)
                    .accessibilityLabel("Closest to pin for \(holeScore.player.name) on hole \(holeScore.holeNumber)")
                }
            }
            .padding(8)
        }
    }
}


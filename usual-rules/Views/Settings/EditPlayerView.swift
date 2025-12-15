//
//  EditPlayerView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct EditPlayerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    let player: Player
    
    @State private var name: String
    @State private var handicap: Double
    @State private var handicapText: String
    @State private var isGuest: Bool
    @State private var validationError: String?
    
    init(player: Player) {
        self.player = player
        _name = State(initialValue: player.name)
        _handicap = State(initialValue: player.handicap)
        _handicapText = State(initialValue: String(format: "%.1f", player.handicap))
        _isGuest = State(initialValue: player.isGuest)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Player Details") {
                    TextField("Name", text: $name)
                        .autocorrectionDisabled()
                    
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("Handicap", text: $handicapText)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .onChange(of: handicapText) { _, newValue in
                                // Allow decimal input
                                if let value = Double(newValue) {
                                    if value >= 0.0 && value <= 54.0 {
                                        handicap = value
                                        validationError = nil
                                    } else {
                                        validationError = "Handicap must be between 0.0 and 54.0"
                                    }
                                } else if newValue.isEmpty {
                                    handicap = 0.0
                                    validationError = nil
                                } else {
                                    validationError = "Please enter a valid number"
                                }
                            }
                        
                        if let error = validationError {
                            Text(error)
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    Toggle("Guest Player", isOn: $isGuest)
                }
                
                if !player.isGuest {
                    Section("Statistics") {
                        LabeledContent("Games Played", value: "\(player.gamesPlayed)")
                        LabeledContent("Total Winnings", value: player.totalWinnings, format: .currency(code: "EUR"))
                    }
                }
            }
            .navigationTitle("Edit Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }
    
    private var isValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty && handicap >= 0.0 && handicap <= 54.0 && validationError == nil
    }
    
    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedName.isEmpty else {
            validationError = "Name cannot be empty"
            return
        }
        
        guard handicap >= 0.0 && handicap <= 54.0 else {
            validationError = "Handicap must be between 0.0 and 54.0"
            return
        }
        
        let wasGuest = player.isGuest
        
        player.name = trimmedName
        player.handicap = handicap
        player.isGuest = isGuest
        
        // If guest status changed, recalculate stats
        if wasGuest != isGuest {
            try? PlayerStatsService.recalculate(context: modelContext)
        }
        
        try? modelContext.save()
        dismiss()
    }
}


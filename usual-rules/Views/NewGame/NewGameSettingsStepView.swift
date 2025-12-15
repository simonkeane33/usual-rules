//
//  NewGameSettingsStepView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct NewGameSettingsStepView: View {
    @ObservedObject var viewModel: NewGameViewModel
    let gameTypes: [GameType]
    @AppStorage("selectedGameTypeId") private var selectedGameTypeId: String?
    let onNext: () -> Void
    
    @State private var skinsValue: Double = 0.50
    @State private var par3Value: Double = 1.00
    @State private var currency: String = "EUR"
    @State private var distanceUnit: String = "meters"
    
    var body: some View {
        Form {
            Section("Game Type") {
                Picker("Game Type", selection: Binding(
                    get: { viewModel.selectedGameType?.id.uuidString ?? "" },
                    set: { id in
                        if let uuid = UUID(uuidString: id) {
                            viewModel.selectedGameType = gameTypes.first { $0.id == uuid }
                            updateSettingsFromGameType()
                        }
                    }
                )) {
                    ForEach(gameTypes) { gameType in
                        Text(gameType.name).tag(gameType.id.uuidString)
                    }
                }
            }
            
            Section {
                Toggle("Customize settings", isOn: $viewModel.isCustomizingSettings)
            }
            
            if viewModel.isCustomizingSettings {
                Section("Custom Settings") {
                    Stepper("Skins: €\(skinsValue, specifier: "%.2f") per player", value: $skinsValue, in: 0.25...2.00, step: 0.25)
                    Stepper("Par 3s: €\(par3Value, specifier: "%.2f") per player", value: $par3Value, in: 0.50...5.00, step: 0.50)
                    
                    Picker("Currency", selection: $currency) {
                        Text("EUR").tag("EUR")
                        Text("GBP").tag("GBP")
                        Text("USD").tag("USD")
                    }
                    
                    Picker("Distance Unit", selection: $distanceUnit) {
                        Text("Meters").tag("meters")
                        Text("Yards").tag("yards")
                    }
                }
            }
        }
        .onAppear {
            // Set default game type from AppStorage
            if let gameTypeId = selectedGameTypeId,
               let uuid = UUID(uuidString: gameTypeId),
               let gameType = gameTypes.first(where: { $0.id == uuid }) {
                viewModel.selectedGameType = gameType
                updateSettingsFromGameType()
            } else if viewModel.selectedGameType == nil, let firstType = gameTypes.first {
                viewModel.selectedGameType = firstType
                updateSettingsFromGameType()
            }
        }
        .onChange(of: viewModel.isCustomizingSettings) { _, isCustomizing in
            if isCustomizing {
                viewModel.customSettings = GameSettings(
                    skinsValuePerPlayer: skinsValue,
                    par3ValuePerPlayer: par3Value,
                    currency: currency,
                    distanceUnit: distanceUnit
                )
            } else {
                viewModel.customSettings = nil
            }
        }
        .onChange(of: skinsValue) { _, newValue in
            if viewModel.isCustomizingSettings {
                viewModel.customSettings?.skinsValuePerPlayer = newValue
            }
        }
        .onChange(of: par3Value) { _, newValue in
            if viewModel.isCustomizingSettings {
                viewModel.customSettings?.par3ValuePerPlayer = newValue
            }
        }
        .onChange(of: currency) { _, newValue in
            if viewModel.isCustomizingSettings {
                viewModel.customSettings?.currency = newValue
            }
        }
        .onChange(of: distanceUnit) { _, newValue in
            if viewModel.isCustomizingSettings {
                viewModel.customSettings?.distanceUnit = newValue
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Next") {
                    if viewModel.isCustomizingSettings {
                        viewModel.customSettings = GameSettings(
                            skinsValuePerPlayer: skinsValue,
                            par3ValuePerPlayer: par3Value,
                            currency: currency,
                            distanceUnit: distanceUnit
                        )
                    }
                    onNext()
                }
                .disabled(!viewModel.canProceedToCourse)
            }
        }
    }
    
    private func updateSettingsFromGameType() {
        if let gameType = viewModel.selectedGameType {
            skinsValue = gameType.skinsValuePerPlayer
            par3Value = gameType.par3ValuePerPlayer
        }
    }
}


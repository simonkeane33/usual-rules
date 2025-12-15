//
//  SplashGameTypeView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct SplashGameTypeView: View {
    @Query private var gameTypes: [GameType]
    @AppStorage("selectedGameTypeId") private var selectedGameTypeId: String?
    let onGameTypeSelected: () -> Void
    
    var body: some View {
        List {
            Section {
                if gameTypes.isEmpty {
                    Text("No game types available. Please ensure data is seeded.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(gameTypes) { gameType in
                        Button {
                            selectedGameTypeId = gameType.id.uuidString
                            onGameTypeSelected()
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(gameType.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text("Skins: €\(gameType.skinsValuePerPlayer, specifier: "%.2f") per player")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Par 3s: €\(gameType.par3ValuePerPlayer, specifier: "%.2f") per player")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Select Game")
    }
}


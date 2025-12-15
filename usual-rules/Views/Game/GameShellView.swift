//
//  GameShellView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct GameShellView: View {
    let game: Game
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    private var firstHoleScores: [HoleScore] {
        game.scores.filter { $0.holeNumber == game.currentHole }
            .sorted { $0.player.name < $1.player.name }
    }
    
    var body: some View {
        List {
            Section("Game Info") {
                HStack {
                    Text("Course:")
                    Spacer()
                    Text(game.course.name)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Game Type:")
                    Spacer()
                    Text(game.gameType.name)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Current Hole:")
                    Spacer()
                    Text("\(game.currentHole)")
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Settings") {
                HStack {
                    Text("Skins Value:")
                    Spacer()
                    Text("€\(game.settings.skinsValuePerPlayer, specifier: "%.2f") per player")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Par 3 Value:")
                    Spacer()
                    Text("€\(game.settings.par3ValuePerPlayer, specifier: "%.2f") per player")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Currency:")
                    Spacer()
                    Text(game.settings.currency)
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Distance Unit:")
                    Spacer()
                    Text(game.settings.distanceUnit)
                        .foregroundColor(.secondary)
                }
            }
            
            Section("Players") {
                ForEach(game.players.sorted { $0.name < $1.name }) { player in
                    HStack {
                        Text(player.name)
                        Spacer()
                        Text("Handicap: \(player.handicap)")
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Section("Hole \(game.currentHole) Scores Preview") {
                if firstHoleScores.isEmpty {
                    Text("No scores yet")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(firstHoleScores) { score in
                        HStack {
                            Text(score.player.name)
                            Spacer()
                            Text("Strokes: \(score.strokesReceived)")
                                .foregroundColor(.secondary)
                            if let gross = score.grossScore {
                                Text("Gross: \(gross)")
                                    .foregroundColor(.secondary)
                            } else {
                                Text("No score")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Game")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink {
                    GameView(game: game)
                } label: {
                    Text("Enter Scores")
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Quit") {
                    game.status = .abandoned
                    game.lastModifiedAt = Date()
                    try? modelContext.save()
                    dismiss()
                }
            }
        }
    }
}


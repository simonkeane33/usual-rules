//
//  LiveStandingsView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct LiveStandingsView: View {
    @StateObject private var standingsViewModel: StandingsViewModel
    @Query private var holeScores: [HoleScore]
    @Environment(\.dismiss) private var dismiss
    @State private var showQuitAlert = false
    
    let game: Game
    let onQuit: () -> Void
    
    init(game: Game, onQuit: @escaping () -> Void) {
        self.game = game
        self.onQuit = onQuit
        _standingsViewModel = StateObject(wrappedValue: StandingsViewModel(game: game))
    }
    
    var body: some View {
        let (skins, par3s, payouts, _) = standingsViewModel.calculateStandings()
        
        List {
            // Current Standings
            Section("Current Standings") {
                ForEach(payouts.sorted { $0.totalWon > $1.totalWon }) { payout in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(playerName(for: payout.playerId))
                                .font(.headline)
                            
                            HStack {
                                Text("Skins: €\(payout.skinsWon, specifier: "%.2f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("•")
                                    .foregroundColor(.secondary)
                                Text("Par 3s: €\(payout.par3Won, specifier: "%.2f")")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Text("€\(payout.totalWon, specifier: "%.2f")")
                            .font(.headline)
                            .foregroundColor(.blue)
                    }
                }
            }
            
            // Rollover Status
            Section("Rollover Status") {
                let skinsRollover = standingsViewModel.currentSkinsRollover()
                let par3Rollover = standingsViewModel.currentPar3Rollover()
                
                if skinsRollover > 0 {
                    HStack {
                        Text("Skins Rollover:")
                        Spacer()
                        Text("€\(skinsRollover, specifier: "%.2f")")
                            .foregroundColor(.secondary)
                    }
                }
                
                if par3Rollover > 0 {
                    HStack {
                        Text("Par 3 Rollover:")
                        Spacer()
                        Text("€\(par3Rollover, specifier: "%.2f")")
                            .foregroundColor(.secondary)
                    }
                }
                
                if skinsRollover == 0 && par3Rollover == 0 {
                    Text("No active rollovers")
                        .foregroundColor(.secondary)
                }
            }
            
            // Hole-by-hole breakdown
            Section("Hole-by-Hole Breakdown") {
                let completedCount = standingsViewModel.completedHolesCount()
                
                if completedCount == 0 {
                    Text("No holes completed yet")
                        .foregroundColor(.secondary)
                } else {
                    // Skins breakdown
                    ForEach(skins.filter { $0.holeNumber <= completedCount }) { skin in
                        HStack {
                            Text("Hole \(skin.holeNumber)")
                            
                            Spacer()
                            
                            if let winnerId = skin.winnerId {
                                Text(playerName(for: winnerId))
                                    .foregroundColor(.secondary)
                                Text("€\(skin.potValue, specifier: "%.2f")")
                                    .foregroundColor(.blue)
                            } else if skin.isRollover {
                                Text("Tied / Rollover")
                                    .foregroundColor(.secondary)
                            } else {
                                Text("No winner")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    
                    // Par 3 breakdown
                    ForEach(par3s.filter { $0.holeNumber <= completedCount }) { par3 in
                        HStack {
                            Text("Par 3 Hole \(par3.holeNumber)")
                            
                            Spacer()
                            
                            if let winnerId = par3.winnerId {
                                Text(playerName(for: winnerId))
                                    .foregroundColor(.secondary)
                                Text("€\(par3.potValue, specifier: "%.2f")")
                                    .foregroundColor(.blue)
                            } else if par3.isRollover {
                                Text("Rollover")
                                    .foregroundColor(.secondary)
                            } else {
                                Text("No winner")
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .navigationTitle("Game")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    private func playerName(for playerId: UUID) -> String {
        standingsViewModel.game.players.first { $0.id == playerId }?.name ?? "Unknown"
    }
}


//
//  GameSummaryView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData
import PhotosUI

struct GameSummaryView: View {
    let game: Game
    @StateObject private var standingsViewModel: StandingsViewModel
    @State private var showingShareSheet = false
    @State private var showingCSVShare = false
    @State private var selectedPhoto: PhotosPickerItem?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    init(game: Game) {
        self.game = game
        _standingsViewModel = StateObject(wrappedValue: StandingsViewModel(game: game))
    }
    
    var body: some View {
        let (skins, par3s, payouts, settlements) = standingsViewModel.calculateStandings()
        
        List {
            // Header
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Game Complete")
                        .font(.title)
                        .fontWeight(.bold)
                    
                    Text(game.course.name)
                        .font(.headline)
                    
                    Text(game.startedAt.formatted(date: .abbreviated, time: .shortened))
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    // Photo display
                    if let photoData = game.photoData, let uiImage = UIImage(data: photoData) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 200)
                            .cornerRadius(8)
                            .padding(.top, 8)
                    }
                }
                .padding(.vertical, 4)
            }
            
            // Photo picker
            Section {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label(game.photoData != nil ? "Change Photo" : "Add Photo", systemImage: "photo")
                }
                .onChange(of: selectedPhoto) { _, newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self),
                           let uiImage = UIImage(data: data),
                           let compressedData = ImageCompressionService.jpegData(from: uiImage) {
                            game.photoData = compressedData
                            game.lastModifiedAt = Date()
                            try? modelContext.save()
                        }
                    }
                }
            }
            
            // Notes
            Section("Notes") {
                TextEditor(text: Binding(
                    get: { game.notes ?? "" },
                    set: { newValue in
                        game.notes = newValue.isEmpty ? nil : newValue
                        game.lastModifiedAt = Date()
                        try? modelContext.save()
                    }
                ))
                .frame(minHeight: 100)
            }
            
            // Skins breakdown
            Section("Skins Breakdown") {
                if skins.isEmpty {
                    Text("No skins won")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(skins) { skin in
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
                }
            }
            
            // Par 3 breakdown
            Section("Par 3 Breakdown") {
                if par3s.isEmpty {
                    Text("No par 3s")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(par3s) { par3 in
                        HStack {
                            Text("Hole \(par3.holeNumber)")
                            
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
            
            // Final payouts
            Section("Final Payouts") {
                ForEach(payouts.sorted { $0.totalWon > $1.totalWon }) { payout in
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
                        
                        HStack {
                            Text("Entry: -€\(payout.entryFees, specifier: "%.2f")")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("Net: €\(payout.net, specifier: "%.2f")")
                                .font(.headline)
                                .foregroundColor(payout.net >= 0 ? .green : .red)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            
            // Settlement
            if !settlements.isEmpty {
                Section("Settlement") {
                    ForEach(Array(settlements.enumerated()), id: \.offset) { _, settlement in
                        HStack {
                            Text(playerName(for: settlement.fromPlayerId))
                            Text("pays")
                                .foregroundColor(.secondary)
                            Text(playerName(for: settlement.toPlayerId))
                            Spacer()
                            Text("€\(settlement.amount, specifier: "%.2f")")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
        }
        .navigationTitle("Game Summary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button {
                        showingShareSheet = true
                    } label: {
                        Label("Share Text", systemImage: "square.and.arrow.up")
                    }
                    
                    Button {
                        showingCSVShare = true
                    } label: {
                        Label("Export CSV", systemImage: "doc.text")
                    }
                } label: {
                    Image(systemName: "square.and.arrow.up")
                }
            }
            
            ToolbarItem(placement: .navigationBarLeading) {
                Button("Done") {
                    dismiss()
                }
            }
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [
                ShareTextBuilder.build(
                    game: game,
                    payouts: payouts,
                    settlements: settlements,
                    skins: skins,
                    par3s: par3s
                )
            ])
        }
        .sheet(isPresented: $showingCSVShare) {
            let csvText = CSVExportBuilder.buildCSV(game: game, payouts: payouts)
            ShareSheet(activityItems: [csvText])
        }
    }
    
    private func playerName(for playerId: UUID) -> String {
        game.players.first { $0.id == playerId }?.name ?? "Unknown"
    }
}

// Share sheet wrapper
struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {
        // No updates needed
    }
}


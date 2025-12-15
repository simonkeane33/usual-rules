//
//  HelpDetailView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI

enum HelpTopic {
    case startingGame
    case addingPlayers
    case selectingCourse
    case enteringScores
    case navigatingHoles
    case par3Closest
    case liveStandings
    case completingHole
    case finalResults
    case sharing
    case editingScores
    case handicaps
    case skins
    case par3Challenge
    case settlements
    case playerManagement
    case courseManagement
    case deletingGames
}

struct HelpDetailView: View {
    let topic: HelpTopic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(content.title)
                    .font(.title2.bold())

                ForEach(content.steps, id: \.self) { step in
                    HelpStepView(step: step)
                }
            }
            .padding()
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var content: HelpContent {
        HelpContent.content(for: topic)
    }
}

struct HelpStepView: View {
    let step: HelpStep

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let number = step.number {
                HStack(alignment: .top, spacing: 12) {
                    Text("\(number)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.accentColor)
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.headline)
                        Text(step.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(step.title)
                        .font(.headline)
                    Text(step.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }

            if let tip = step.tip {
                Label(tip, systemImage: "lightbulb.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .padding(8)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}


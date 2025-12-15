//
//  HelpView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI

struct HelpView: View {
    var body: some View {
        List {
            Section("Getting Started") {
                NavigationLink("Starting a New Game") {
                    HelpDetailView(topic: .startingGame)
                }
                NavigationLink("Adding Players") {
                    HelpDetailView(topic: .addingPlayers)
                }
                NavigationLink("Selecting a Course") {
                    HelpDetailView(topic: .selectingCourse)
                }
            }

            Section("During the Round") {
                NavigationLink("Entering Scores") {
                    HelpDetailView(topic: .enteringScores)
                }
                NavigationLink("Navigating Between Holes") {
                    HelpDetailView(topic: .navigatingHoles)
                }
                NavigationLink("Par 3 Closest to Pin") {
                    HelpDetailView(topic: .par3Closest)
                }
                NavigationLink("Viewing Live Standings") {
                    HelpDetailView(topic: .liveStandings)
                }
                NavigationLink("Completing a Hole") {
                    HelpDetailView(topic: .completingHole)
                }
            }

            Section("After the Round") {
                NavigationLink("Viewing Final Results") {
                    HelpDetailView(topic: .finalResults)
                }
                NavigationLink("Sharing Results") {
                    HelpDetailView(topic: .sharing)
                }
                NavigationLink("Editing Past Scores") {
                    HelpDetailView(topic: .editingScores)
                }
            }

            Section("Understanding the App") {
                NavigationLink("How Handicaps Work") {
                    HelpDetailView(topic: .handicaps)
                }
                NavigationLink("Skins & Rollovers") {
                    HelpDetailView(topic: .skins)
                }
                NavigationLink("Par 3 Challenge") {
                    HelpDetailView(topic: .par3Challenge)
                }
                NavigationLink("Settlements") {
                    HelpDetailView(topic: .settlements)
                }
            }

            Section("Managing Data") {
                NavigationLink("Player Management") {
                    HelpDetailView(topic: .playerManagement)
                }
                NavigationLink("Course Management") {
                    HelpDetailView(topic: .courseManagement)
                }
                NavigationLink("Deleting Games") {
                    HelpDetailView(topic: .deletingGames)
                }
            }
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
    }
}


//
//  Phase1RootView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct Phase1RootView: View {
    var body: some View {
        NavigationStack {
            TabView {
                SeededDataView()
                    .tabItem {
                        Label("Seeded Data", systemImage: "list.bullet")
                    }
                
                PlayersDebugView()
                    .tabItem {
                        Label("Players", systemImage: "person.2")
                    }
            }
        }
    }
}


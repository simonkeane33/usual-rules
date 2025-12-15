//
//  SeededDataView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct SeededDataView: View {
    @Query private var gameTypes: [GameType]
    @Query private var courses: [Course]
    @State private var selectedCourse: Course?
    
    var body: some View {
        List {
            Section("Game Types") {
                ForEach(gameTypes) { gameType in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(gameType.name)
                            .font(.headline)
                        Text("Skins: €\(gameType.skinsValuePerPlayer, specifier: "%.2f") per player")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("Par 3s: €\(gameType.par3ValuePerPlayer, specifier: "%.2f") per player")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
            }
            
            Section("Courses") {
                ForEach(courses) { course in
                    Button {
                        selectedCourse = course
                    } label: {
                        HStack {
                            Text(course.name)
                            Spacer()
                            Text("\(course.holes.count) holes")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .navigationTitle("Seeded Data")
        .sheet(item: $selectedCourse) { course in
            NavigationStack {
                CourseHolesView(course: course)
            }
        }
    }
}

struct CourseHolesView: View {
    let course: Course
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        List {
            ForEach(course.holes.sorted(by: { $0.number < $1.number })) { hole in
                HStack {
                    Text("Hole \(hole.number)")
                        .font(.headline)
                    Spacer()
                    if let name = hole.name {
                        Text(name)
                            .foregroundColor(.secondary)
                    }
                    Text("Par \(hole.par)")
                        .foregroundColor(.secondary)
                    Text("SI \(hole.strokeIndex)")
                        .foregroundColor(.secondary)
                    Text("\(hole.yardage)m")
                        .foregroundColor(.secondary)
                }
            }
        }
        .navigationTitle(course.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") {
                    dismiss()
                }
            }
        }
    }
}


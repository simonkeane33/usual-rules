//
//  CourseEditorView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct CourseEditorView: View {
    let course: Course?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var existingGames: [Game]
    
    @State private var name: String = ""
    @State private var location: String = ""
    @State private var defaultTee: String = "Green"
    @State private var showingHoleEditor: Hole?
    @State private var showingSaveConfirmation = false
    
    private var isEditing: Bool {
        course != nil
    }
    
    private var courseInUse: Bool {
        guard let course = course else { return false }
        return existingGames.contains { $0.course.id == course.id }
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Course Info") {
                    TextField("Course Name", text: $name)
                    TextField("Location", text: $location)
                    
                    Picker("Default Tee", selection: $defaultTee) {
                        Text("Green").tag("Green")
                        Text("Blue").tag("Blue")
                        Text("White").tag("White")
                        Text("Yellow").tag("Yellow")
                    }
                }
                
                if courseInUse {
                    Section {
                        Text("⚠️ This course is used by existing games. Changes will only affect new games.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                
                Section("Holes") {
                    if let course = course {
                        ForEach(course.holes.sorted { $0.number < $1.number }) { hole in
                            NavigationLink(value: hole) {
                                HStack {
                                    Text("Hole \(hole.number)")
                                    Spacer()
                                    if let holeName = hole.name {
                                        Text(holeName)
                                            .foregroundColor(.secondary)
                                    }
                                    Text("Par \(hole.par)")
                                        .foregroundColor(.secondary)
                                    Text("SI \(hole.strokeIndex)")
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    } else {
                        Text("Save course to add holes")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(isEditing ? "Edit Course" : "New Course")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if courseInUse {
                            showingSaveConfirmation = true
                        } else {
                            saveCourse()
                        }
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationDestination(for: Hole.self) { hole in
                HoleEditorView(course: course!, hole: hole)
            }
            .alert("Update Course?", isPresented: $showingSaveConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Confirm") {
                    saveCourse()
                }
            } message: {
                Text("This course is used by existing games. Changes will only affect new games created after this update.")
            }
            .onAppear {
                if let course = course {
                    name = course.name
                    location = course.location
                    defaultTee = course.defaultTee
                }
            }
        }
    }
    
    private func saveCourse() {
        if let course = course {
            // Update existing course
            course.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
            course.location = location.trimmingCharacters(in: .whitespacesAndNewlines)
            course.defaultTee = defaultTee
        } else {
            // Create new course
            let newCourse = Course(
                name: name.trimmingCharacters(in: .whitespacesAndNewlines),
                location: location.trimmingCharacters(in: .whitespacesAndNewlines),
                defaultTee: defaultTee
            )
            modelContext.insert(newCourse)
        }
        
        try? modelContext.save()
        dismiss()
    }
    
    private func addDefaultHoles(to course: Course) {
        // Add 18 default holes
        for number in 1...18 {
            let par: Int
            if [1, 5, 11, 14, 16].contains(number) {
                par = 3
            } else if [9, 15].contains(number) {
                par = 5
            } else {
                par = 4
            }
            
            let hole = Hole(
                number: number,
                par: par,
                strokeIndex: number, // Default SI matches hole number
                yardage: 300
            )
            course.holes.append(hole)
            modelContext.insert(hole)
        }
        
        try? modelContext.save()
    }
}


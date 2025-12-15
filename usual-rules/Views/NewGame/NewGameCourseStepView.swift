//
//  NewGameCourseStepView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct NewGameCourseStepView: View {
    @ObservedObject var viewModel: NewGameViewModel
    let courses: [Course]
    let onNext: () -> Void
    
    var body: some View {
        List {
            if courses.isEmpty {
                Section {
                    Text("No courses available. Please ensure data is seeded.")
                        .foregroundColor(.secondary)
                }
            } else {
                Section {
                    ForEach(courses) { course in
                        Button {
                            viewModel.selectedCourse = course
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(course.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                    Text(course.location)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                
                                if viewModel.selectedCourse?.id == course.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            // Default to Greystones if available
            if viewModel.selectedCourse == nil,
               let greystones = courses.first(where: { $0.name.contains("Greystones") }) {
                viewModel.selectedCourse = greystones
            } else if viewModel.selectedCourse == nil, let firstCourse = courses.first {
                viewModel.selectedCourse = firstCourse
            }
        }
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Next") {
                    onNext()
                }
                .disabled(!viewModel.canProceedToPlayers)
            }
        }
    }
}


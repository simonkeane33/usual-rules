//
//  CoursesListView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct CoursesListView: View {
    @Query(sort: \Course.name) private var courses: [Course]
    @Environment(\.modelContext) private var modelContext
    @State private var showingAddCourse = false
    @State private var courseToDelete: Course?
    @State private var showingDeleteAlert = false
    
    var body: some View {
        List {
            if courses.isEmpty {
                ContentUnavailableView {
                    Label("No Courses", systemImage: "flag")
                } description: {
                    Text("Add a course to start creating games.")
                } actions: {
                    Button {
                        showingAddCourse = true
                    } label: {
                        Text("Add Course")
                            .font(.headline)
                    }
                }
            } else {
                ForEach(courses) { course in
                    NavigationLink(value: course) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(course.name)
                                .font(.headline)
                            Text(course.location)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text("\(course.holes.count) holes • \(course.defaultTee) tees")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .onDelete(perform: deleteCourses)
            }
        }
        .navigationTitle("Courses")
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showingAddCourse = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showingAddCourse) {
            CourseEditorView(course: nil)
        }
        .navigationDestination(for: Course.self) { course in
            CourseEditorView(course: course)
        }
        .alert("Delete Course?", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) {
                courseToDelete = nil
            }
            Button("Delete", role: .destructive) {
                if let course = courseToDelete {
                    deleteCourse(course)
                    courseToDelete = nil
                }
            }
        } message: {
            Text("This will permanently delete the course and all its holes. This action cannot be undone.")
        }
    }
    
    private func deleteCourses(offsets: IndexSet) {
        for index in offsets {
            courseToDelete = courses[index]
            showingDeleteAlert = true
        }
    }
    
    private func deleteCourse(_ course: Course) {
        modelContext.delete(course)
        try? modelContext.save()
    }
}


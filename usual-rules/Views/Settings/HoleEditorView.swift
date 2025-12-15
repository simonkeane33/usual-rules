//
//  HoleEditorView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI
import SwiftData

struct HoleEditorView: View {
    let course: Course
    let hole: Hole
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @State private var name: String = ""
    @State private var par: Int = 4
    @State private var strokeIndex: Int = 1
    @State private var yardage: Int = 300
    @State private var showingValidationError: String?
    
    private var allHoles: [Hole] {
        course.holes.sorted { $0.number < $1.number }
    }
    
    private var otherHoles: [Hole] {
        allHoles.filter { $0.id != hole.id }
    }
    
    var body: some View {
        Form {
            Section("Hole Info") {
                HStack {
                    Text("Hole Number:")
                    Spacer()
                    Text("\(hole.number)")
                        .foregroundColor(.secondary)
                }
                
                TextField("Hole Name (optional)", text: $name)
                
                Picker("Par", selection: $par) {
                    Text("3").tag(3)
                    Text("4").tag(4)
                    Text("5").tag(5)
                }
                
                Stepper("Stroke Index: \(strokeIndex)", value: $strokeIndex, in: 1...18)
                
                Stepper("Yardage: \(yardage)m", value: $yardage, in: 50...700)
            }
            
            if let error = showingValidationError {
                Section {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
            }
        }
        .navigationTitle("Edit Hole \(hole.number)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Save") {
                    if validateAndSave() {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            name = hole.name ?? ""
            par = hole.par
            strokeIndex = hole.strokeIndex
            yardage = hole.yardage
        }
    }
    
    private func validateAndSave() -> Bool {
        // Check for duplicate stroke index
        let duplicateSI = otherHoles.contains { $0.strokeIndex == strokeIndex }
        if duplicateSI {
            showingValidationError = "Stroke index \(strokeIndex) is already used by another hole"
            return false
        }
        
        showingValidationError = nil
        
        // Save changes
        hole.name = name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : name.trimmingCharacters(in: .whitespacesAndNewlines)
        hole.par = par
        hole.strokeIndex = strokeIndex
        hole.yardage = yardage
        
        try? modelContext.save()
        return true
    }
}


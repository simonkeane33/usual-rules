//
//  RulesView.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

import SwiftUI

struct RulesView: View {
    @State private var sections: [RuleSection] = []
    @State private var loadError: String?
    
    var body: some View {
        ScrollView {
            if let error = loadError {
                ContentUnavailableView {
                    Label("Failed to Load Rules", systemImage: "exclamationmark.triangle")
                } description: {
                    Text(error)
                }
            } else {
                VStack(alignment: .leading, spacing: 20) {
                    ForEach(sections) { section in
                        VStack(alignment: .leading, spacing: 8) {
                            if let title = section.title {
                                Text(title)
                                    .font(.title2)
                                    .fontWeight(.bold)
                            }
                            
                            // Parse content for markdown formatting
                            if let attributedContent = parseMarkdownContent(section.content) {
                                Text(attributedContent)
                                    .lineSpacing(4)
                            } else {
                                Text(section.content)
                                    .font(.body)
                                    .lineSpacing(4)
                            }
                        }
                    }
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .textSelection(.enabled)
            }
        }
        .navigationTitle("Game Rules")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            loadRules()
        }
    }
    
    private func loadRules() {
        guard let url = Bundle.main.url(forResource: "GAME_RULES", withExtension: "md") else {
            loadError = "Rules file not found. Make sure GAME_RULES.md is in Copy Bundle Resources."
            return
        }
        
        do {
            let markdownString = try String(contentsOf: url, encoding: .utf8)
            sections = parseMarkdownIntoSections(markdownString)
        } catch {
            loadError = error.localizedDescription
        }
    }
    
    private func parseMarkdownIntoSections(_ markdown: String) -> [RuleSection] {
        var sections: [RuleSection] = []
        var currentTitle: String?
        var currentContent: [String] = []
        
        let lines = markdown.components(separatedBy: "\n")
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            
            // Check if this is a header (## or ###)
            if trimmed.hasPrefix("###") {
                // Sub-header - add as content with formatting
                if !currentContent.isEmpty {
                    currentContent.append("") // Add spacing before sub-header
                }
                let subHeader = trimmed.replacingOccurrences(of: "###", with: "")
                    .trimmingCharacters(in: .whitespaces)
                currentContent.append("**\(subHeader)**") // Make sub-header bold
            } else if trimmed.hasPrefix("##") {
                // Save previous section if it exists
                if !currentContent.isEmpty {
                    let content = currentContent.joined(separator: "\n")
                    sections.append(RuleSection(title: currentTitle, content: content))
                    currentContent = []
                }
                
                // Start new section with this header
                currentTitle = trimmed.replacingOccurrences(of: "##", with: "")
                    .trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("#") {
                // Main title - use as first section title
                if !currentContent.isEmpty {
                    let content = currentContent.joined(separator: "\n")
                    sections.append(RuleSection(title: currentTitle, content: content))
                    currentContent = []
                }
                currentTitle = trimmed.replacingOccurrences(of: "#", with: "")
                    .trimmingCharacters(in: .whitespaces)
            } else if !trimmed.isEmpty {
                // Regular content line - preserve markdown formatting
                currentContent.append(trimmed)
            } else if !currentContent.isEmpty {
                // Empty line - add paragraph break
                currentContent.append("")
            }
        }
        
        // Add final section
        if !currentContent.isEmpty {
            let content = currentContent.joined(separator: "\n")
            sections.append(RuleSection(title: currentTitle, content: content))
        }
        
        return sections
    }
    
    private func parseMarkdownContent(_ content: String) -> AttributedString? {
        do {
            var options = AttributedString.MarkdownParsingOptions()
            options.interpretedSyntax = .full
            
            return try AttributedString(markdown: content, options: options)
        } catch {
            return nil
        }
    }
}

struct RuleSection: Identifiable {
    let id = UUID()
    let title: String?
    let content: String
}


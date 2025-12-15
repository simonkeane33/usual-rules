# CURSOR_INSTRUCTIONS_FIX_RULES_FORMATTING.md

## Issue
RulesView parses markdown but displays as one continuous paragraph with no spacing, line breaks, or visual hierarchy.

## Root cause
AttributedString markdown parsing removes paragraph breaks and whitespace. Headers aren't visually distinct.

## Solution
Add proper line spacing, preserve paragraphs, and style headers distinctly.

---

## Implementation

Replace RulesView.swift with this improved version:

```swift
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

                            Text(section.content)
                                .font(.body)
                                .lineSpacing(4)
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

            // Check if this is a header
            if trimmed.hasPrefix("##") {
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
                // Regular content line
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
}

struct RuleSection: Identifiable {
    let id = UUID()
    let title: String?
    let content: String
}
```

---

## What this fixes

1. **Paragraph breaks preserved**: Empty lines create visual separation
2. **Headers styled**: Larger, bold text for section titles
3. **Line spacing**: Added 4pt line spacing for readability
4. **Section spacing**: 20pt between sections
5. **Visual hierarchy**: Clear distinction between headers and content
6. **Text selection**: Still enabled for copying

---

## Alternative: Simpler AttributedString fix

If you prefer to keep using AttributedString, try this simpler approach:

```swift
struct RulesView: View {
    @State private var rulesText: AttributedString = ""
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
                Text(rulesText)
                    .textSelection(.enabled)
                    .lineSpacing(6)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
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
            loadError = "Rules file not found."
            return
        }

        do {
            let markdownString = try String(contentsOf: url, encoding: .utf8)

            // Ensure double line breaks are preserved
            let normalizedMarkdown = markdownString
                .replacingOccurrences(of: "\n\n", with: "\n\n\n")

            var options = AttributedString.MarkdownParsingOptions()
            options.interpretedSyntax = .full

            var attributed = try AttributedString(markdown: normalizedMarkdown, options: options)

            // Apply styling
            for run in attributed.runs {
                if let presentation = run.presentationIntent {
                    if presentation.components.contains(.header(level: 2)) {
                        attributed[run.range].font = .title2.bold()
                    } else if presentation.components.contains(.header(level: 1)) {
                        attributed[run.range].font = .title.bold()
                    }
                }
            }

            rulesText = attributed
        } catch {
            loadError = error.localizedDescription
        }
    }
}
```

---

## Recommendation

Use the **first approach (VStack with sections)** because:
- More reliable paragraph/spacing control
- Better visual hierarchy
- Easier to customize styling
- More predictable rendering

---

## Testing

After implementing:
1. Open Settings → Game Rules
2. Should see:
   - Clear section headers (bold, larger)
   - Paragraphs separated by blank lines
   - Readable line spacing
   - No text running together

---

## Acceptance criteria
- Headers are bold and larger than body text
- Paragraphs have visible spacing between them
- Content is readable with proper line spacing
- Text still selectable
- No content running together

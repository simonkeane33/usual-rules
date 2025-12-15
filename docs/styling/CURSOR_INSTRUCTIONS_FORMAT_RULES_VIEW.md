# CURSOR_INSTRUCTIONS_FORMAT_RULES_VIEW.md

## Goal
Fix RulesView to properly render markdown formatting instead of displaying raw markdown text.

## Current issue
- RulesView loads GAME_RULES.md from the bundle
- Displays content in a Text view
- Shows raw markdown (## headers, **bold**, - bullets, etc.)
- No formatting applied

## Solution
Use native SwiftUI **AttributedString** with markdown support (iOS 15+) to render formatted text.

---

## Implementation

### Update RulesView.swift

Replace the current implementation with markdown-aware rendering.

Use AttributedString with markdown parsing:
- Supports headers, bold, italic, lists, links
- Native to iOS 15+ (no external dependencies)
- Handles most common markdown syntax

The key change is to parse the markdown string into an AttributedString before displaying:

```swift
// Parse markdown
var options = AttributedString.MarkdownParsingOptions()
options.interpretedSyntax = .full

let attributedString = try AttributedString(markdown: markdownString, options: options)
```

Then display using Text(attributedString) instead of Text(plainString).

---

## Full implementation

Replace RulesView.swift with:

```swift
import SwiftUI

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
                    .padding()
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

            var options = AttributedString.MarkdownParsingOptions()
            options.interpretedSyntax = .full

            rulesText = try AttributedString(markdown: markdownString, options: options)
        } catch {
            loadError = error.localizedDescription
        }
    }
}
```

---

## What will render

With AttributedString markdown support:

- Headers (# ## ###) → Bold, larger text
- **Bold** → Bold text
- *Italic* → Italic text
- - Bullets → Bulleted lists
- 1. Numbers → Numbered lists
- Code → Monospaced text

---

## Verify file is in bundle

1. In Xcode: select GAME_RULES.md
2. File Inspector → Target Membership checkbox must be checked
3. Or: Target → Build Phases → Copy Bundle Resources → verify GAME_RULES.md is listed

If missing, add it to Copy Bundle Resources.

---

## Testing

1. Open Settings → Game Rules
2. Verify formatting:
   - Headers are bold/larger
   - Lists have bullets
   - Bold/italic styled
   - No raw ## or ** visible
3. Text should be selectable

---

## Acceptance criteria
- Markdown renders correctly
- No raw syntax visible
- Text is readable and selectable
- Error handling if file missing

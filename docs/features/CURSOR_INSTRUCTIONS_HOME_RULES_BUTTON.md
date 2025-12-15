# CURSOR_INSTRUCTIONS_HOME_RULES_BUTTON.md

## Goal
Add a "View Rules" button to HomeView so users can quickly access game rules without navigating through Settings.

## Current state
- Rules are accessible via Settings → Game Rules
- Requires 2 navigation steps from Home
- Not discoverable for new users

## Required behavior
Add a quick-access button to view rules directly from Home.

---

## Recommended implementation: Toolbar button

Add a "Rules" button in the toolbar for easy access.

```
┌─────────────────────────────┐
│  Debug   Golf Skins  📖  ⚙️  │  ← Rules button + Settings
├─────────────────────────────┤
│  [Game list]               │
│                            │
└─────────────────────────────┘
```

---

## Implementation

### Option A: Toolbar button with icon (Recommended)

Update HomeView.swift toolbar:

```swift
.toolbar {
    #if DEBUG
    ToolbarItem(placement: .topBarLeading) {
        Button("Debug") {
            navigationPath.append(DebugDestination.phase1Root)
        }
    }
    #endif

    // Rules button (NEW)
    ToolbarItem(placement: .topBarTrailing) {
        NavigationLink {
            RulesView()
        } label: {
            Label("Rules", systemImage: "book.fill")
        }
    }

    // Settings button (existing)
    ToolbarItem(placement: .topBarTrailing) {
        NavigationLink {
            SettingsView()
        } label: {
            Label("Settings", systemImage: "gear")
        }
    }
}
```

### Option B: Menu with Rules + Settings

Combine Rules and Settings into a single menu button:

```swift
.toolbar {
    #if DEBUG
    ToolbarItem(placement: .topBarLeading) {
        Button("Debug") {
            navigationPath.append(DebugDestination.phase1Root)
        }
    }
    #endif

    ToolbarItem(placement: .topBarTrailing) {
        Menu {
            NavigationLink {
                RulesView()
            } label: {
                Label("Game Rules", systemImage: "book.fill")
            }

            NavigationLink {
                SettingsView()
            } label: {
                Label("Settings", systemImage: "gear")
            }
        } label: {
            Label("More", systemImage: "ellipsis.circle")
        }
    }
}
```

### Option C: Link in empty state (Additional)

Also add a Rules link to the empty state for first-time users:

```swift
private var emptyStateView: some View {
    VStack(spacing: 20) {
        ContentUnavailableView {
            Label("No Games Yet", systemImage: "figure.golf")
        } description: {
            Text("Start your first game to begin tracking scores and winnings")
        } actions: {
            Button {
                showingNewGame = true
            } label: {
                Text("Start New Game")
                    .font(.headline)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)

            NavigationLink {
                RulesView()
            } label: {
                Text("View Game Rules")
                    .font(.subheadline)
            }
            .buttonStyle(.bordered)
        }
    }
}
```

---

## Recommendation

Use **Option A (toolbar button)** because:
- Most direct access (one tap)
- Visible and discoverable
- Doesn't hide behind a menu
- Standard iOS pattern

Plus **Option C (empty state link)** to help first-time users understand the game before starting.

---

## SF Symbol choices

For the Rules button, good icon options:
- `"book.fill"` (book icon) - Clear and widely recognized
- `"info.circle"` (info icon) - Common for help/info
- `"questionmark.circle"` (question mark) - Help indicator
- `"text.book.closed"` (textbook) - Rule book

**Recommended:** `"book.fill"` - Most intuitive for "rules"

---

## Testing

After implementing:
1. Check toolbar shows Rules button
2. Tap Rules → should navigate to RulesView
3. Verify rules display correctly (formatted markdown)
4. Back button returns to Home
5. Check empty state also has Rules link

---

## Acceptance criteria
- Rules accessible from Home with one tap
- Button is visible and discoverable
- Navigation works correctly
- Works alongside other toolbar items
- Empty state also offers Rules access

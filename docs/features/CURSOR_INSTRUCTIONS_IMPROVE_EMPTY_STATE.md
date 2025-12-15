# CURSOR_INSTRUCTIONS_IMPROVE_EMPTY_STATE.md

## Goal
Improve the empty state on HomeView when there are no games. Replace the empty list + toolbar "+" button with a prominent centered empty state and "Start New Game" button.

## Current behavior (from screenshot)
- Empty white screen
- "Golf Skins" title
- Debug button (top left)
- "+" button (top right)
- No guidance or call-to-action

## Desired behavior
When there are no games:
- Show a centered empty state view with:
  - Icon (e.g., golf ball or flag)
  - "No Games Yet" headline
  - "Start your first game to begin tracking scores" description
  - Prominent "Start New Game" button (large, filled style)
- Hide the toolbar "+" button when empty state is shown
- Keep Debug button visible (DEBUG builds only)

---

## Implementation

### 1) Update HomeView to detect empty state and show ContentUnavailableView

In `HomeView.swift`, find the main List or content area.

Replace the current list structure with a conditional:

```swift
var body: some View {
    NavigationStack(path: $navigationPath) {
        Group {
            if allGames.isEmpty {
                // Empty state
                emptyStateView
            } else {
                // Existing game list
                gameListView
            }
        }
        .navigationTitle("Golf Skins")
        .toolbar {
            // Only show + button when games exist
            if !allGames.isEmpty {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingNewGame = true
                    } label: {
                        Label("New Game", systemImage: "plus")
                    }
                }
            }

            #if DEBUG
            ToolbarItem(placement: .topBarLeading) {
                Button("Debug") {
                    navigationPath.append(DebugDestination.phase1Root)
                }
            }
            #endif

            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink {
                    SettingsView()
                } label: {
                    Label("Settings", systemImage: "gear")
                }
            }
        }
        // ... rest of modifiers
    }
}
```

### 2) Create the empty state view

Add this computed property to HomeView:

```swift
private var emptyStateView: some View {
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
    }
}
```

### 3) Extract the game list view

Add this computed property to HomeView (move existing list content here):

```swift
private var gameListView: some View {
    List {
        // In Progress section
        if !inProgressGames.isEmpty {
            Section("In Progress") {
                ForEach(inProgressGames) { game in
                    NavigationLink(value: game) {
                        GameRowView(game: game)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            gameToAbandon = game
                            showAbandonAlert = true
                        } label: {
                            Label("Abandon", systemImage: "xmark.circle")
                        }
                        .tint(.orange)
                    }
                }
            }
        }

        // Completed section
        if !completedGames.isEmpty {
            Section("Completed") {
                ForEach(completedGames) { game in
                    NavigationLink(value: game) {
                        GameRowView(game: game)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            gameToDelete = game
                            showDeleteConfirmation = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        }
    }
}
```

### 4) Compute allGames for empty check

At the top of HomeView, add:

```swift
private var allGames: [Game] {
    inProgressGames + completedGames
}
```

This allows checking `allGames.isEmpty` for the empty state condition.

### 5) Alternative: If Phase 8 empty state already exists but isn't showing

If `ContentUnavailableView` was already added in Phase 8 but isn't displaying:

Check that the condition is correct. It might be:
```swift
if inProgressGames.isEmpty && completedGames.isEmpty
```

Make sure this condition is **outside** the List, not inside a Section. The empty state should replace the entire List, not be a row within it.

---

## Acceptance criteria
- When no games exist, user sees a centered empty state with icon, text, and "Start New Game" button
- Tapping "Start New Game" opens the NewGameFlowView
- The toolbar "+" button is hidden when empty state is shown
- The Settings gear icon and Debug button (DEBUG only) remain visible
- Once a game exists, the normal list view appears with the "+" button back in toolbar

## Visual guidance
The empty state should look like this:

```
┌─────────────────────────────┐
│ Debug        Golf Skins   ⚙️ │
├─────────────────────────────┤
│                             │
│                             │
│          ⛳️                  │
│      No Games Yet           │
│                             │
│  Start your first game to   │
│  begin tracking scores and  │
│  winnings                   │
│                             │
│  ┌─────────────────────┐   │
│  │  Start New Game     │   │
│  └─────────────────────┘   │
│                             │
│                             │
└─────────────────────────────┘
```

Use SF Symbol `"figure.golf"` or `"flag.fill"` for the icon.

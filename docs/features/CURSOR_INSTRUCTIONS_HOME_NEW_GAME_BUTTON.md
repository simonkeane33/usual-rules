# CURSOR_INSTRUCTIONS_HOME_NEW_GAME_BUTTON.md

## Goal
Add a prominent "New Game" button to HomeView that's visible even when games exist (not just in the empty state).

## Current state
- Empty state has "Start New Game" button (good)
- When games exist: only "+" button in toolbar (small, easy to miss)
- No prominent call-to-action when viewing game list

## Required behavior
Add a floating action button (FAB) or prominent button at the bottom of the game list that's always visible.

---

## Recommended implementation: Floating Action Button

Similar to iOS apps like Mail, Reminders - a circular button that floats above the list.

```
┌─────────────────────────────┐
│  Debug   Golf Skins    ⚙️   │
├─────────────────────────────┤
│  IN PROGRESS               │
│  ┌─────────────────────┐   │
│  │ Greystones          │   │
│  │ 4 players • Hole 5  │   │
│  └─────────────────────┘   │
│                            │
│  COMPLETED                 │
│  ┌─────────────────────┐   │
│  │ Greystones          │   │
│  └─────────────────────┘   │
│                            │
│                         ⊕  │  ← Floating button
└─────────────────────────────┘
```

---

## Implementation

### Update HomeView.swift

Add a ZStack wrapper around the game list to overlay the FAB:

```swift
var body: some View {
    NavigationStack(path: $navigationPath) {
        ZStack(alignment: .bottomTrailing) {
            // Existing content (empty state or game list)
            Group {
                if allGames.isEmpty {
                    emptyStateView
                } else {
                    gameListView
                }
            }

            // Floating Action Button (only show when games exist)
            if !allGames.isEmpty {
                Button {
                    showingNewGame = true
                } label: {
                    Image(systemName: "plus")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(Color.accentColor)
                        .clipShape(Circle())
                        .shadow(color: .black.opacity(0.3), radius: 8, x: 0, y: 4)
                }
                .padding(.trailing, 20)
                .padding(.bottom, 20)
            }
        }
        .navigationTitle("Golf Skins")
        .toolbar {
            // Keep existing toolbar items (Debug, Settings)
            // Remove the "+" ToolbarItem since FAB replaces it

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

### Alternative: Bottom button bar

If you prefer a more persistent button similar to the game completion bar:

```swift
var body: some View {
    NavigationStack(path: $navigationPath) {
        VStack(spacing: 0) {
            // Game list
            if allGames.isEmpty {
                emptyStateView
            } else {
                gameListView
            }

            // Bottom button bar (only when games exist)
            if !allGames.isEmpty {
                VStack(spacing: 0) {
                    Divider()
                    Button {
                        showingNewGame = true
                    } label: {
                        Label("Start New Game", systemImage: "plus.circle.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.large)
                    .padding()
                }
                .background(Color(uiColor: .systemBackground))
            }
        }
        .navigationTitle("Golf Skins")
        // ... toolbar and modifiers
    }
}
```

---

## Recommendation

Use **Floating Action Button (FAB)** because:
- More iOS-native feel
- Doesn't take permanent space
- Always accessible while scrolling
- Visually prominent
- Doesn't interfere with list content

The bottom button bar is good for single-action screens, but Home has multiple actions (tap game, swipe actions), so FAB is better.

---

## Testing

After implementing:
1. Create a game so the list is not empty
2. Verify FAB appears in bottom right
3. Tap FAB → should open new game flow
4. Scroll the game list → FAB should stay visible
5. Verify "+" toolbar button is removed (redundant)

---

## Acceptance criteria
- Prominent "New Game" button visible when games exist
- Button is always accessible (doesn't scroll away)
- Tapping opens NewGameFlowView
- Visual design matches iOS patterns
- Works on all iPhone sizes

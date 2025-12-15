# CURSOR_INSTRUCTIONS_DELETE_HISTORIC_GAMES.md

## Goal
Enable users to delete completed games from the game history list in HomeView.

## Current state (likely)
- In-progress games have swipe actions (Abandon/Delete)
- Completed games either:
  - Have no delete action, OR
  - Have delete but it's not working properly

## Required behavior
Users should be able to delete completed games via swipe action on the game row in HomeView.

### Delete requirements
1. **Confirmation alert** before deletion
2. **Cascade delete** all related HoleScores (should already be configured via SwiftData `@Relationship(deleteRule: .cascade)`)
3. **Recalculate player stats** after deletion (since the game contributed to lifetime stats)
4. Remove game from the list immediately after deletion

---

## Implementation

### 1) Verify swipe actions exist for completed games in HomeView

In `HomeView.swift`, find the list where completed games are displayed.

Check if `.swipeActions` modifier exists for completed games.

**Add or update** swipe actions to include a Delete button:

```swift
.swipeActions(edge: .trailing) {
    Button(role: .destructive) {
        gameToDelete = game
        showDeleteConfirmation = true
    } label: {
        Label("Delete", systemImage: "trash")
    }
}
```

### 2) Add confirmation alert state

At the top of `HomeView`, add state for delete confirmation:

```swift
@State private var gameToDelete: Game?
@State private var showDeleteConfirmation = false
```

### 3) Add confirmation alert modifier

Add to the end of HomeView body:

```swift
.alert("Delete Game?", isPresented: $showDeleteConfirmation) {
    Button("Cancel", role: .cancel) {
        gameToDelete = nil
    }
    Button("Delete", role: .destructive) {
        if let game = gameToDelete {
            deleteGame(game)
        }
        gameToDelete = nil
    }
} message: {
    Text("This will permanently delete this game and all its scores. This action cannot be undone.")
}
```

### 4) Implement deleteGame function

Add this method to HomeView:

```swift
private func deleteGame(_ game: Game) {
    withAnimation {
        modelContext.delete(game)
        try? modelContext.save()

        // Recalculate player stats since this game contributed to their stats
        try? PlayerStatsService.recalculate(context: modelContext)
    }
}
```

### 5) Verify cascade delete is configured

Check `Game.swift` model:

The `scores` relationship should have `.cascade` delete rule:

```swift
@Relationship(deleteRule: .cascade) var scores: [HoleScore]
```

If not present, add it (though this was likely configured in Phase 1).

### 6) Optional: Add delete all completed games

If the user wants to bulk-delete old games, add a toolbar button in the Completed section:

```swift
.toolbar {
    // ... existing buttons

    if !completedGames.isEmpty {
        Button {
            showDeleteAllConfirmation = true
        } label: {
            Label("Clear History", systemImage: "trash.circle")
        }
    }
}
```

With corresponding alert:

```swift
.alert("Clear All Completed Games?", isPresented: $showDeleteAllConfirmation) {
    Button("Cancel", role: .cancel) { }
    Button("Clear History", role: .destructive) {
        deleteAllCompletedGames()
    }
} message: {
    Text("This will permanently delete all \(completedGames.count) completed games. This action cannot be undone.")
}

private func deleteAllCompletedGames() {
    withAnimation {
        for game in completedGames {
            modelContext.delete(game)
        }
        try? modelContext.save()
        try? PlayerStatsService.recalculate(context: modelContext)
    }
}
```

### 7) Test the implementation

Manual test:
1. Complete a game (or use an existing completed game)
2. Go to HomeView
3. Swipe left on a completed game
4. Tap "Delete"
5. Confirm in the alert
6. Verify:
   - Game disappears from list
   - No crashes
   - Player stats are recalculated correctly (check Settings → Players)

---

## Acceptance criteria
- Completed games show a Delete swipe action
- Delete shows a confirmation alert
- Deleting a game removes it from the list
- All HoleScores are deleted (cascade)
- Player stats are recalculated after deletion
- No crashes or data corruption

## Edge cases to handle
- If deleting the last game a player was in, their stats should update to 0 games played
- If a game fails to delete (rare), show an error alert using ErrorAlertService

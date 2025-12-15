# CURSOR_INSTRUCTIONS_EDIT_DELETE_PLAYERS.md

## Goal
Enable users to edit and delete players from the players list in Settings.

## Current state
- Players can be added via AddPlayerView
- PlayersListView shows all players
- No way to edit player details (name, handicap) after creation
- No way to delete players

## Required features
1. **Edit player**: Tap a player row → edit sheet with name and handicap fields
2. **Delete player**: Swipe action on player row with validation
3. **Delete validation**: Prevent deleting players who have games in history
4. **Confirmation**: Alert before deleting

---

## Implementation

### 1) Add edit functionality to PlayersListView

In `PlayersListView.swift`, update the player rows to be tappable:

```swift
ForEach(players) { player in
    Button {
        playerToEdit = player
        showEditPlayer = true
    } label: {
        HStack {
            VStack(alignment: .leading) {
                Text(player.name)
                    .font(.headline)
                Text("Handicap: \(player.handicap, specifier: "%.1f")")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                if !player.isGuest {
                    Text("\(player.gamesPlayed) games • \(player.totalWinnings, format: .currency(code: "EUR"))")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
    }
    .buttonStyle(.plain)
    .swipeActions(edge: .trailing) {
        Button(role: .destructive) {
            playerToDelete = player
            showDeleteConfirmation = true
        } label: {
            Label("Delete", systemImage: "trash")
        }
    }
}
```

Add state variables at the top of PlayersListView:
```swift
@State private var showEditPlayer = false
@State private var playerToEdit: Player?
@State private var playerToDelete: Player?
@State private var showDeleteConfirmation = false
@State private var deleteError: String?
@State private var showDeleteError = false
```

### 2) Add sheet modifier for edit

At the end of PlayersListView body:
```swift
.sheet(isPresented: $showEditPlayer) {
    if let player = playerToEdit {
        EditPlayerView(player: player)
    }
}
```

### 3) Create EditPlayerView

Create new file `Views/Settings/EditPlayerView.swift`:

```swift
import SwiftUI
import SwiftData

struct EditPlayerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    let player: Player

    @State private var name: String
    @State private var handicap: Double
    @State private var isGuest: Bool
    @State private var validationError: String?

    init(player: Player) {
        self.player = player
        _name = State(initialValue: player.name)
        _handicap = State(initialValue: player.handicap)
        _isGuest = State(initialValue: player.isGuest)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Player Details") {
                    TextField("Name", text: $name)
                        .autocorrectionDisabled()

                    VStack(alignment: .leading, spacing: 8) {
                        TextField("Handicap", value: $handicap, format: .number)
                            .keyboardType(.decimalPad)

                        if let error = validationError {
                            Text(error)
                                .font(.caption)
                                .foregroundStyle(.red)
                        }
                    }

                    Toggle("Guest Player", isOn: $isGuest)
                }

                if !player.isGuest {
                    Section("Statistics") {
                        LabeledContent("Games Played", value: "\(player.gamesPlayed)")
                        LabeledContent("Total Winnings", value: player.totalWinnings, format: .currency(code: "EUR"))
                    }
                }
            }
            .navigationTitle("Edit Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveChanges()
                    }
                    .disabled(!isValid)
                }
            }
        }
    }

    private var isValid: Bool {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmedName.isEmpty && handicap >= 0.0 && handicap <= 54.0
    }

    private func saveChanges() {
        let trimmedName = name.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedName.isEmpty else {
            validationError = "Name cannot be empty"
            return
        }

        guard handicap >= 0.0 && handicap <= 54.0 else {
            validationError = "Handicap must be between 0.0 and 54.0"
            return
        }

        player.name = trimmedName
        player.handicap = handicap
        player.isGuest = isGuest

        try? modelContext.save()
        dismiss()
    }
}
```

### 4) Add delete confirmation alert

At the end of PlayersListView body:
```swift
.alert("Delete Player?", isPresented: $showDeleteConfirmation) {
    Button("Cancel", role: .cancel) {
        playerToDelete = nil
    }
    Button("Delete", role: .destructive) {
        if let player = playerToDelete {
            deletePlayer(player)
        }
        playerToDelete = nil
    }
} message: {
    if let player = playerToDelete {
        Text("Delete \(player.name)? This action cannot be undone.")
    }
}
.alert("Cannot Delete Player", isPresented: $showDeleteError) {
    Button("OK", role: .cancel) {
        deleteError = nil
        playerToDelete = nil
    }
} message: {
    if let error = deleteError {
        Text(error)
    }
}
```

### 5) Implement delete function with validation

Add to PlayersListView:
```swift
private func deletePlayer(_ player: Player) {
    // Check if player has any games
    let descriptor = FetchDescriptor<Game>(
        predicate: #Predicate<Game> { game in
            game.players.contains(where: { $0.id == player.id })
        }
    )

    do {
        let games = try modelContext.fetch(descriptor)

        if !games.isEmpty {
            deleteError = "\(player.name) has \(games.count) game(s) in history and cannot be deleted. You can only delete players who haven't played any games."
            showDeleteError = true
            return
        }

        // No games, safe to delete
        withAnimation {
            modelContext.delete(player)
            try? modelContext.save()
        }
    } catch {
        deleteError = "Failed to check player's games. Please try again."
        showDeleteError = true
    }
}
```

### 6) Update player stats after edits (optional but recommended)

If a user changes a player's handicap, it doesn't affect past games (strokes received are already calculated).

But if they change `isGuest` status, you may want to recalculate stats:

Add at the end of `saveChanges()` in EditPlayerView:
```swift
// If guest status changed, recalculate stats
if player.isGuest != isGuest {
    try? PlayerStatsService.recalculate(context: modelContext)
}
```

### 7) Optional: Add edit button in PlayerDetailView

If you have a PlayerDetailView, add an Edit button in the toolbar:
```swift
.toolbar {
    ToolbarItem(placement: .topBarTrailing) {
        Button {
            showEditPlayer = true
        } label: {
            Text("Edit")
        }
    }
}
.sheet(isPresented: $showEditPlayer) {
    EditPlayerView(player: player)
}
```

---

## Testing plan

### Manual tests
1. **Edit player name**:
   - Go to Settings → Players
   - Tap a player
   - Change name
   - Save
   - Verify name updates in list

2. **Edit player handicap**:
   - Tap a player
   - Change handicap to 14.8
   - Save
   - Verify handicap displays correctly

3. **Delete player without games**:
   - Add a new test player
   - Don't play any games with them
   - Swipe → Delete
   - Confirm
   - Verify player is removed

4. **Attempt to delete player with games**:
   - Play a game with an existing player
   - Try to delete that player
   - Should show error message
   - Player should NOT be deleted

5. **Cancel edit**:
   - Tap a player
   - Change details
   - Tap Cancel
   - Verify changes NOT saved

---

## Acceptance criteria
- Users can edit player name, handicap, and guest status
- Changes save correctly and persist after app restart
- Swipe to delete shows on player rows
- Deleting a player with games shows an error and prevents deletion
- Deleting a player without games works correctly
- All changes have proper confirmation/cancellation

## Edge cases to handle
- Cannot delete a player who has games (prevents orphaned game data)
- Cannot save player with empty name
- Cannot save player with invalid handicap (< 0 or > 54)
- Guest players can be edited (but stats are always 0)

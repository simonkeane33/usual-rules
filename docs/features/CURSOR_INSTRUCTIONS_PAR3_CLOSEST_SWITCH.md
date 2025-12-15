# CURSOR_INSTRUCTIONS_PAR3_CLOSEST_SWITCH.md

## Goal
Change Par 3 “distance to pin” input to a **single closest-to-pin switch** per hole.

New behavior:
- On Par 3 holes, each player row shows a toggle like **“Closest to pin”**.
- At most **one** player can be marked closest at a time (mutually exclusive).
- If the user marks a player as closest, all others are automatically cleared.
- If multiple players are eligible for the Par 3 pot (hit green + par or better), the app must require selecting exactly one closest-to-pin winner before allowing **Complete Hole**.

## Constraints / non-goals
- Avoid SwiftData schema migrations.
- Keep UI native SwiftUI.
- Do not store numeric distances.

---

## Data storage approach (no migration)
**Do not add a new model field.** Reuse the existing `HoleScore.distanceToPin: Double?` as a marker:
- `distanceToPin == nil` → not marked closest
- `distanceToPin == 0` → marked closest

(We can rename the UI and treat the value purely as a flag.)

Also update CSV export and summary display to reflect this is a boolean marker, not a measured distance.

---

## Code changes

### 1) Update Par 3 UI (GameView / PlayerScoreCard)
Find the Par 3 section that currently shows:
- Hit green toggle
- Distance to pin TextField

Replace the distance TextField with:
- `Toggle("Closest to pin", isOn: binding)`

Where `binding` is a custom `Binding<Bool>` that enforces exclusivity:

- `get`: returns `holeScore.distanceToPin != nil` (or `== 0`)
- `set(true)`: calls `viewModel.setClosestToPin(playerId: holeScore.player.id, holeNumber: currentHoleNumber)`
- `set(false)`: calls `viewModel.clearClosestToPinIfSelected(playerId: holeScore.player.id, holeNumber: currentHoleNumber)`

**Disable** the toggle unless the player is Par 3-eligible:
- `holeScore.hitGreen == true`
- `holeScore.grossScore != nil && holeScore.grossScore! <= hole.par`

This prevents selecting “closest” for ineligible players.


### 2) Add mutual exclusivity logic to GameViewModel
In `GameViewModel`, add helper methods:

```swift
func eligiblePar3PlayersForCurrentHole() -> [HoleScore]

func setClosestToPin(playerId: UUID, holeNumber: Int, context: ModelContext)
// sets selected player's distanceToPin = 0
// sets all other players on that hole distanceToPin = nil
// updates lastEditedAt + game.lastModifiedAt
// saves

func clearClosestToPinIfSelected(playerId: UUID, holeNumber: Int, context: ModelContext)
// if this player is currently marked closest, set distanceToPin=nil
// updates timestamps + saves
```

Implementation details:
- Determine all `HoleScore` rows for the hole.
- Apply the changes and save once.
- Keep this logic centralized (do not duplicate in the view).


### 3) Validation: require closest selection when needed
Update the “Complete Hole” enablement logic in `GameViewModel.canCompleteHole`.

Current rule: enabled when all players have a valid gross score.

Add additional rule for Par 3 holes:
- Compute eligible players for Par 3:
  - hitGreen == true
  - grossScore != nil
  - grossScore <= hole.par
- If eligiblePlayers.count >= 2:
  - Require exactly one `HoleScore` to be marked closest (`distanceToPin != nil`).

If not satisfied:
- Disable Complete Hole.
- Optionally show a short inline hint above the button: “Select closest to pin winner”.


### 4) Update Par3Calculator to use the marker instead of distance
In the Phase 2 `Par3Calculator` logic:

When multiple eligible players exist:
- Select the one with `distanceToPin != nil` (or `== 0`).
- If there is **not exactly one** selected:
  - Return `winnerId = nil` and treat as rollover **OR** (preferred) treat as “no winner” and let UI prevent completing the hole.

Recommendation:
- Keep calculator defensive (don’t crash): if selection is invalid, return no winner.
- Keep UI strict: don’t allow completion without valid selection.


### 5) Update EditScoresView similarly
In `EditScoresView` / `EditableScoreCard`, replace the distance TextField with the same **Closest to pin** toggle behavior.

Use the same underlying ViewModel/service method if possible.


### 6) Update GameSummaryView
Where Par 3 breakdown currently shows a “Distance” column:
- Replace with “Closest” or omit the column entirely.
- If multiple eligible players existed, you can show “Closest” as a checkmark for the winner.


### 7) Update CSV export
In `CSVExportBuilder`:
- Replace “distanceToPin” column values with:
  - `closestToPin` boolean (true/false)

Or keep column name `distanceToPin` but write `0` or empty. Prefer renaming the exported column to avoid confusion.


### 8) Update tests
Update Par 3 tests to reflect the new selection mechanism:

- For “multiple eligible → closest wins”, instead of setting two distances, set:
  - winner’s `distanceToPin = 0`
  - others `distanceToPin = nil`

Add/adjust a test:
- “multiple eligible but no closest selected → no winner (defensive)”


## Acceptance criteria
- On Par 3 holes, distance input is gone.
- “Closest to pin” toggle exists per player and is mutually exclusive.
- Toggle is disabled for ineligible players.
- When 2+ eligible players exist, user must select closest before completing the hole.
- Standings and summary compute correctly.
- All tests pass.

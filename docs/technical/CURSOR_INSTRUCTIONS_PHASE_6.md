# CURSOR_INSTRUCTIONS_PHASE_6.md

## Phase 6 goal
Implement **Score Editing & Game Management**.

At the end of Phase 6, a user must be able to:
- Edit scores for any previously played hole (including par 3 fields) and have standings + summary recompute immediately.
- Undo the last completed hole if they advanced by mistake.
- Delete games safely with confirmation.

This phase should not introduce custom styling; use native SwiftUI components only.

## Source of truth
- `TECHNICAL_SPEC_V2.md` (Phase 6 scope, EditScoresView behavior)  
- `GAME_RULES.md` (rollover/forfeit logic remains in calculators)  
- Phase 2 calculators and existing SnapshotBridge/Standings pipeline.

## Hard constraints
- Avoid SwiftData schema migrations if possible.
- Editing must not duplicate calculation rules in the UI (continue to use snapshot calculators).
- All changes persist immediately (autosave).

## Implementation tasks

### 1) Define “completed holes” consistently
Currently you likely treat completed holes as those that:
- Are < `game.currentHole`, and
- Have all player `grossScore` values present.

Lock this down in one place:
- Add a helper in `GameViewModel` or a new `GameProgressService`:
  - `func isHoleComplete(game: Game, holeNumber: Int) -> Bool`
  - `func completedHoleNumbers(game: Game) -> [Int]`

All other features (standings snapshot, edit list, undo logic) should reference this helper.

### 2) Add EditScores entry point
In `ScoreEntryView` (or the Score tab toolbar), add a button:
- Title: "Edit Scores"
- Presents `EditScoresView(game: game)` as a sheet.

### 3) Implement EditScoresView
Create `usual-rules/Views/Game/EditScoresView.swift`.

UI structure (native):
- `NavigationStack` inside the sheet.
- Top: Hole picker (Picker or SegmentedPicker) for holes 1...18.
- Default selected hole:
  - If `game.currentHole > 1`, default to `game.currentHole - 1`.
  - Else default to 1.

Content:
- Show only holes that have started:
  - For in-progress games: allow selecting any hole <= `game.currentHole`.
  - For completed games: allow selecting any hole 1...18.

For the selected hole:
- Display one editable GroupBox per player.
- Fields:
  - Gross score (number pad; validate 1...15)
  - For par 3 holes only:
    - Hit green (toggle)
    - Distance to pin (decimal)
- Show strokes received read-only.
- Show net score read-only.

Buttons:
- Save Changes
  - Writes to the underlying `HoleScore` rows.
  - Sets `holeScore.lastEditedAt = now`.
  - Sets `game.lastModifiedAt = now`.
  - Saves SwiftData context.
  - Dismisses sheet.
- Cancel
  - Dismiss sheet.

Important behavior:
- After edits, LiveStandingsView and GameSummaryView must reflect updates immediately (should happen automatically via SwiftData observation + recalculation).

### 4) Protect completed games (lightweight)
Editing a completed game changes payouts; add a confirmation step:
- If `game.status == .completed` and user taps Save Changes:
  - Show alert: "Update a completed game?" with Confirm / Cancel.

No other restrictions needed.

### 5) Implement Undo Last Hole
Add an "Undo Last Hole" button in the Score tab (near Complete Hole).

Rules:
- Enabled only when:
  - `game.status == .inProgress`
  - `game.currentHole > 1`
  - The previous hole (`game.currentHole - 1`) is complete.

Undo behavior (simple + deterministic, no schema changes):
1. Let `undoHole = game.currentHole - 1`.
2. For every player’s `HoleScore` on that hole:
   - Set `grossScore = nil`
   - Set `hitGreen = nil`
   - Set `distanceToPin = nil`
   - Set `lastEditedAt = now`
3. Set `game.currentHole = undoHole`.
4. Set `game.lastModifiedAt = now`.
5. Save.

This fully re-opens the hole and guarantees the standings pipeline won’t treat it as completed.

Add confirmation alert:
- "Undo hole X? This will clear entered scores for that hole." Confirm / Cancel.

### 6) Improve delete/abandon game actions
In `HomeView`:
- Completed games: swipe Delete (already done) must show confirmation.
- In-progress games:
  - Keep Abandon action.
  - Add Delete (optional) behind a confirmation.

Deletion requirements:
- Deleting a game must delete its HoleScores (ensure cascade is configured).

### 7) Tests
Add unit tests that validate key behaviors without UI tests.

Create `usual-rulesTests/EditAndUndoBehaviorTests.swift`:
- Use an in-memory SwiftData container.
- Create a game with 2 players and 3 holes.
- Populate hole 1 scores and advance currentHole to 2.

Test A: Undo clears
- Call the new undo method (or replicate logic via a service).
- Assert:
  - game.currentHole == 1
  - all hole 1 grossScore values == nil

Test B: Edit impacts standings
- Set hole 1 grossScores to known values.
- Build completed snapshot.
- Run calculators; record payout.
- Edit one score to change the winner.
- Recompute; assert winner/payout changed.

### 8) Small UX polish
- When user edits a gross score field, if invalid, show inline error text (no custom styling) and do not persist invalid values.
- Keep numeric entry stable: avoid constantly rewriting the TextField while typing.

## Acceptance criteria
- “Edit Scores” exists and allows updating any played hole.
- Edits immediately change standings and summary results.
- “Undo Last Hole” clears the previous hole and moves the game back.
- Deleting a game removes its scores and the game disappears from Home.
- All tests pass.

## Out of scope
- Dedicated “EditScoresView” for only completed holes with fancy layout.
- CSV export.
- Course editor.

# CURSOR_INSTRUCTIONS_PHASE_4.md

## Phase 4 goal
Build the **Live Scoring UI** for an in-progress game using native SwiftUI components, backed by SwiftData.

At the end of Phase 4, a user must be able to:
- Open an in-progress game.
- Navigate hole-by-hole (1–18).
- Enter and save each player’s **gross score** for the current hole.
- See strokes received and **net score** automatically.
- On par 3 holes only: record **hit green** and (when needed) **distance to pin**.
- Tap **Complete Hole** to advance `currentHole` and persist progress.
- Quit at any time (game remains resumable).
- App auto-saves updates and remains correct after termination/backgrounding.

Phase 4 does NOT include full standings, summary, share/export, or editing previous holes (those are later phases).

## Source of truth
- `TECHNICAL_SPEC_V2.md` (GameView behavior, Phase 4 scope) 
- Calculators from Phase 2 (pure snapshot calculators)

## Hard constraints
- Native SwiftUI components only (NavigationStack, List, Form, Section, GroupBox, Stepper, Toggle).
- Keep styling default.
- No new persistence models unless absolutely necessary (avoid migrations during Phase 4).
- Keep scoring flow **linear** (enter hole N, complete, move to N+1).

## UX decisions for Phase 4
- A hole is considered "complete" when:
  - Every player’s `HoleScore.grossScore` for that hole is non-nil.
  - User taps **Complete Hole**.
- Users may move back to previous holes for *viewing only* in Phase 4 (optional), but score edits are Phase 6.

## Implementation tasks

### 1) Replace GameShellView “Enter Scores” with GameView
- In `GameShellView`, enable the button and navigate to `GameView(game: game)`.
- You may keep GameShellView, but `HomeView` should navigate straight to `GameView` for in-progress games.

### 2) Add GameView + ViewModel
Create:
- `usual-rules/Views/Game/GameView.swift`
- `usual-rules/ViewModels/GameViewModel.swift`

#### GameView requirements (per spec)
Top section:
- Display: "Hole X of 18" using `game.currentHole` and `game.course.holes.count`.
- Show hole name (if present), par, stroke index.
- Show a compact pot display:
  - "Skins Pot: <amount>" (base + rollover before current hole)
  - If current hole is par 3: "Par 3 Pot: <amount>" (base + rollover before current par 3)

Player entry section:
- One row/card per player (GroupBox recommended).
- For each player:
  - Name + handicap.
  - Strokes received (from `HoleScore.strokesReceived`).
  - Gross score entry:
    - Use `TextField` with `.keyboardType(.numberPad)`.
    - Bind to a local String and commit to SwiftData Int on submit/change with validation.
  - Net score display:
    - Derived live: `grossScore - strokesReceived` if grossScore exists.

Par 3-only inputs:
- Only if hole.par == 3:
  - Toggle: "Hit green" → binds to `holeScore.hitGreen`.
  - Distance-to-pin input (Double):
    - Only required if 2+ eligible players exist later; for Phase 4, always allow entry.
    - Use decimal keyboard.
    - Show unit from `game.settings.distanceUnit`.

Bottom controls:
- Previous Hole (disabled on 1).
- Complete Hole:
  - Enabled only if ValidationService says all players have grossScore.
  - On tap:
    - Save context.
    - Update `game.currentHole += 1` (cap at 18).
    - Update `game.lastModifiedAt = now`.
    - If current hole was 18, set `game.status = .completed` and `game.completedAt = now`.
    - Provide haptic feedback (success).
- Quit:
  - Confirmation alert.
  - Leaves game status as `.inProgress` but returns to Home.

### 3) Query the right HoleScores
In `GameViewModel`, implement helpers:
- `currentHole: Hole` (look up in `game.course.holes`)
- `scoresForCurrentHole: [HoleScore]` sorted by player name (or the game’s player order)

Avoid doing heavy filtering in SwiftUI view body; keep it in ViewModel.

### 4) Build snapshot bridge (Phase 2 → Phase 4)
Create `usual-rules/Services/SnapshotBridge.swift`:
- `static func makeSnapshot(game: Game) -> GameSnapshot`
- Converts SwiftData models to the Phase 2 snapshot structs.

Also add a helper for “completed holes only”:
- `static func completedSnapshot(game: Game, upToHoleInclusive: Int) -> GameSnapshot`
  - include holes 1...upToHoleInclusive
  - include scores only for those holes

### 5) Live pot calculation (minimal, Phase 4)
Create `usual-rules/Services/LivePotService.swift`:
- `func skinsPotForCurrentHole(game: Game) -> Double`
- `func par3PotForCurrentHole(game: Game) -> Double?` (nil when hole is not par 3)

Rules:
- Base pot values come from `game.settings.skinsValuePerPlayer` and `game.settings.par3ValuePerPlayer`.
- Skins pot for current hole = base skins pot + total rolled skins pot from *previous tied skins holes* since the last won skin.
- Par 3 pot for current par 3 hole = base par 3 pot + total rolled pot from previous *unwon par 3 holes*.

Implementation suggestion:
- Use snapshot calculators where possible, but since current hole is not complete, compute rollover from **completed holes only**.
- Keep LivePotService deterministic; it should not mutate models.

### 6) Persistence + autosave hooks
- Whenever a gross score / hitGreen / distance changes:
  - Update `holeScore.lastEditedAt = now`
  - Update `game.lastModifiedAt = now`
  - Save context (debounce if needed; keep simple first)

Add scenePhase handling:
- In `AppRootView` (or a shared app lifecycle handler), on `.background`:
  - attempt `try? modelContext.save()`

### 7) Validation integration
Use the existing `ValidationService` (Phase 2):
- Validate scores 1...15.
- If invalid input:
  - Show an inline error message under the TextField OR use an alert.
  - Do not write invalid values into SwiftData.

### 8) Testing (lightweight for Phase 4)
No UI tests required.

Add at least one new unit test file:
- `usual-rulesTests/SnapshotBridgeTests.swift`

Test:
- Create a small Game with 2 players and 2 holes in-memory (SwiftData in-memory container).
- Ensure `makeSnapshot(game:)` produces expected snapshots and net scores.

## Acceptance criteria
- Users can enter scores for all players on hole 1 and complete it.
- currentHole advances and persists after app relaunch.
- Par 3 fields appear only on par 3 holes.
- Skins and Par 3 pot values display and change appropriately as rollovers occur across completed holes.
- Completing hole 18 marks the game completed.
- No crashes, no data loss after backgrounding.

## Out of scope
- Editing past holes (Phase 6).
- LiveStandingsView (Phase 5).
- GameSummaryView and settlements display (Phase 5).
- Share/export (Phase 5).

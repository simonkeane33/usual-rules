# CURSOR_INSTRUCTIONS_PHASE_5.md

## Phase 5 goal
Implement **Live Standings** during the round and a **Game Summary** screen when the game completes.

At the end of Phase 5, the app should:
- While scoring, show a **LiveStandingsView** (tab within GameView) that displays:
  - Running winnings per player (skins + par 3)
  - Current rollover status for skins and par 3s
  - Completed hole-by-hole breakdown
- When hole 18 is completed and the game is marked `.completed`, show **GameSummaryView**:
  - Skins breakdown table
  - Par 3 breakdown table
  - Final payouts per player (winnings, entry fees, net)
  - Settlement lines (“who pays whom”)
  - Share results (system share sheet)

## Source of truth
- `TECHNICAL_SPEC_V2.md` (LiveStandingsView + GameSummaryView content)
- Calculators from Phase 2 (SkinsCalculator, Par3Calculator, PayoutCalculator, SettlementCalculator)
- `GAME_RULES.md` (for rule-consistent forfeits/rollovers)

## Hard constraints
- Native SwiftUI components only.
- Keep styling default.
- Reuse Phase 2 calculators via SnapshotBridge.
- Do not implement EditScores yet (Phase 6).

## Implementation tasks

### 1) Add a tabbed Game container
Update `GameView` to wrap content in a `TabView` with two tabs:
- **Score** tab: the existing score-entry UI
- **Standings** tab: new `LiveStandingsView(game: game)`

Keep navigation and toolbar consistent across tabs.

### 2) Standings data pipeline (single source)
Create `usual-rules/ViewModels/StandingsViewModel.swift`.

Responsibilities:
- Build a snapshot from SwiftData `Game` using `SnapshotBridge.completedSnapshot(game:upToHoleInclusive:)`.
  - Use `upToHoleInclusive = min(game.currentHole, 18)` but only include holes where **all players have grossScore**.
- Run:
  - `SkinsCalculator.calculate(gameSnapshot)`
  - `Par3Calculator.calculate(gameSnapshot)`
  - `PayoutCalculator.calculate(gameSnapshot, skins:, par3s:)`
  - `SettlementCalculator.settlements(from:)`
- Expose derived display models for SwiftUI.

Important: avoid duplicate business rules inside the UI; UI should read calculator outputs.

### 3) LiveStandingsView
Create `usual-rules/Views/Game/LiveStandingsView.swift`.

UI requirements (keep minimal; match spec):
- Section “Current Standings”:
  - List players sorted by `totalWon` desc.
  - Show: name, skins won €, par 3 won €, running total €.
- Section “Rollover Status”:
  - Show current skins rollover amount and the holes contributing (optional: just amount in Phase 5).
  - Show current par 3 rollover amount.
- Section “Hole-by-hole breakdown”:
  - List of completed holes.
  - Row: hole number + winner name (or “Tied / Rollover”) + amount.
  - For par 3 holes: show winner and amount similarly.

Data refresh:
- Standings must update when the user edits scores in the Score tab.
- Use SwiftData observation (changing HoleScore triggers view refresh) plus recompute in ViewModel.

### 4) Game completion routing
When `GameViewModel.completeHole()` completes hole 18:
- Ensure:
  - `game.status = .completed`
  - `game.completedAt = now`
  - Save context
- Immediately navigate/present `GameSummaryView(game: game)`.

Also: if user opens a completed game from Home, it should open `GameSummaryView` (not GameView).

### 5) GameSummaryView
Create `usual-rules/Views/Game/GameSummaryView.swift`.

Sections (from spec):
- Header:
  - Course name, date.
  - Optional notes field can be present but editing notes/photo is Phase 7; keep notes read-only or omit.

- Skins breakdown table:
  - Use a `Grid` or `List` with 3 columns: Hole / Winner / Amount.

- Par 3 breakdown table:
  - Hole / Winner / Amount / Distance (if applicable).

- Final payouts:
  - List each player:
    - Skins €, Par 3 €, Entry €, Net €.

- Settlement:
  - List “A pays B €X.XX” lines.

- Actions:
  - “Share Results” button using iOS ShareSheet (`UIActivityViewController` bridge).

### 6) Share text format (simple)
Create `usual-rules/Services/ShareTextBuilder.swift`:
- `static func build(game: Game, payouts: [PayoutSummary], settlements: [SettlementLine], skins: [SkinResult], par3s: [Par3Result]) -> String`

Content guidelines:
- Short, readable, no tables.
- Include:
  - Course + date
  - Each player: total won and net
  - Settlement lines

### 7) Edge cases to handle
- Incomplete game (currentHole < 18): standings should still work (completed holes only).
- Forfeits:
  - Skins: hole 18 tie forfeits rollover.
  - Par 3: final par 3 rollover forfeits.
  - These should already be handled by calculators; just ensure you pass the correct hole list into snapshots.

### 8) Tests (add a few)
Add `usual-rulesTests/StandingsPipelineTests.swift`:
- Build a small GameSnapshot with 3 holes (including one par 3) and 3 players.
- Verify that:
  - payouts sum equals pots paid
  - standings ordering matches totalWon
  - settlement totals balance

No UI tests required.

## Acceptance criteria
- During a game, Standings tab updates live as scores are entered.
- After finishing hole 18, GameSummaryView appears and shows correct final totals.
- Completed games open into GameSummaryView from Home.
- Share sheet produces a sensible text output.

## Out of scope
- Editing previous holes (Phase 6).
- Photos/notes editing (Phase 7).
- CSV export.

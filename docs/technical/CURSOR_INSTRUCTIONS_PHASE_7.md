# CURSOR_INSTRUCTIONS_PHASE_7.md

## Phase 7 goal
Deliver the **Enhanced Features** from the roadmap:
- Add **Notes + Photo** capture for a completed game.
- Add **Player stats** (games played, lifetime winnings).
- Add **Course management** (add/edit/delete courses and holes).
- Add **Multiple tee support** with minimal risk (no complex yardage mapping).
- Add **Export to CSV** (share sheet).

Keep UI native SwiftUI only; keep styles default.

## Source of truth
- `TECHNICAL_SPEC_V2.md` (Phase 7 scope + models) 
- Existing Phase 2 calculators + SnapshotBridge/Standings pipeline

## Hard constraints
- Prefer **no schema migrations** in Phase 7.
- If a migration is unavoidable, do it in the smallest possible way and keep it backward compatible.

## Design decision (multiple tees without migrations)
Implement multiple tee support by treating each tee as a separate **Course variant**:
- Example: “Greystones Golf Club (Green)” and “Greystones Golf Club (Blue)”.
- Store the tee label in `Course.defaultTee` (already exists).
- Store tee-specific yardage in each `Hole.yardage`.

This avoids adding per-hole-per-tee structures while still allowing tee selection via course selection.

## Implementation tasks

### 1) Add Settings entry point
If you don’t already have a Settings destination, add from `HomeView` toolbar:
- "Settings" button → `SettingsView()`.

Create folder:
- `usual-rules/Views/Settings/`

### 2) Implement SettingsView (native)
Create `Views/Settings/SettingsView.swift`:
- Use `NavigationStack` + `List` with sections:
  - Players
  - Courses
  - Game types (read-only for now; editing game types can be Phase 8)
  - Preferences (optional: default currency/distance unit)
  - Game rules (open rules markdown view later; for now can link to a placeholder)

### 3) Player stats
#### 3.1 Stats recomputation service
Create `usual-rules/Services/PlayerStatsService.swift`:
- `static func recalculate(context: ModelContext) throws`

Rules:
- For each Player (non-guest), recompute:
  - `gamesPlayed` = number of completed games containing the player
  - `totalWinnings` = sum of `net` from payouts across those completed games
- Use SnapshotBridge + calculators:
  - build a completed snapshot for each completed game (holes 1...18)
  - run Skins/Par3/Payout to get per-player net
- Important: this avoids double counting and keeps stats correct even after editing completed games.

Call sites:
- After a game is completed (in `completeHole()` when hole 18 finishes): call `PlayerStatsService.recalculate(...)`.
- After saving edits to a completed game (EditScoresView): call `PlayerStatsService.recalculate(...)`.

#### 3.2 Players list UI
Create `Views/Settings/PlayersListView.swift`:
- List all non-guest players.
- Show:
  - Name
  - Handicap
  - Games played
  - Lifetime net winnings
- Tap a player → `PlayerDetailView` (optional) showing the same fields and a list of recent games.

### 4) Notes + photo capture
Your `Game` model already has `notes` and `photoData`.

#### 4.1 Notes
Update `GameSummaryView`:
- Add a `Section("Notes")`:
  - `TextEditor` bound to `game.notes`.
  - Save immediately on change (or on leaving view) and update `game.lastModifiedAt`.

#### 4.2 Photo
Add a simple photo picker:
- Use `PhotosPicker` (SwiftUI) to select an image.
- Store as JPEG/HEIC compressed data in `game.photoData`.
- Display the photo (scaled) when present.

Create helper:
- `usual-rules/Services/ImageCompressionService.swift`
  - `static func jpegData(from image: UIImage, maxBytes: Int) -> Data?`
  - Use a small maxBytes target like 1–2 MB.

### 5) Course management
Create:
- `Views/Settings/CoursesListView.swift`
- `Views/Settings/CourseEditorView.swift`
- `Views/Settings/HoleEditorView.swift`

Behavior:
- Courses list:
  - Show all courses.
  - Add button → new course.
  - Swipe delete (confirmation).
  - Tap → edit.

Course editor:
- Edit: name, location, defaultTee.
- Show holes list sorted 1...18.
- Tap hole → Hole editor.

Hole editor:
- Edit: name (optional), par (3/4/5), strokeIndex (1...18), yardage.
- Validation:
  - exactly one hole per number 1...18
  - stroke indexes must be unique 1...18 per course (show a simple alert if duplicates)

Important safety:
- If a course is used by existing games, allow editing but show a confirmation (changes will affect new games; existing games should retain existing hole data reference if you’re using relationships—verify your current model behavior).

### 6) Export to CSV
Create `usual-rules/Services/CSVExportBuilder.swift`:
- `static func payoutsCSV(game: Game, payouts: [PayoutSummary]) -> String`
- `static func holesCSV(game: Game) -> String`

Suggested exports:
- Payouts CSV columns: playerName, skinsWon, par3Won, entryFees, net
- Hole scores CSV columns: holeNumber, playerName, grossScore, strokesReceived, netScore, hitGreen, distanceToPin

Integrate into `GameSummaryView`:
- Add button: "Export CSV" → share sheet presenting two files (or one combined text) via UIActivityViewController.

### 7) Tests
Add at least:
- `usual-rulesTests/PlayerStatsServiceTests.swift`
  - Create 1 completed game with 2 players.
  - Recalculate.
  - Assert gamesPlayed and totalWinnings updated.
- `usual-rulesTests/CSVExportBuilderTests.swift`
  - Verify headers exist and row counts match expected.

## Acceptance criteria
- Settings screen exists from Home.
- Players screen shows lifetime stats and stays correct after editing a completed game.
- GameSummaryView supports notes + photo.
- Courses can be added/edited/deleted.
- CSV export works and opens share sheet.

## Out of scope
- Onboarding.
- Creating custom game types beyond editing basic values.
- iCloud sync.

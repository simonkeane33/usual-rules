# CURSOR_INSTRUCTIONS_PHASE_3.md

## Phase 3 goal
Implement the **Game Setup Flow** and the minimum persisted game creation needed to start scoring.

At the end of Phase 3, the app should allow:
- Selecting a **Game Type** from a splash screen (currently only "Usual Rules").
- Viewing **Home** with game list and ability to start a new game.
- Running a **New Game Setup** multi-step form:
  1) Select Game Type + optionally customize settings (skins/par3 values, currency, distance units)
  2) Select Course (default Greystones)
  3) Select 2–4 Players (recent + all + add new)
- Creating and persisting a new `Game` with:
  - status `.inProgress`
  - currentHole = 1
  - scores pre-created for **every player on every hole** (18 × playerCount)
- Resuming an in-progress game by opening a placeholder `GameShellView` (scoring UI comes in Phase 4).

## Source of truth
- `TECHNICAL_SPEC_V2.md` (navigation flow, setup screens) 
- `GAME_RULES.md` (rules references in UI later, but not required in Phase 3) 
- `GREYSTONES_COURSE_DATA.md` (seeded course should already exist)

## Hard constraints
- Use **native SwiftUI components only**.
- Do not build full scoring UI yet (Phase 4).
- Keep styling default.
- Use SwiftData queries for lists.
- Make the app robust to termination: in-progress games must remain in the store.

## Repo structure
Create folders/files if missing:
- `usual-rules/Views/Splash/`
- `usual-rules/Views/Home/`
- `usual-rules/Views/NewGame/`
- `usual-rules/Views/Game/`
- `usual-rules/ViewModels/`

## Data model alignment check
Ensure seeded data exists from Phase 1:
- GameType: "Usual Rules" with skinsValuePerPlayer 0.50 and par3ValuePerPlayer 1.00
- Course: "Greystones Golf Club" with 18 holes

If any of those are missing, show a user-facing alert in setup screens (do not crash).

## Implementation tasks

### 1) Replace Phase1RootView with real navigation root
Currently you have `Phase1RootView` for debug.

Create `AppRootView.swift`:
- `NavigationStack`
- Presents:
  - `SplashGameTypeView` first
  - then transitions to `HomeView` once a game type is selected

Decision persistence:
- Store last-selected gameTypeId in `@AppStorage("selectedGameTypeId")`.
- On app launch:
  - If selectedGameTypeId exists AND matches a GameType in SwiftData, skip selection and go to Home.
  - Otherwise show Splash.

Keep Phase1 debug screens accessible from Home via a toolbar button "Debug" in `#if DEBUG`.

### 2) Splash screen: Game type selection
Create `Views/Splash/SplashGameTypeView.swift`:
- Display title "Select Game".
- Use `List` bound to SwiftData `@Query` of `GameType`.
- Each row shows:
  - game type name
  - subtext showing skins/par3 values
- On tap:
  - Save selection to `@AppStorage` and navigate to Home.

No custom logo required.

### 3) Home screen: games list + resume
Create `Views/Home/HomeView.swift`:
- Title: "Golf Skins".
- Uses SwiftData `@Query(sort: \Game.lastModifiedAt, order: .reverse)`.
- Sections:
  - In Progress (statusRaw == "inProgress")
  - Completed (statusRaw == "completed")
  - Abandoned (optional to show; can be hidden for now)
- Each game row shows:
  - Course name
  - Date/time started
  - Player count
  - Status badge (in progress)

Toolbar:
- `+` button → opens `NewGameFlowView` as a sheet.
- `Settings` placeholder button (can route to debug screens for now).
- `Debug` button in DEBUG builds that opens Phase 1 debug views.

Resume prompt:
- On appear, if there is exactly one `.inProgress` game, show an alert:
  - "Resume your game?"
  - Buttons: Resume / Not now

Navigation:
- Selecting a game pushes `GameShellView(game: ...)`.

Swipe actions:
- Delete completed games.
- For in-progress games, allow "Abandon" (sets statusRaw = abandoned, updates lastModifiedAt).

### 4) New Game setup flow (multi-step)
Create `Views/NewGame/NewGameFlowView.swift`:
- A `NavigationStack` within a sheet.
- Contains steps:

#### Step A: Game type + settings
Create `NewGameSettingsStepView.swift`:
- GameType picker:
  - default to selectedGameTypeId
  - also allow changing to another game type
- Toggle: "Customize settings"
- If enabled, show:
  - Stepper or TextField for skinsValuePerPlayer (Double) – range 0.25...2.00 step 0.25
  - Stepper or TextField for par3ValuePerPlayer (Double) – range 0.50...5.00 step 0.50
  - Picker for currency: EUR/GBP/USD
  - Picker for distance unit: meters/yards
- Next button pushes course step.

Defaults:
- Pre-fill settings from chosen GameType if not customizing.

#### Step B: Course selection
Create `NewGameCourseStepView.swift`:
- List seeded courses (`@Query` of Course).
- Default select Greystones.
- Show course name + location.
- Next button pushes player selection.

#### Step C: Player selection
Create `NewGamePlayersStepView.swift`:
- Two sections:
  - Recent players (sorted by lastPlayedAt desc, limit 10, exclude isGuest == true)
  - All players (sorted by name)

Selection:
- Use multi-select with checkmarks.
- Validate 2–4 selected.

Add player:
- Present the existing Add Player sheet from Phase 1 (or refactor to a shared AddPlayerView).
- If a new player is saved, auto-select them.

Start Game:
- Button enabled only when valid.
- On tap:
  - Create Game + HoleScores (see below)
  - Dismiss sheet
  - Navigate to GameShellView

### 5) Game creation logic (important)
Create `ViewModels/NewGameViewModel.swift`:
- Holds selected:
  - GameType
  - settings (GameSettings)
  - Course
  - [Player]
- Implement:
  - `func createGame(context: ModelContext) throws -> Game`

Game creation rules:
- status = `.inProgress`
- startedAt = now
- lastModifiedAt = now
- currentHole = 1
- settings persisted on Game (using the existing approach)

Pre-create HoleScores:
- For each hole in `course.holes` (sorted by number 1...18)
- For each selected player:
  - Create `HoleScore` with:
    - holeNumber
    - player
    - grossScore = nil
    - strokesReceived = HandicapCalculator.strokesReceived(handicap: player.handicap, strokeIndex: hole.strokeIndex)
    - hitGreen = nil
    - distanceToPin = nil
  - Associate with the Game relationship.

Important: make sure the relationships are set so SwiftData persists correctly.

Also:
- Update each non-guest player:
  - lastPlayedAt = now
  - gamesPlayed += 1

Save context.

### 6) GameShellView placeholder
Create `Views/Game/GameShellView.swift`:
- Minimal screen that proves game was created correctly.
- Show:
  - Course name
  - Game type
  - Settings values
  - Player list
  - Current hole
  - A list preview of the first hole’s `HoleScore` rows (player name + strokesReceived)

Add two buttons:
- "Enter Scores" (disabled, label only; Phase 4)
- "Quit" sets status to `.abandoned` (or just pop back to Home for now)

### 7) Keep Phase 1 debug tools
Do not delete Phase 1 debug views.
- Keep them accessible from Home → Debug.

## Acceptance criteria
- App launches into Splash game type selection if no selection stored.
- Once selected, opens Home.
- Home lists games by status.
- New Game flow creates a persisted Game.
- HoleScores are pre-created for every player × every hole.
- Restart app: in-progress game still exists; resume prompt appears.
- No crashes if seeded data is missing (show alert).

## Out of scope
- Live scoring UI, hole navigation UI, standings, calculations display (Phase 4+).
- Editing scores (Phase 6).
- Sharing/export.

# CURSOR_INSTRUCTIONS_PHASE_1.md

## Phase 1 goal
Implement **Core Data Models & Persistence** using SwiftUI + SwiftData so the app can:
- Persist Players, Courses, Holes, GameTypes, Games, and HoleScores.
- Seed the database on first launch with:
  - GameType: **Usual Rules**
  - Course: **Greystones Golf Club** (18 holes)
- Provide a minimal UI to prove persistence works (list seeded data + create/delete test players).

This phase is about wiring the foundation correctly; do not build full scoring, skins, par-3 logic, or advanced UI yet.

## Hard constraints
- Use **native SwiftUI** components only (NavigationStack, List, Form, Toolbar, Sheet).
- iOS 17+.
- SwiftData for persistence.
- Keep architecture simple but clean: Models + small services + minimal views.
- Ensure the app launches without runtime warnings/crashes.

## Repo conventions (create if missing)
Create these folders (keep names exact):
- `GolfSkins/Models/`
- `GolfSkins/Persistence/`
- `GolfSkins/Services/`
- `GolfSkins/Views/`
- `GolfSkins/Views/Debug/`
- `GolfSkins/Preview/`

(Replace `GolfSkins` with the actual app module folder name if different.)

## Step-by-step build tasks

### 1) Create SwiftData models
Create files in `GolfSkins/Models/`:

#### `Player.swift`
- `@Model final class Player`
- Fields:
  - `id: UUID`
  - `name: String`
  - `handicap: Int`
  - `createdAt: Date`
  - `lastPlayedAt: Date?`
  - `gamesPlayed: Int`
  - `totalWinnings: Double`
  - `isGuest: Bool`
- Add a convenience init with sensible defaults.
- Add simple validation helpers (non-empty name; handicap 0...54) but do not overbuild.

#### `Course.swift`
- `@Model final class Course`
- Fields:
  - `id: UUID`
  - `name: String`
  - `location: String`
  - `defaultTee: String` (store "Green" as default for Greystones)
  - `createdAt: Date`
- Relationship:
  - `@Relationship(deleteRule: .cascade) var holes: [Hole]`

#### `Hole.swift`
- `@Model final class Hole`
- Fields:
  - `id: UUID`
  - `number: Int` (1...18)
  - `name: String?`
  - `par: Int` (3/4/5)
  - `strokeIndex: Int` (1...18)
  - `yardage: Int`
- Computed:
  - `var isPar3: Bool { par == 3 }`

#### `GameType.swift`
- `@Model final class GameType`
- Fields:
  - `id: UUID`
  - `name: String`
  - `skinsValuePerPlayer: Double` (default 0.50)
  - `par3ValuePerPlayer: Double` (default 1.00)
  - `descriptionText: String` (use `descriptionText` to avoid conflicts)
  - `isDefault: Bool`
  - `createdAt: Date`

#### `GameSettings.swift`
- `struct GameSettings: Codable, Hashable`
- Fields:
  - `skinsValuePerPlayer: Double`
  - `par3ValuePerPlayer: Double`
  - `currency: String` ("EUR" default)
  - `distanceUnit: String` ("meters" default)

#### `Game.swift`
- `@Model final class Game`
- Fields:
  - `id: UUID`
  - `gameType: GameType`
  - `course: Course`
  - `players: [Player]` (SwiftData relationship)
  - `startedAt: Date`
  - `completedAt: Date?`
  - `lastModifiedAt: Date`
  - `statusRaw: String` (store enum raw value)
  - `currentHole: Int`
  - `notes: String?`
  - `photoData: Data?`
- Persist settings:
  - Store `settingsData: Data` and expose `var settings: GameSettings` computed getter/setter.
  - Rationale: Avoid SwiftData transformable edge-cases by owning the encoding/decoding explicitly.
- Relationship:
  - `@Relationship(deleteRule: .cascade) var scores: [HoleScore]`

Also create:
- `enum GameStatus: String, Codable { case inProgress, completed, abandoned }`
- `var status: GameStatus` computed mapping to `statusRaw`.

#### `HoleScore.swift`
- `@Model final class HoleScore`
- Fields:
  - `id: UUID`
  - `holeNumber: Int`
  - `player: Player`
  - `game: Game` (inverse relationship optional)
  - `grossScore: Int?`
  - `strokesReceived: Int`
  - `netScore: Int?` (computed from grossScore and strokesReceived; store optional if you want, but computed is fine)
  - `hitGreen: Bool?`
  - `distanceToPin: Double?`
  - `lastEditedAt: Date?`

**Note:** Keep relationships simple; if SwiftData complains about ambiguous inverse relationships, explicitly add `@Relationship(inverse: ...)` on both sides.

### 2) Create a persistence layer
Create `GolfSkins/Persistence/ModelContainerFactory.swift`:
- Provide:
  - `static func makeMainContainer() -> ModelContainer`
  - Configure schema including all `@Model` types.
  - Use persistent store for the app.

Create `GolfSkins/Persistence/PreviewContainerFactory.swift`:
- Provide:
  - `static func makePreviewContainer() -> ModelContainer`
  - Use `.inMemory` configuration.

### 3) Seed initial data (idempotent)
Create `GolfSkins/Persistence/DataSeeder.swift`:
- `struct DataSeeder { static func seedIfNeeded(context: ModelContext) throws }`
- Behavior:
  1. If there are **no** GameTypes, insert the default GameType "Usual Rules".
  2. If there are **no** Courses, insert Greystones Golf Club + its 18 holes.
  3. Save context.

Seed values (exact):
- GameType:
  - name: "Usual Rules"
  - skinsValuePerPlayer: 0.50
  - par3ValuePerPlayer: 1.00
  - descriptionText: short description
  - isDefault: true

- Course: "Greystones Golf Club", location: "Co. Wicklow, Ireland", defaultTee: "Green"
- Holes: use this exact list (number, name, par, strokeIndex, yardage = Green meters):
  1 Pigs Hollow, par 3, SI 13, 150
  2 Crowe Abbey, par 4, SI 5, 382
  3 Sugar Loaf, par 4, SI 1, 355
  4 Garden, par 4, SI 11, 322
  5 La Touche, par 3, SI 17, 107
  6 Campbells, par 4, SI 3, 325
  7 View Rock, par 4, SI 9, 276
  8 Burnaby, par 4, SI 15, 324
  9 The Bell, par 5, SI 7, 400
  10 Ridge, par 4, SI 2, 399
  11 Oozler, par 3, SI 16, 151
  12 Spinney, par 4, SI 8, 293
  13 Narrows, par 4, SI 10, 297
  14 Dolly, par 3, SI 18, 122
  15 Mill, par 5, SI 6, 468
  16 Rookery, par 3, SI 14, 134
  17 Big Tree, par 4, SI 4, 349
  18 Farm, par 4, SI 12, 330

### 4) Wire SwiftData into the app entry
Update `YourAppNameApp.swift`:
- Create the main `ModelContainer` via `ModelContainerFactory.makeMainContainer()`.
- Inject via `.modelContainer(container)`.
- In the initial view `.task {}` or `onAppear`, run `DataSeeder.seedIfNeeded(context:)` once.
- Show an alert if seeding fails (debug friendly).

### 5) Add minimal Phase 1 UI
Create `GolfSkins/Views/Phase1RootView.swift`:
- Use `NavigationStack`.
- Use a `TabView` with two tabs:
  - `SeededDataView`
  - `PlayersDebugView`

Create `GolfSkins/Views/Debug/SeededDataView.swift`:
- Query and display:
  - All GameTypes (name + values)
  - All Courses (name)
  - When a course is tapped, show its holes in a List.

Create `GolfSkins/Views/Debug/PlayersDebugView.swift`:
- List players (alphabetical).
- Toolbar `+` opens a sheet with a `Form` to add a player (name + handicap + isGuest).
- Support swipe-to-delete.
- This view is only to confirm CRUD persistence; it will be replaced later.

### 6) Implement HandicapCalculator + unit tests
Create `GolfSkins/Services/HandicapCalculator.swift`:
- Implement:
  - `func strokesReceived(handicap: Int, strokeIndex: Int) -> Int`
- Rules:
  - 0...18: 1 stroke on SI ≤ handicap
  - 19...36: 1 stroke on all holes + extra on SI ≤ (handicap - 18)
  - 37...54: 2 strokes on all holes + extra on SI ≤ (handicap - 36)

Create test file `GolfSkinsTests/HandicapCalculatorTests.swift`:
- Add test cases:
  - handicap 10: SI 10 => 1, SI 11 => 0
  - handicap 18: SI 18 => 1
  - handicap 23: SI 5 => 2, SI 6 => 1
  - handicap 36: SI 18 => 2
  - handicap 40: SI 4 => 3, SI 5 => 2

## Acceptance criteria (definition of done)
- App launches and seeds data exactly once.
- Greystones course exists with 18 holes and correct pars/SIs/yardage.
- GameType "Usual Rules" exists with 0.50 and 1.00 defaults.
- PlayersDebugView can add/delete players and changes persist after app relaunch.
- Unit tests for HandicapCalculator pass.

## Cursor execution guidance
When applying these instructions:
1. Generate code in small commits (models first, then container, then seeder, then UI, then tests).
2. After each step, build in Xcode and fix compiler issues before continuing.
3. If SwiftData relationship issues appear, prefer explicit inverses.

## Out of scope (explicitly not now)
- Skins/Par3 calculators.
- Game flow UI (Splash/Home/NewGame/GameView).
- Score editing.
- Export/sharing.


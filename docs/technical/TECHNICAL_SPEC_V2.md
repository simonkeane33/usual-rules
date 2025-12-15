# Golf Skins Tracker - Technical Specification v2

## Technology Stack
- **Framework**: SwiftUI
- **Minimum iOS**: 17.0+
- **Architecture**: MVVM (Model-View-ViewModel)
- **Data Persistence**: SwiftData (Apple's modern data persistence framework)
- **Design System**: Apple Human Interface Guidelines (native components only, no custom styling)

## Core Data Models

### Player
```swift
@Model
class Player {
    var id: UUID
    var name: String
    var handicap: Int // WHS handicap
    var createdAt: Date
    var lastPlayedAt: Date? // For recent players sorting
    var gamesPlayed: Int // Statistics
    var totalWinnings: Double // Lifetime winnings
    var isGuest: Bool // One-off player vs saved player
}
```

### Course
```swift
@Model
class Course {
    var id: UUID
    var name: String
    var location: String
    var holes: [Hole] // 18 holes
    var defaultTee: String // "Blue", "Green", "White", etc.
    var createdAt: Date
}
```

### Hole
```swift
@Model
class Hole {
    var number: Int // 1-18
    var name: String? // Optional hole name
    var par: Int // 3, 4, or 5
    var strokeIndex: Int // 1-18
    var yardage: Int // Distance in meters or yards
    var isPar3: Bool // Computed from par == 3
}
```

### GameType
```swift
@Model
class GameType {
    var id: UUID
    var name: String // e.g., "Usual Rules"
    var skinsValuePerPlayer: Double // Default: 0.50
    var par3ValuePerPlayer: Double // Default: 1.00
    var description: String
    var isDefault: Bool
    var createdAt: Date
}
```

### GameSettings
```swift
struct GameSettings {
    var skinsValuePerPlayer: Double // Can be customized per game
    var par3ValuePerPlayer: Double // Can be customized per game
    var currency: String // "EUR", "GBP", "USD"
    var distanceUnit: String // "meters", "yards"
}
```

### Game
```swift
@Model
class Game {
    var id: UUID
    var gameType: GameType
    var course: Course
    var players: [Player] // 2-4 players
    var settings: GameSettings // Customizable per game
    var startedAt: Date
    var completedAt: Date?
    var lastModifiedAt: Date // For resume functionality
    var status: GameStatus // .inProgress, .completed, .abandoned
    var currentHole: Int // Track progress (1-18)
    var scores: [HoleScore]
    var notes: String? // Optional game notes
    var photoData: Data? // Optional game photo
}

enum GameStatus: String, Codable {
    case inProgress
    case completed
    case abandoned
}
```

### HoleScore
```swift
@Model
class HoleScore {
    var id: UUID
    var gameId: UUID
    var holeNumber: Int
    var playerId: UUID
    var grossScore: Int?
    var strokesReceived: Int // Calculated from handicap + stroke index
    var netScore: Int? // Computed: grossScore - strokesReceived
    var hitGreen: Bool? // For par 3s only
    var distanceToPin: Double? // In meters/yards, for par 3s only
    var lastEditedAt: Date? // Track score modifications
}
```

### SkinResult
```swift
struct SkinResult {
    var holeNumber: Int
    var winnerId: UUID?
    var winnerName: String?
    var potValue: Double
    var isRollover: Bool
    var tiedPlayers: [UUID] // For rollover tracking
}
```

### Par3Result
```swift
struct Par3Result {
    var holeNumber: Int
    var winnerId: UUID?
    var winnerName: String?
    var potValue: Double
    var eligiblePlayers: [(playerId: UUID, distanceToPin: Double)]
    var isRollover: Bool
}
```

### PayoutSummary
```swift
struct PayoutSummary {
    var playerId: UUID
    var playerName: String
    var skinsWon: Double
    var par3sWon: Double
    var totalWinnings: Double
    var entryFees: Double
    var netPayout: Double // totalWinnings - entryFees
}
```

### Settlement
```swift
struct Settlement {
    var fromPlayerId: UUID
    var fromPlayerName: String
    var toPlayerId: UUID
    var toPlayerName: String
    var amount: Double
}
```

## Business Logic Components

### HandicapCalculator
```swift
class HandicapCalculator {
    func calculateStrokesForHole(playerHandicap: Int, strokeIndex: Int) -> Int
    // Returns number of strokes player receives on specific hole
    // Logic: 
    // - Handicap 0-18: 1 stroke on holes with stroke index ≤ handicap
    // - Handicap 19-36: 1 stroke on all holes + additional stroke on (handicap - 18) lowest stroke indexes
    // - Handicap 37-54: 2 strokes on all holes + additional stroke on (handicap - 36) lowest stroke indexes

    func calculateAllStrokes(playerHandicap: Int, course: Course) -> [Int: Int]
    // Returns dictionary of [holeNumber: strokesReceived] for all 18 holes
}
```

### SkinsCalculator
```swift
class SkinsCalculator {
    func calculateSkins(game: Game) -> [SkinResult]
    // For each hole:
    // 1. Get all net scores (only if score entered)
    // 2. Find minimum net score
    // 3. Check if unique winner (only one player has minimum)
    // 4. If unique: award pot (base + rollover), reset rollover
    // 5. If tie: add pot to rollover
    // 6. Special case: hole 18 tie = forfeit accumulated pot

    func getCurrentRollover(game: Game, upToHole: Int) -> Double
    // Calculate current rollover amount for live display
}
```

### Par3Calculator
```swift
class Par3Calculator {
    func calculatePar3s(game: Game) -> [Par3Result]
    // For each par 3:
    // 1. Filter players who hit green AND scored par or better
    // 2. If 0 eligible: rollover pot to next par 3
    // 3. If 1 eligible: award pot (base + rollover)
    // 4. If 2+ eligible: find closest to pin, award pot

    func getCurrentPar3Rollover(game: Game, upToHole: Int) -> Double
    // Calculate current par 3 rollover for live display
}
```

### PayoutCalculator
```swift
class PayoutCalculator {
    func calculatePayouts(game: Game) -> [PayoutSummary]
    // Combines skins + par 3 winnings
    // Returns: totalWon, entryFees, netPayout per player

    func calculateSettlements(payouts: [PayoutSummary]) -> [Settlement]
    // Calculates who owes whom (net payments between players)
    // Uses greedy algorithm to minimize number of transactions
}
```

### ValidationService
```swift
class ValidationService {
    func isValidScore(score: Int, par: Int) -> Bool
    // Prevents impossible scores (must be 1-15)

    func isValidDistance(distance: Double, unit: String) -> Bool
    // Validates distance to pin (0-100m or 0-300ft)

    func canCompleteHole(scores: [HoleScore]) -> Bool
    // Checks all players have entered scores for current hole
}
```

## App Structure

### Navigation Flow
```
SplashScreen (Game Type Selection)
  → HomeView (game list, new game button, settings)
    → ResumeGamePrompt (if in-progress game exists)
    → NewGameSetup
      → SelectGameType (list of game types)
      → CustomizeGameSettings (optional)
      → SelectCourse
      → SelectPlayers (quick-select recent + add new)
      → GameView (live scoring)
        → HoleScoreEntry (per hole, per player)
        → EditScoreView (edit any hole)
        → CurrentStandings (live calculation)
        → GameSummary (on completion)
          → SettlementView (who pays whom)
          → ShareResults
```

### Key Views

#### SplashScreen
- App logo/branding
- "Select Game Type" prompt
- List of available game types (currently just "Usual Rules")
- "Create Custom Game Type" button (future)
- Transitions to HomeView after selection or auto-loads default

#### HomeView
- Navigation title: "Golf Skins"
- List of games (recent first):
  - In-progress games (highlighted/badged)
  - Completed games (show date, course, winner)
- "Resume Game" alert on launch if in-progress game exists
- Toolbar:
  - "+" New Game button
  - Settings button
  - Rules reference button
- Pull to refresh
- Swipe actions: Resume/Delete

#### NewGameSetup (Multi-step form)
**Step 1: Game Type & Settings**
- Game type picker (default: "Usual Rules")
- "Customize Settings" toggle
  - Skins value per player (stepper: €0.25 - €2.00)
  - Par 3 value per player (stepper: €0.50 - €5.00)
  - Currency picker (EUR/GBP/USD)
  - Distance unit picker (meters/yards)

**Step 2: Course Selection**
- Course picker (default: Greystones Golf Club)
- Tee selection (Blue/Green/White)
- "Add Course" button for future

**Step 3: Player Selection**
- "Recent Players" section (last 10, sorted by lastPlayedAt)
- "All Players" section (alphabetical)
- Player row: Name, Handicap, tap to select (checkmark)
- Must select 2-4 players (validation)
- "Add New Player" button
- "Start Game" button (enabled when 2-4 selected)

**AddPlayerSheet**
- Name text field
- Handicap picker (0-54)
- "Guest Player" toggle (not saved to roster)
- "Save" button

#### GameView
**Top Section:**
- Progress indicator: "Hole X of 18"
- Current hole name and par
- "Edit Previous Scores" button
- Current pot values:
  - "Skins Pot: €X.XX" (base + rollover)
  - "Par 3 Pot: €X.XX" (if current hole is par 3)

**Player Cards (Vertical scroll):**
For each player:
- Player name and handicap
- Strokes received: "X shot(s)"
- Gross score input (number pad, prominent)
- Net score display (auto-calculated, green badge)
- For par 3 holes only:
  - "Hit Green" toggle
  - Distance to pin input (decimal keyboard, unit shown)

**Bottom Navigation:**
- "Previous Hole" button (disabled on hole 1)
- "Complete Hole" button (validates all scores entered)
- "Next Hole" button (after completion)
- "Quit Game" button (saves progress, confirmation dialog)

**Hole Completed State:**
- Show skin result: "Winner: [Name] - €X.XX" or "Tied - Rolls Over"
- Show par 3 result (if applicable)
- Haptic feedback on completion

#### EditScoresView
- Hole selector (1-18 tabs or picker)
- Shows completed holes only
- Same player card layout as GameView
- "Save Changes" button
- "Cancel" button
- Updates all calculations on save

#### LiveStandingsView (Tab within GameView)
**Current Standings:**
- Player list sorted by winnings
- For each player:
  - Name
  - Skins won: €X.XX (count of holes)
  - Par 3s won: €X.XX (count)
  - Running total: €X.XX
  - Current leader badge (🏆)

**Rollover Status:**
- "Active Skins Rollover: €X.XX (Holes: X, X, X)"
- "Active Par 3 Rollover: €X.XX (Holes: X, X)"

**Hole-by-Hole Breakdown (Expandable):**
- List of completed holes
- Hole number, winner, amount
- Tap to expand: show all scores

#### GameSummaryView
**Header:**
- "Game Complete" title
- Course name, date
- Option to add photo (camera/library picker)
- Notes text field

**Skins Breakdown (Table):**
| Hole | Winner | Amount |
|------|--------|--------|
| 1    | John   | €2.00  |
| 2-3  | Tied   | Roll   |
| 4    | Mike   | €6.00  |

**Par 3 Breakdown (Table):**
| Hole | Winner | Amount | Distance |
|------|--------|--------|----------|
| 1    | John   | €4.00  | 2.5m     |

**Final Payouts (Cards):**
For each player:
- Name (large)
- Skins: €X.XX
- Par 3s: €X.XX
- Entry: -€X.XX
- **Net: €X.XX** (green if positive, red if negative)

**Settlement (Simplified):**
- "Quick Settlement" section
- List of transactions:
  - "Mike pays John €5.00"
  - "Sarah pays John €3.00"

**Actions:**
- "Share Results" button (exports formatted text)
- "Save to History" button
- "Play Again" button (same settings, players, course)

#### SettingsView (Grouped List)
**Players Section:**
- List all players (name, handicap, games played)
- Swipe to edit/delete
- "Add Player" button

**Courses Section:**
- List all courses
- Swipe to edit/delete
- "Add Course" button

**Game Types Section:**
- List game types
- "Usual Rules" (default, can edit settings)
- "Add Game Type" button (future)

**Preferences:**
- Default currency picker
- Default distance unit picker
- Default number of players picker (2/3/4)

**App Info:**
- Version number
- "Game Rules" button (opens GAME_RULES.md view)
- "About" section

### Design Principles (Apple HIG - Native Only)

**Components:**
- NavigationStack for navigation
- List for all list views
- Form for settings/setup screens
- Picker for selections (segmented, wheel, menu)
- TextField with appropriate keyboards
- Toggle for boolean inputs
- Button with native styles (.prominent, .bordered, etc.)
- Card for player info (GroupBox)
- ProgressView for loading states

**Layout:**
- VStack/HStack/ZStack for layouts
- Grid for scorecard tables
- ScrollView where needed
- .padding() and .spacing() for white space

**Colors:**
- System colors only (.primary, .secondary, .green, .red, .blue)
- Semantic colors (.background, .secondaryBackground)
- No custom hex colors

**Typography:**
- System fonts (.title, .headline, .body, .caption)
- Dynamic Type support
- No custom fonts

**Icons:**
- SF Symbols only (figure.golf, flag, trophy, person, gear, etc.)
- System sizes (.small, .medium, .large)

**Animations:**
- Native transitions (.fade, .slide)
- withAnimation() for state changes
- Spring animations for interactions

**Feedback:**
- Haptic feedback (.success, .warning, .error) on key actions
- Alert for confirmations
- Toast/banner for temporary feedback (not custom, use alert)

**Accessibility:**
- VoiceOver labels on all interactive elements
- Dynamic Type support
- High contrast mode support
- Semantic colors for color blind users

## Data Pre-population

### Default Game Type: "Usual Rules"
```swift
GameType(
    name: "Usual Rules",
    skinsValuePerPlayer: 0.50,
    par3ValuePerPlayer: 1.00,
    description: "Standard skins game with par 3 challenge. Skins roll over, par 3s roll over.",
    isDefault: true
)
```

### Greystones Golf Club (see GREYSTONES_COURSE_DATA.md)
Pre-loaded on first launch with all 18 holes configured.

## Development Phases

### Phase 1: Core Data Models & Persistence ✅
- Set up SwiftData models (Player, Course, Hole, GameType, Game, HoleScore)
- Create data container and preview data
- Implement HandicapCalculator with unit tests
- Pre-load Greystones Golf Club
- Pre-load "Usual Rules" game type

### Phase 2: Calculators & Business Logic ✅
- SkinsCalculator with unit tests (including rollover logic)
- Par3Calculator with unit tests (including rollover logic)
- PayoutCalculator with unit tests
- ValidationService with unit tests
- Settlement calculation logic

### Phase 3: Game Setup Flow (Must Have) ✅
- SplashScreen with game type selection
- HomeView with game list (empty state)
- NewGameSetup multi-step form:
  - Game type & settings customization
  - Course selection
  - Player selection (with recent players)
- AddPlayerSheet
- Player management (add/edit/delete)

### Phase 4: Live Scoring (Must Have) ✅
- GameView with hole navigation
- Score entry per player (with validation)
- Auto-calculation of net scores
- Par 3 specific inputs (hit green, distance)
- Current pot value display
- Quit and resume game functionality
- Auto-save on background

### Phase 5: Standings & Summary (Must Have) ✅
- LiveStandingsView (during game)
- Rollover status display
- Hole-by-hole breakdown
- GameSummaryView (on completion)
- Final payout cards
- Settlement view (who pays whom)
- Share results (formatted text export)
- Game history list

### Phase 6: Score Editing & Management (Must Have) ✅
- EditScoresView (edit any hole)
- Undo last hole
- Delete game (with confirmation)
- Resume in-progress game on launch
- Recent players sorting

### Phase 7: Enhanced Features (Should Have)
- Game photos and notes
- Statistics and history analysis
- Player lifetime winnings
- Course management (add/edit courses)
- Multiple tee support
- Export to CSV

### Phase 8: Polish & UX (Nice to Have)
- Onboarding tutorial
- App icon and branding
- Refined animations
- Performance optimization
- Comprehensive error handling
- Loading states
- Empty states

## Testing Strategy
- Unit tests for all calculator logic (HandicapCalculator, SkinsCalculator, Par3Calculator, PayoutCalculator)
- Test various handicap scenarios (0, 10, 18, 23, 36+)
- Test rollover edge cases (multiple consecutive ties)
- Test 18th hole tie scenarios (skins forfeited)
- Test par 3 rollover (no eligible players)
- Test score editing and recalculation
- SwiftUI Preview for all views
- Test game save/resume functionality
- Test with 2, 3, and 4 player scenarios

## Error Handling
- Network errors (N/A - offline-first app)
- Data persistence errors (alert user, retry)
- Invalid score entry (validation with feedback)
- Missing course/player data (prevent game start)
- App backgrounding during game (auto-save)
- Data corruption recovery (backup/restore)

## Performance Considerations
- Lazy loading for game history list
- Efficient SwiftData queries
- Debounced score input (avoid excessive recalculation)
- Image compression for game photos
- Limit game history retention (optional auto-archive)

## Future Enhancements (Post-Launch)
- Multiple game types (Nassau, Stableford, Match Play)
- Multiplayer sync (iCloud/CloudKit for group games)
- Apple Watch companion app
- Widgets for quick game start
- Siri shortcuts
- Course GPS/maps integration
- Stat tracking and trends
- Leaderboards and achievements

# Golf Skins Tracker - Technical Specification

## Technology Stack
- **Framework**: SwiftUI
- **Minimum iOS**: 17.0+
- **Architecture**: MVVM (Model-View-ViewModel)
- **Data Persistence**: SwiftData (Apple's modern data persistence framework)
- **Design System**: Apple Human Interface Guidelines

## Core Data Models

### Player
```swift
- id: UUID
- name: String
- handicap: Int (WHS handicap)
- createdAt: Date
```

### Course
```swift
- id: UUID
- name: String
- holes: [Hole] (18 holes)
- createdAt: Date
```

### Hole
```swift
- number: Int (1-18)
- par: Int (3, 4, or 5)
- strokeIndex: Int (1-18)
- isPar3: Bool (computed from par == 3)
```

### Game
```swift
- id: UUID
- course: Course
- players: [Player] (2-4)
- startedAt: Date
- completedAt: Date?
- status: GameStatus (inProgress, completed)
- scores: [HoleScore]
```

### HoleScore
```swift
- id: UUID
- gameId: UUID
- holeNumber: Int
- playerId: UUID
- grossScore: Int
- strokesReceived: Int (calculated from handicap + stroke index)
- netScore: Int (computed: grossScore - strokesReceived)
- hitGreen: Bool (for par 3s only)
- distanceToPin: Double? (in meters, for par 3s only)
```

### SkinResult
```swift
- holeNumber: Int
- winnerId: UUID?
- potValue: Double
- isRollover: Bool
```

### Par3Result
```swift
- holeNumber: Int
- winnerId: UUID?
- potValue: Double
- eligiblePlayers: [UUID]
```

## Business Logic Components

### HandicapCalculator
```swift
func calculateStrokesForHole(playerHandicap: Int, strokeIndex: Int) -> Int
// Returns number of strokes player receives on specific hole
// Logic: 
// - Handicap 0-18: 1 stroke on holes with stroke index ≤ handicap
// - Handicap 19-36: 1 stroke on all holes + additional stroke on (handicap - 18) lowest stroke indexes
// - Handicap 37-54: 2 strokes on all holes + additional stroke on (handicap - 36) lowest stroke indexes
```

### SkinsCalculator
```swift
func calculateSkins(game: Game) -> [SkinResult]
// For each hole:
// 1. Get all net scores
// 2. Find minimum net score
// 3. Check if unique winner (only one player has minimum)
// 4. If unique: award pot (base + rollover), reset rollover
// 5. If tie: add pot to rollover
// 6. Special case: hole 18 tie = forfeit accumulated pot
```

### Par3Calculator
```swift
func calculatePar3s(game: Game) -> [Par3Result]
// For each par 3:
// 1. Filter players who hit green AND scored par or better
// 2. If 0 eligible: rollover pot to next par 3
// 3. If 1 eligible: award pot (base + rollover)
// 4. If 2+ eligible: find closest to pin, award pot
```

### PayoutCalculator
```swift
func calculatePayouts(game: Game) -> [PlayerId: PayoutSummary]
// Combines skins + par 3 winnings
// Returns: totalWon, entryFees, netPayout per player
```

## App Structure

### Navigation Flow
```
LaunchScreen
  → HomeView (game list, new game button, settings)
    → NewGameSetup
      → SelectCourse
      → SelectPlayers (2-4)
      → GameView (live scoring)
        → HoleScoreEntry (per hole, per player)
        → CurrentStandings (live calculation)
        → GameSummary (on completion)
```

### Key Views

#### HomeView
- List of recent/in-progress games
- "New Game" button
- Settings button (manage courses, players)
- Game rules reference link

#### NewGameSetup
- Course selector (dropdown/list)
- Player selector (multi-select, 2-4 players)
- Display entry fees based on course + player count
- "Start Game" button

#### GameView
- Top: Current hole indicator (1-18)
- Player cards showing:
  - Name, handicap
  - Current hole gross score input
  - Strokes received (auto-calculated)
  - Net score (auto-calculated)
- For par 3s: Additional inputs
  - "Hit Green?" toggle
  - Distance to pin input (meters)
- Navigation: Previous/Next hole
- "Complete Hole" button
- Live standings tab

#### LiveStandingsView
- Current skins won (with rollover indicator)
- Current par 3s won
- Running total per player
- Rollover pot values

#### GameSummaryView
- Final skins breakdown (table: hole, winner, value)
- Final par 3 breakdown
- Total winnings per player
- Net payout calculation
- Share/export option

### Design Principles (Apple HIG)
- Use native SwiftUI components (List, Form, NavigationStack, Picker)
- SF Symbols for icons (golf-related where possible)
- System colors with semantic meaning (green for wins, red for rollover)
- Haptic feedback on hole completion
- Pull-to-refresh on game list
- Swipe actions for game management
- Dark mode support
- Dynamic Type support for accessibility
- VoiceOver labels for accessibility

## Data Pre-population

### Greystones Golf Club (Initial Course)
```swift
Course(
  name: "Greystones Golf Club",
  holes: [
    Hole(number: 1, par: 4, strokeIndex: TBD),
    // ... need full stroke index data
  ]
)
```
**ACTION REQUIRED**: Provide stroke index for all 18 holes at Greystones

## Development Phases

### Phase 1: Core Data Models & Persistence
- Set up SwiftData models
- Create sample data for testing
- Implement HandicapCalculator with unit tests

### Phase 2: Calculators & Business Logic
- SkinsCalculator with unit tests
- Par3Calculator with unit tests  
- PayoutCalculator with unit tests

### Phase 3: Game Setup Flow
- HomeView with game list
- NewGameSetup (course + player selection)
- Add/Edit Player views
- Add/Edit Course views

### Phase 4: Live Scoring
- GameView with hole navigation
- Score entry per player
- Auto-calculation of net scores
- Par 3 specific inputs

### Phase 5: Standings & Summary
- LiveStandingsView
- GameSummaryView with full breakdown
- Export/share functionality

### Phase 6: Polish & UX
- Animations and transitions
- Haptic feedback
- Error handling and validation
- Onboarding/tutorial
- Game rules reference view

## Testing Strategy
- Unit tests for all calculator logic
- SwiftUI Preview for all views
- Test with various handicap scenarios
- Test rollover edge cases
- Test 18th hole tie scenarios

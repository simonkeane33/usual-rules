# CURSOR_INSTRUCTIONS_DECIMAL_HANDICAPS.md

## Goal
Support decimal handicaps (e.g., 10.1, 14.8) instead of only integer handicaps.

## Current state
- `Player.handicap` is `Int`
- Handicap input uses Picker with integer values (0-54)
- HandicapCalculator expects `Int` handicaps

## Required changes
- Change `Player.handicap` from `Int` to `Double`
- Update all UI inputs to allow decimal entry
- Update HandicapCalculator to handle decimal handicaps correctly
- Update all tests

---

## Implementation

### 1) Update Player model (SCHEMA CHANGE - requires migration handling)

In `Player.swift`, change:
```swift
// Before
var handicap: Int

// After
var handicap: Double
```

**Important:** This is a schema change. Handle it one of two ways:

**Option A (Recommended): Clean migration with version**
```swift
@Model
final class Player {
    // Add schema version if not present
    @Attribute(.unique) var id: UUID
    var name: String
    var handicap: Double  // Changed from Int
    // ... rest of properties
}
```

Then in `usual_rulesApp.swift`, update the ModelContainer configuration:
```swift
let schema = Schema([
    Player.self,
    Course.self,
    Hole.self,
    GameType.self,
    Game.self,
    HoleScore.self
])

let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

do {
    container = try ModelContainer(for: schema, configurations: [modelConfiguration])
} catch {
    fatalError("Could not create ModelContainer: \(error)")
}
```

**Option B (Quick but data-destructive): Reset app data**
- This change will cause existing data to be incompatible
- Users will need to erase app data or reinstall
- For development, erase the simulator after making the change

Choose Option A for production readiness or Option B for speed during development.

### 2) Update HandicapCalculator

In `HandicapCalculator.swift`, change function signatures:

```swift
// Before
static func calculateStrokesForHole(playerHandicap: Int, strokeIndex: Int) -> Int

// After
static func calculateStrokesForHole(playerHandicap: Double, strokeIndex: Int) -> Int
```

Implementation (use **rounded** handicap for stroke calculation):
```swift
static func calculateStrokesForHole(playerHandicap: Double, strokeIndex: Int) -> Int {
    // WHS handicaps are applied based on rounded value
    let roundedHandicap = Int(playerHandicap.rounded())

    // Existing logic using roundedHandicap instead of playerHandicap
    if roundedHandicap <= 0 {
        return 0
    } else if roundedHandicap <= 18 {
        return strokeIndex <= roundedHandicap ? 1 : 0
    } else if roundedHandicap <= 36 {
        let extraStrokes = roundedHandicap - 18
        return 1 + (strokeIndex <= extraStrokes ? 1 : 0)
    } else {
        let extraStrokes = roundedHandicap - 36
        return 2 + (strokeIndex <= extraStrokes ? 1 : 0)
    }
}
```

Similarly for `calculateAllStrokes`:
```swift
static func calculateAllStrokes(playerHandicap: Double, course: Course) -> [Int: Int]
```

### 3) Update UI inputs for handicap entry

#### AddPlayerSheet / Player editor
Replace the Picker with a TextField:

**Before:**
```swift
Picker("Handicap", selection: $handicap) {
    ForEach(0...54, id: \.self) { value in
        Text("\(value)").tag(value)
    }
}
```

**After:**
```swift
TextField("Handicap", value: $handicap, format: .number)
    .keyboardType(.decimalPad)
    .textFieldStyle(.roundedBorder)
```

Bind `$handicap` to a `Double` state variable.

Add validation:
- Allow values 0.0 - 54.0
- Show inline error if out of range

#### PlayersListView
Update display to show decimal:
```swift
Text("Handicap: \(player.handicap, specifier: "%.1f")")
```

#### PlayerDetailView
Same decimal formatting.

#### GameView / PlayerScoreCard
Display handicap with one decimal place:
```swift
Text("Handicap: \(player.handicap, specifier: "%.1f")")
```

### 4) Update all snapshot structures

If `PlayerSnapshot` exists (from Phase 2):
```swift
struct PlayerSnapshot: Codable {
    let id: UUID
    let name: String
    let handicap: Double  // Changed from Int
    let isGuest: Bool
}
```

### 5) Update SnapshotBridge

In `SnapshotBridge.swift`, ensure the bridge correctly converts `Double` handicaps:
```swift
PlayerSnapshot(
    id: player.id,
    name: player.name,
    handicap: player.handicap,  // Now Double
    isGuest: player.isGuest
)
```

### 6) Update ALL tests

Search the test files for:
- `handicap:` initialization
- Change all `handicap: 10` to `handicap: 10.0`
- Update test expectations for decimal handicaps

Examples:
```swift
// Before
let player = Player(name: "John", handicap: 18)

// After
let player = Player(name: "John", handicap: 18.0)
```

Test with decimal handicaps:
```swift
// Test fractional handicap
let player = Player(name: "Sarah", handicap: 14.8)
// Should round to 15 for stroke calculation
XCTAssertEqual(HandicapCalculator.calculateStrokesForHole(playerHandicap: 14.8, strokeIndex: 15), 1)
XCTAssertEqual(HandicapCalculator.calculateStrokesForHole(playerHandicap: 14.8, strokeIndex: 16), 0)
```

### 7) Update seeded data

In the data seeding code (if any), update default handicaps to `Double`:
```swift
// Example
let defaultPlayers = [
    Player(name: "John", handicap: 18.0),
    Player(name: "Sarah", handicap: 12.0)
]
```

---

## Testing plan

### Unit tests
1. Test HandicapCalculator with decimal handicaps:
   - 10.1 rounds to 10
   - 14.8 rounds to 15
   - 18.5 rounds to 19

2. Test edge cases:
   - 0.0 handicap
   - 54.0 handicap
   - Mid-range decimals (18.3, 21.7, etc.)

### Manual tests
1. Add a new player with handicap 14.8
2. Start a game with that player
3. Verify strokes received calculation is correct
4. Edit player's handicap to 10.1
5. Verify UI displays and saves decimal correctly

---

## Acceptance criteria
- Player model uses `Double` for handicap
- UI allows entering decimal handicaps (e.g., 14.8)
- HandicapCalculator rounds decimals correctly for stroke calculation
- All displays show handicaps with 1 decimal place (e.g., "14.8")
- All tests pass
- No data loss (if using proper migration) OR clear communication about data reset

## Migration note
If you choose Option A (proper migration), after the schema change:
- Existing players with integer handicaps will be interpreted as X.0 automatically by SwiftData
- Example: handicap `18` becomes `18.0`
- No data loss

If you choose Option B (reset):
- After schema change, erase simulator data
- On real devices, users would need to reinstall (not ideal for production)

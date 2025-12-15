# CURSOR_INSTRUCTIONS_PHASE_2.md

## Phase 2 goal
Implement and unit-test all **core business logic** (calculations + validation) for the "Usual Rules" game.

Phase 2 is strictly about correctness and test coverage—UI should not expand beyond what exists in Phase 1.

## Inputs (source of truth)
- Rules: `GAME_RULES.md`
- Course seed: `GREYSTONES_COURSE_DATA.md`
- App spec: `TECHNICAL_SPEC_V2.md`

## Deliverables
Create these new modules/files:
- `usual-rules/Services/ValidationService.swift`
- `usual-rules/Services/SkinsCalculator.swift`
- `usual-rules/Services/Par3Calculator.swift`
- `usual-rules/Services/PayoutCalculator.swift`
- `usual-rules/Services/SettlementCalculator.swift` (may be part of PayoutCalculator; separate is fine)

Create these tests:
- `usual-rulesTests/ValidationServiceTests.swift`
- `usual-rulesTests/SkinsCalculatorTests.swift`
- `usual-rulesTests/Par3CalculatorTests.swift`
- `usual-rulesTests/PayoutCalculatorTests.swift`
- `usual-rulesTests/SettlementCalculatorTests.swift`

## Hard constraints
- No UI work except what’s needed to compile.
- Keep calculators pure/deterministic (no ModelContext required).
- Prefer operating on plain structs built from model snapshots (DTOs) for tests.
- Do not depend on seeded Greystones data in unit tests; tests should create their own minimal course/hole structures.

## Core assumptions (document in code)
1. **Skins winner** uses **net score** (gross minus strokes received), and must be an outright lowest net score.
2. **Par 3 eligibility** requires:
   - `hitGreen == true`
   - player made **par or better on gross score** (`grossScore <= hole.par`)
   - distance is required when multiple eligible players exist

   NOTE: If you want this to be **net par or better** instead, isolate that rule in one function so we can flip it later.
3. Skins rollover carries to the next hole; Par 3 rollover carries to the next **par 3 hole** only.
4. If hole 18 skin is tied, the rollover is forfeited (no payout for that accumulated pot).
5. If the final par 3 on the course is not won, that pot is forfeited.

## Data helpers (recommended)
Create a new file: `usual-rules/Services/GameSnapshots.swift` containing lightweight structs used for tests.

Suggested types:
```swift
struct HoleSnapshot: Hashable {
  let number: Int
  let par: Int
  let strokeIndex: Int
  let isPar3: Bool
}

struct PlayerSnapshot: Hashable {
  let id: UUID
  let name: String
  let handicap: Int
}

struct HoleScoreSnapshot: Hashable {
  let holeNumber: Int
  let playerId: UUID
  var grossScore: Int?
  var strokesReceived: Int
  var hitGreen: Bool?
  var distanceToPin: Double?

  var netScore: Int? {
    guard let grossScore else { return nil }
    return grossScore - strokesReceived
  }
}

struct GameSnapshot {
  let players: [PlayerSnapshot]
  let holes: [HoleSnapshot]
  let settings: GameSettings
  let scores: [HoleScoreSnapshot]
}
```

Add helper functions like:
- `scores(for holeNumber: Int) -> [HoleScoreSnapshot]`
- `hole(_ number: Int) -> HoleSnapshot?`

## 1) ValidationService
Implement `ValidationService` with the following API:
```swift
struct ValidationService {
  func isValidScore(_ score: Int) -> Bool // accept 1...15
  func isValidHandicap(_ handicap: Int) -> Bool // accept 0...54
  func isValidDistanceToPin(_ distance: Double) -> Bool // accept 0...100 (unit-agnostic for now)

  func canCompleteHole(players: [PlayerSnapshot], holeScores: [HoleScoreSnapshot]) -> Bool
  // true if each player has a non-nil grossScore
}
```

Tests:
- Valid scores (1, 15) / invalid (0, 16)
- Handicap bounds (0, 54) / invalid (-1, 55)
- canCompleteHole: false when any grossScore is nil

## 2) SkinsCalculator
Implement as a pure service:
```swift
struct SkinResult: Equatable {
  let holeNumber: Int
  let winnerId: UUID?
  let potValue: Double
  let isRollover: Bool
}

struct SkinsCalculator {
  func calculate(game: GameSnapshot) -> [SkinResult]
  func potForHole(playersCount: Int, skinsValuePerPlayer: Double) -> Double
}
```

Rules:
- Base pot per hole = `skinsValuePerPlayer * Double(players.count)`.
- For each hole 1..18:
  - Collect net scores for all players where grossScore is present.
  - If any player is missing a score for the hole, treat the hole as **not completed** and return `SkinResult` with `winnerId == nil`, `potValue == 0`, `isRollover == false`.
  - Find lowest net score.
  - If unique lowest: winner gets (base pot + rollover accumulator), rollover resets to 0.
  - If tied lowest: no winner, rollover accumulator += base pot; result should show `isRollover == true`, `potValue == rollover accumulator` (so UI can display current accumulated pot for that hole).
- Special case hole 18:
  - If tie on hole 18, rollover is forfeited; result should be no winner and potValue 0.

Tests (minimum):
1. No rollover: single hole unique winner pays base pot.
2. Two-hole rollover then win: hole1 tied, hole2 tied, hole3 winner gets 3x base pot.
3. Hole 18 tie forfeits: set up rollover then tie hole 18; assert no payout on hole 18 and total skins paid excludes rollover.
4. Incomplete hole scores: any missing gross score makes that hole produce potValue 0 and no winner.

## 3) Par3Calculator
Implement:
```swift
struct Par3Result: Equatable {
  let holeNumber: Int
  let winnerId: UUID?
  let potValue: Double
  let isRollover: Bool
}

struct Par3Calculator {
  func calculate(game: GameSnapshot) -> [Par3Result]
  func potForPar3(playersCount: Int, par3ValuePerPlayer: Double) -> Double
}
```

Rules:
- Only evaluate holes where `hole.isPar3 == true`.
- Base pot per par 3 = `par3ValuePerPlayer * Double(players.count)`.
- Eligibility (see assumptions):
  - hitGreen == true
  - grossScore != nil
  - grossScore <= hole.par
- Winner selection:
  - If 0 eligible: rollover += base pot, result `winnerId=nil`, `isRollover=true`, `potValue=rollover`.
  - If 1 eligible: that player wins base pot + rollover, rollover resets.
  - If 2+ eligible: choose minimum `distanceToPin` (must be non-nil); if any eligible player lacks distance, treat as test failure (assert in tests) and return no winner for safety.
- Final par 3 forfeiture:
  - If the **last par 3 hole** ends with rollover (no winner), it is forfeited (result potValue 0, no winner).

Tests (minimum):
1. No eligible players -> rollover.
2. Single eligible -> wins base + rollover.
3. Multiple eligible -> closest distance wins.
4. Final par 3 rollover forfeited.

## 4) PayoutCalculator
Implement:
```swift
struct PayoutSummary: Equatable {
  let playerId: UUID
  let skinsWon: Double
  let par3Won: Double
  let totalWon: Double
  let entryFees: Double
  let net: Double
}

struct PayoutCalculator {
  func calculate(game: GameSnapshot, skins: [SkinResult], par3s: [Par3Result]) -> [PayoutSummary]
}
```

Rules:
- Entry fees per player:
  - Skins entry = `skinsValuePerPlayer * 18`
  - Par3 entry = `par3ValuePerPlayer * (number of par 3 holes in course)`
  - Total entryFees = skins entry + par3 entry
- Winnings:
  - Sum skins pots where player is winner.
  - Sum par3 pots where player is winner.

Tests:
- Verify entry fees for Greystones-like course (5 par 3s) using settings.
- Verify totals add up: sum(player.totalWon) == sum(all pots paid).

## 5) SettlementCalculator
Implement a minimal transaction minimizer:
```swift
struct SettlementLine: Equatable {
  let fromPlayerId: UUID
  let toPlayerId: UUID
  let amount: Double
}

struct SettlementCalculator {
  func settlements(from payouts: [PayoutSummary]) -> [SettlementLine]
}
```

Rules:
- Players with negative `net` pay players with positive `net`.
- Use a greedy approach:
  - Sort debtors ascending (most negative first)
  - Sort creditors descending (most positive first)
  - Pay min(owed, due) until balanced
- Ensure:
  - All amounts are rounded to 2 decimals.
  - Total outflow == total inflow (within 0.01).

Tests:
- 2-player simple case.
- 4-player case with multiple creditors/debtors.

## Acceptance criteria
- All new test suites pass.
- Edge cases around rollovers and forfeits are covered.
- Calculators do not crash on partial/incomplete data; they should behave predictably.
- No UI regressions.

## Cursor execution notes
- Implement tests first where practical.
- Keep each calculator independent; do not cross-call except via inputs/outputs.
- Add doc-comments referencing the exact rules (without copying long text).

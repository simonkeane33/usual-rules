# CURSOR_INSTRUCTIONS_PAR3_POT_FIX.md

## Goal
Fix the Par 3 pot calculation. Currently the winner receives the full pot (€1 × all players), but they should only receive **€1 per losing player**.

## Bug description
**Current behavior (incorrect):**
- 4 players, €1.00 par3ValuePerPlayer
- Winner receives: €1.00 × 4 = €4.00

**Expected behavior (correct):**
- 4 players, €1.00 par3ValuePerPlayer  
- Winner receives: €1.00 × 3 (losing players) = €3.00

## Correct formula
Par 3 pot per hole = **par3ValuePerPlayer × (playerCount - 1)**

The winner doesn't contribute to the pot they win—only the losing players pay in.

## Entry fees model (important clarification)
Confirm with the user which model applies:

**Model A (likely correct):** Everyone pays entry, winner nets less
- Each player pays: €1.00 × 5 par 3s = €5.00 entry
- Winner receives: €3.00 from pot
- Winner's net profit: €3.00 - €1.00 = €2.00

**Model B:** No upfront entry, losers pay winner directly
- No entry fee charged
- Losers each pay €1 to winner after hole
- Winner's net profit: €3.00

For consistency with the skins game structure (which charges entry upfront), **assume Model A** unless told otherwise.

---

## Files to change

### 1) Par3Calculator.swift
Find the function that calculates the base pot per par 3.

Current (incorrect):
```swift
let basePot = game.settings.par3ValuePerPlayer * Double(game.players.count)
```

Change to:
```swift
let basePot = game.settings.par3ValuePerPlayer * Double(game.players.count - 1)
```

Apply this wherever the base par 3 pot is computed (check for similar calculations with playerCount).

### 2) LivePotService.swift
Find `par3PotForCurrentHole(game:)`.

Current (incorrect):
```swift
let basePot = game.settings.par3ValuePerPlayer * Double(playerCount)
```

Change to:
```swift
let basePot = game.settings.par3ValuePerPlayer * Double(playerCount - 1)
```

This ensures the live pot display shows the correct amount during play.

### 3) PayoutCalculator.swift
Find where entry fees are calculated.

The **entry fee** calculation should remain:
```swift
let par3Entry = par3ValuePerPlayer * Double(par3HoleCount)
```

This is correct—each player pays full entry. The winner just receives less from the pot.

### 4) Update all Par 3-related tests
In `Par3CalculatorTests.swift` and `PayoutCalculatorTests.swift`:

For any test that creates a Par 3 scenario:
- If 4 players, update expected pot value from €4.00 to €3.00
- If 3 players, update from €3.00 to €2.00
- If 2 players, update from €2.00 to €1.00

Example fix:
```swift
// Before
XCTAssertEqual(result.potValue, 4.0) // 4 players × €1

// After
XCTAssertEqual(result.potValue, 3.0) // (4-1) players × €1
```

### 5) Update StandingsPipelineTests.swift (if affected)
If any integration tests verify total pot amounts, update them similarly.

### 6) Verify rollover logic
When a par 3 rolls over, ensure:
- The **rolled amount** is also based on (playerCount - 1)
- Example: Par 3 #1 (no winner) → rolls €3.00
- Par 3 #2 (with winner) → winner gets €3.00 (base) + €3.00 (rollover) = €6.00

---

## Acceptance criteria
- With 4 players at €1.00 per player, par 3 winner receives €3.00 (not €4.00)
- Live pot display shows €3.00 during play
- Entry fees remain €5.00 per player (for 5 par 3s)
- All tests pass with updated expectations
- Rollover calculations remain correct

## Validation steps
1. Start a new 4-player game
2. On hole 1 (par 3):
   - One player hits green + makes par
   - Complete hole
   - Check standings: winner should have €3.00 for par 3
3. Verify in Game Summary that final payout is correct
4. Run all tests (Cmd+U)

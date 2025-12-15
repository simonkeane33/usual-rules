# CURSOR_INSTRUCTIONS_RESUME_LOOP_FIX.md

## Goal
Fix the **resume alert loop** bug and simplify the UX around resuming an in-progress game.

Currently, when the user quits a game, they see a "Resume your game?" alert that keeps reappearing (loop) even after tapping **Not now**. The fix is to **remove the automatic alert** and make resuming a game an explicit, clear action from Home.

## High-level behavior
- When the app launches and there is an in-progress game:
  - Home should show that game in an **In Progress** section.
  - The user resumes the game by **tapping the game row** (or a dedicated Resume button in that row).
- No automatic resume alert should appear.
- When the user taps **Quit** in a game:
  - The app should pop back to Home.
  - The game should remain `.inProgress` and visible in the In Progress list until explicitly abandoned or completed.

## Files likely involved
- `HomeView.swift`
- `GameView.swift` (or `GameShellView.swift` if still in use)
- Any helper types around resume prompts or alert state

Adjust names/paths to match the actual project (they may be prefixed with `usual-rules/Views/...`).

---

## 1) Remove the automatic resume alert from HomeView

### What to remove
In `HomeView`, find logic like this (names approximate):

- A `@State` var, e.g.:
  - `@State private var showResumeAlert = false`
- An `.onAppear { ... }` or `.task { ... }` that:
  - Queries for in-progress games
  - If exactly one is found, sets `showResumeAlert = true`
- An `.alert("Resume your game?", isPresented: $showResumeAlert) { ... }` with **Not now / Resume** actions.

**Remove**:
- The `@State showResumeAlert` property.
- The `.onAppear` / `.task` that sets it.
- The `.alert` modifier that shows the resume dialog.

After this change, Home should not present any alert automatically when it appears.

### Keep explicit navigation
Ensure that the **In Progress** section in the list behaves like this:

- It shows all games where `status == .inProgress`.
- Tapping the row for an in-progress game pushes `GameView(game: game)` onto the NavigationStack.

This becomes the one clear, explicit way to resume a game.

---

## 2) Verify Quit behavior in GameView

Open `GameView.swift` (or the main live scoring screen) and inspect the **Quit** button.

### Expected behavior
- Quit should **only**:
  - Ask for confirmation (Alert).
  - On confirm: dismiss the view and return to Home.
- Quit should **not**:
  - Change the game status to `.abandoned` automatically.
  - Present any additional alert when Home appears.

### Implementation details

1. Ensure `GameView` has:
   ```swift
   @Environment(\.dismiss) private var dismiss
   ```

2. In the Quit button action:
   - Show an `Alert` asking something like "Quit game? You can resume it later from Home." with **Cancel** and **Quit**.
   - On the Quit confirm action:
     - Option A (recommended): simply call `dismiss()` and **do not** modify `game.status`.
     - Option B (if you want Quit to abandon): set `game.status = .abandoned`, update `lastModifiedAt`, save the context, then `dismiss()`.

3. Do **not** trigger any resume-related state from within `GameView`.

---

## 3) Clean up any leftover resume state

Search the project for terms like:
- `showResumeAlert`
- `resumeGameAlert`
- "Resume your game?"

Remove any remaining references and confirm:
- There is no global or `@AppStorage` flag that re-triggers the alert.
- HomeView does not present an alert automatically based on in-progress games.

---

## 4) Optional: improve In Progress section in HomeView

To make resuming clearer without alerts:

- In the In Progress section row for each game, display:
  - Course name
  - Started date/time
  - Current hole (e.g., "Hole 5 of 18")
  - A small badge or label "In Progress".

- Optionally add a **Resume** label on the trailing side of the row (using `Label` or `HStack`), but keep it simple and native.

No alerts are required; navigation itself is enough.

---

## 5) Manual regression checks
After applying the changes, run through these flows:

1. **Resume loop check**
   - Start a new game.
   - Enter to GameView.
   - Tap Quit → confirm.
   - Confirm you land on Home and **no alert** appears.
   - Tap the in-progress game row on Home → it opens GameView again.

2. **Completed game**
   - Finish a game (complete all 18 holes).
   - From Home, tap the completed game.
   - You should go directly to `GameSummaryView` (as implemented in Phase 5), and no resume alert should appear.

3. **Abandon flow (if supported)**
   - On Home, swipe an in-progress game and choose **Abandon**.
   - Confirm status updates and the game disappears from the In Progress list.

If any alert with the text "Resume your game?" still appears, search again and remove the remaining alert code.

---

## Acceptance criteria
- Quitting a game never causes a resume alert loop.
- Home does not present a resume alert automatically.
- In-progress games can be resumed by tapping their row on Home.
- Completed games still open directly into the summary view.
- All existing tests continue to pass.


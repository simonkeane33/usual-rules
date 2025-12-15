# CURSOR_INSTRUCTIONS_PHASE_8.md

## Phase 8 goal
Do **Polish & UX hardening** to get the app ready for real usage and App Store-style quality.

Phase 8 focuses on:
- Onboarding / first-run guidance
- Better empty states and error handling
- Performance cleanup (SwiftData queries and recomputation)
- App icon + basic branding assets integration
- Small UX details (loading states, confirmations, accessibility)

No new core features or game modes.

## Source of truth
- `TECHNICAL_SPEC_V2.md` Phase 8: Polish & UX (Nice to Have)
- Apple HIG principles (native components, clarity, deference, depth)

## Hard constraints
- Keep SwiftUI native components.
- Avoid schema migrations unless absolutely required.
- Avoid large refactors; prefer incremental improvements.

## Implementation tasks

### 1) Onboarding (minimal, native)
Create `Views/Onboarding/OnboardingView.swift`:
- Show only on first launch (`@AppStorage("didCompleteOnboarding")`).
- 2–3 pages using `TabView` paging style:
  1. What the app does (skins + par 3 tracking)
  2. How to start a game (select game type → add players → start)
  3. Key rule reminders (hole 18 skins forfeited if tied; par 3 eligibility)
- Final button: "Get Started" → sets didCompleteOnboarding = true.

Integrate into `AppRootView`:
- If onboarding not complete, show onboarding first.

### 2) Game Rules in-app reader
Currently Settings has a “Game Rules link”. Implement it:
- Add `RulesView.swift` that loads `GAME_RULES.md` from the app bundle and displays it.
- Use a simple `ScrollView` with `Text`.
- Keep formatting basic (no markdown rendering library).

Bundle step:
- Add `GAME_RULES.md` to the Xcode target Copy Bundle Resources.

### 3) Empty states everywhere
Add friendly, minimal empty states:
- HomeView:
  - If no games: show text “No games yet” and a prominent “Start New Game” button.
- Players list:
  - If no players: show “Add your first player”.
- Courses list:
  - If no courses: show “Add a course”.

Use native `ContentUnavailableView` where available.

### 4) Loading / saving feedback
Add lightweight feedback:
- When saving edits / creating games / exporting CSV:
  - Show a brief `ProgressView` overlay or a disabled button state.
- Keep it simple; do not add third-party toast libraries.

### 5) Accessibility pass
Audit key screens:
- GameView score fields:
  - Add `.accessibilityLabel` including player name and hole.
- Buttons:
  - Ensure clear labels for VoiceOver.
- Ensure Dynamic Type works (avoid fixed frames).

### 6) Performance cleanup
Standings recomputation can become expensive.
- Ensure `StandingsViewModel` recomputes only when necessary:
  - Debounce score change events (e.g., 150–250ms) before recalculating.
  - Or recompute on “Complete Hole” and on explicit edits save.

If you keep live recomputation on every keystroke, at minimum:
- Use local input state (String) and commit to SwiftData only when valid.

### 7) Improve error handling
- Centralize alerts for:
  - Missing seeded data
  - Save failures
  - CSV export failures
- Prefer simple `Alert`.

### 8) App icon + name
Add placeholder app icon assets:
- Create `Assets.xcassets/AppIcon` with a simple generated icon.
- Update display name if needed.

(If you have a real icon later, swap it out.)

### 9) Regression checks
- Run the full test suite.
- Manually verify:
  - Create game, enter scores, view standings, finish game, summary, share/export.
  - Edit completed game updates stats.
  - Undo last hole works.

## Acceptance criteria
- Onboarding shows only once.
- Rules view displays the bundled rules.
- Empty states are present and helpful.
- App feels stable: no crashes, no major UI jank.
- Accessibility labels exist on key inputs.
- Tests pass.


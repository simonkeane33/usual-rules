# CURSOR_INSTRUCTIONS_RELOCATE_HOLE_BUTTONS.md

## Goal
Relocate the "Undo Last Hole" and "Complete Hole" buttons in GameView so they don't block content beneath them.

## Current issue
The buttons are likely placed at the bottom of the scroll view and are:
- Blocking player score cards or other content
- Making it hard to access fields below them
- Not following iOS patterns for bottom actions

## Recommended solution
Move the buttons to a **sticky bottom toolbar** that sits above the tab bar, always visible without blocking scrollable content.

---

## Implementation

### Option A: Bottom toolbar (Recommended)

Use a **VStack with Spacer** pattern to keep buttons at the bottom without blocking scroll content.

**In `ScoreEntryView.swift`** (or wherever the Score tab content is):

```swift
var body: some View {
    VStack(spacing: 0) {
        // Scrollable content
        ScrollView {
            VStack(spacing: 16) {
                // Existing hole info section
                holeInfoSection

                // Existing players section
                playersSection
            }
            .padding()
        }

        // Bottom button bar (sticky, always visible)
        bottomButtonBar
            .background(Color(uiColor: .systemBackground))
    }
}

private var bottomButtonBar: some View {
    VStack(spacing: 8) {
        Divider()

        HStack(spacing: 12) {
            // Undo Last Hole button
            Button {
                showUndoAlert = true
            } label: {
                Label("Undo", systemImage: "arrow.uturn.backward")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(!viewModel.canUndoLastHole)

            // Complete Hole button
            Button {
                completeHole()
            } label: {
                Label("Complete Hole", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.canCompleteHole)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
```

### Option B: Toolbar buttons (Alternative)

Move buttons to the top toolbar instead of bottom.

```swift
.toolbar {
    // Undo in leading position
    ToolbarItem(placement: .topBarLeading) {
        Button {
            showUndoAlert = true
        } label: {
            Label("Undo", systemImage: "arrow.uturn.backward")
        }
        .disabled(!viewModel.canUndoLastHole)
    }

    // Complete in trailing position
    ToolbarItem(placement: .topBarTrailing) {
        Button {
            completeHole()
        } label: {
            Label("Complete", systemImage: "checkmark.circle")
        }
        .disabled(!viewModel.canCompleteHole)
    }
}
```

Note: This option is less prominent for the primary action (Complete Hole).

### Option C: Floating Action Button (Not recommended for this use case)

A floating button overlays content and is better for single primary actions, not paired actions.

---

## Recommended approach: Option A

**Why Option A is best:**
- Keeps primary actions prominent and accessible
- Doesn't block scrollable content
- Follows iOS patterns (similar to Messages app send button)
- Complete Hole gets visual prominence (`.borderedProminent`)
- Undo is secondary (`.bordered`)
- Always visible without scrolling

---

## Visual structure

```
┌─────────────────────────────┐
│ < Back    Game      Quit    │  ← Toolbar
├─────────────────────────────┤
│                             │
│  [Scrollable content]       │
│                             │
│  Hole info                  │
│  Player cards               │
│  Player cards               │
│  Player cards               │
│  ...                        │
│                             │
│  [Content continues...]     │
│                             │
├─────────────────────────────┤
│  ─────────────────────────  │  ← Divider
│  [Undo] [Complete Hole]     │  ← Sticky bottom bar
└─────────────────────────────┘
│  Score      Standings       │  ← Tab bar
└─────────────────────────────┘
```

---

## Implementation steps

### 1) Locate the current button placement

In `ScoreEntryView.swift` or `GameView.swift`, find where these buttons currently exist:
- "Undo Last Hole"
- "Complete Hole"

They're likely in a `HStack` or `VStack` at the bottom of the player section.

### 2) Remove buttons from current location

Delete or comment out the existing button code.

### 3) Restructure the view

Wrap the entire view body in a VStack:
```swift
var body: some View {
    VStack(spacing: 0) {
        ScrollView {
            // All existing content
        }

        // New bottom bar
        bottomButtonBar
    }
}
```

### 4) Add the bottom button bar

Use the code from Option A above.

### 5) Test scrolling behavior

- Scroll through all players
- Verify buttons stay at bottom
- Verify content doesn't get cut off
- Verify buttons don't overlap tab bar

### 6) Adjust padding if needed

If there's not enough space between the last player and the buttons:
```swift
ScrollView {
    VStack(spacing: 16) {
        // content
    }
    .padding()
    .padding(.bottom, 8) // Extra padding at bottom
}
```

---

## Acceptance criteria
- Buttons are always visible at the bottom
- Scrollable content is fully accessible
- No content is blocked by buttons
- Complete Hole button is prominent (filled style)
- Undo button is secondary (bordered style)
- Buttons stay above tab bar
- Proper spacing on all iPhone sizes

## Edge cases
- Very tall player list (4 players + long hole names)
- Small devices (iPhone SE)
- Landscape orientation (optional)

---

## Alternative for tight spaces

If the bottom bar takes too much space, consider a single-button approach:

```swift
// Single prominent button for primary action
Button {
    completeHole()
} label: {
    Label("Complete Hole", systemImage: "checkmark.circle.fill")
        .frame(maxWidth: .infinity)
}
.buttonStyle(.borderedProminent)
.controlSize(.large)
.disabled(!viewModel.canCompleteHole)

// Move Undo to toolbar menu
.toolbar {
    ToolbarItem(placement: .topBarTrailing) {
        Menu {
            Button(role: .destructive) {
                showUndoAlert = true
            } label: {
                Label("Undo Last Hole", systemImage: "arrow.uturn.backward")
            }
            .disabled(!viewModel.canUndoLastHole)
        } label: {
            Label("More", systemImage: "ellipsis.circle")
        }
    }
}
```

This gives maximum space to content while keeping the primary action prominent.

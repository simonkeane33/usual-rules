# CURSOR_INSTRUCTIONS_HOLE_SELECTOR.md

## Goal
Add a hole selector to GameView that allows non-linear navigation to view and edit scores from any hole (1-18), not just the current hole.

## Current state
- GameView only shows the current hole (game.currentHole)
- Previous/Complete Hole buttons for linear navigation only
- Cannot view or edit scores from other holes without using separate EditScoresView

## Required features
1. **Hole selector UI**: Allow selecting any hole 1-18
2. **View any hole**: Display score cards for selected hole
3. **Edit completed holes**: Allow editing scores on previously completed holes
4. **Current hole indicator**: Clearly show which hole is "current" (in progress)
5. **Complete Hole logic**: Only allow completing the current hole, not past/future holes

---

## Recommended UI: Horizontal scrollable hole picker

Similar to golf GPS apps - a horizontal row of hole numbers with visual indicators for status.

```
┌─────────────────────────────┐
│  < Back    Game      Quit   │
├─────────────────────────────┤
│  ┌─────────────────────┐    │
│  │ 1│ 2│ 3│●4│ 5│ 6... │    │  ← Scrollable hole selector
│  └─────────────────────┘    │
│                             │
│  Hole 4 of 18               │  ← Selected hole info
│  Pigs Hollow                │
│  Par 3 • SI 13              │
│                             │
│  [Player score cards]       │
│  ...                        │
└─────────────────────────────┘
```

Legend:
- `1` `2` `3` = Completed holes (gray background)
- `●4` = Current hole (highlighted/accent color)
- `5` `6` = Future holes (light gray)

---

## Implementation

### 1) Add state for selected hole in GameViewModel

```swift
@Published var selectedHole: Int

init(game: Game, context: ModelContext) {
    self.game = game
    self.modelContext = context
    self.selectedHole = game.currentHole  // Default to current hole
}

var isViewingCurrentHole: Bool {
    selectedHole == game.currentHole
}

var isViewingCompletedHole: Bool {
    selectedHole < game.currentHole && GameProgressService.isHoleComplete(game: game, holeNumber: selectedHole)
}

var isViewingFutureHole: Bool {
    selectedHole > game.currentHole
}
```

### 2) Add computed properties for selected hole

```swift
var selectedHoleInfo: Hole? {
    game.course.holes.first(where: { $0.number == selectedHole })
}

var scoresForSelectedHole: [HoleScore] {
    let scores = game.scores.filter { $0.holeNumber == selectedHole }
    return scores.sorted { 
        ($0.player?.name ?? "") < ($1.player?.name ?? "")
    }
}
```

### 3) Create HoleSelectorView component

Create `Views/Game/HoleSelectorView.swift`:

```swift
import SwiftUI

struct HoleSelectorView: View {
    let game: Game
    @Binding var selectedHole: Int

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(1...18, id: \.self) { holeNumber in
                        HoleButton(
                            holeNumber: holeNumber,
                            status: holeStatus(for: holeNumber),
                            isSelected: selectedHole == holeNumber
                        ) {
                            withAnimation {
                                selectedHole = holeNumber
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
            .frame(height: 50)
            .background(Color(uiColor: .secondarySystemBackground))
            .onAppear {
                proxy.scrollTo(selectedHole, anchor: .center)
            }
            .onChange(of: selectedHole) { _, newValue in
                withAnimation {
                    proxy.scrollTo(newValue, anchor: .center)
                }
            }
        }
    }

    private func holeStatus(for holeNumber: Int) -> HoleStatus {
        if holeNumber == game.currentHole {
            return .current
        } else if holeNumber < game.currentHole && GameProgressService.isHoleComplete(game: game, holeNumber: holeNumber) {
            return .completed
        } else {
            return .future
        }
    }
}

enum HoleStatus {
    case completed
    case current
    case future
}

struct HoleButton: View {
    let holeNumber: Int
    let status: HoleStatus
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("\(holeNumber)")
                .font(.subheadline.weight(isSelected ? .bold : .regular))
                .frame(width: 36, height: 36)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(Circle())
                .overlay {
                    if status == .current {
                        Circle()
                            .stroke(Color.accentColor, lineWidth: 2)
                    }
                }
        }
    }

    private var backgroundColor: Color {
        if isSelected {
            return .accentColor
        }
        switch status {
        case .completed:
            return Color(uiColor: .systemGray4)
        case .current:
            return Color(uiColor: .systemGray5)
        case .future:
            return Color(uiColor: .systemGray6)
        }
    }

    private var foregroundColor: Color {
        isSelected ? .white : .primary
    }
}
```

### 4) Update ScoreEntryView to use selectedHole

Replace references to `viewModel.currentHole` with `viewModel.selectedHole`:

```swift
var body: some View {
    VStack(spacing: 0) {
        // Add hole selector at top
        HoleSelectorView(game: viewModel.game, selectedHole: $viewModel.selectedHole)

        ScrollView {
            VStack(spacing: 16) {
                // Hole info for SELECTED hole
                holeInfoSection

                // Player cards for SELECTED hole
                playersSection
            }
            .padding()
            .padding(.bottom, 8)
        }

        // Bottom button bar
        bottomButtonBar
    }
}

private var holeInfoSection: some View {
    VStack(alignment: .leading, spacing: 8) {
        Text("Hole \(viewModel.selectedHole) of 18")
            .font(.title2.bold())

        if let hole = viewModel.selectedHoleInfo {
            HStack {
                Text(hole.name ?? "")
                    .font(.headline)
                Spacer()
                Text("Par \(hole.par)")
                Text("•")
                Text("SI \(hole.strokeIndex)")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }

        // Show warning if viewing non-current hole
        if !viewModel.isViewingCurrentHole {
            Label(
                viewModel.isViewingCompletedHole ? "Viewing completed hole" : "Viewing future hole",
                systemImage: viewModel.isViewingCompletedHole ? "checkmark.circle" : "clock"
            )
            .font(.caption)
            .foregroundStyle(viewModel.isViewingCompletedHole ? .green : .orange)
            .padding(.top, 4)
        }
    }
}
```

### 5) Update bottom button bar logic

Only show Complete Hole button when viewing current hole:

```swift
private var bottomButtonBar: some View {
    VStack(spacing: 8) {
        Divider()

        HStack(spacing: 12) {
            // Undo button - only when viewing current hole and can undo
            if viewModel.isViewingCurrentHole && viewModel.canUndoLastHole {
                Button {
                    showUndoAlert = true
                } label: {
                    Label("Undo", systemImage: "arrow.uturn.backward")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }

            // Complete Hole - only when viewing current hole
            if viewModel.isViewingCurrentHole {
                Button {
                    completeHole()
                } label: {
                    Label("Complete Hole", systemImage: "checkmark.circle.fill")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!viewModel.canCompleteHole)
            } else if viewModel.isViewingCompletedHole {
                // Show "Jump to Current" button when viewing a completed hole
                Button {
                    withAnimation {
                        viewModel.selectedHole = viewModel.game.currentHole
                    }
                } label: {
                    Label("Jump to Current Hole", systemImage: "arrow.forward")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
```

### 6) Allow editing scores on selected hole

The existing PlayerScoreCard should already support editing. Just ensure:
- Fields are editable even when viewing non-current holes
- Updates save to the correct hole (use `viewModel.selectedHole`)
- Validation still applies

### 7) Update completeHole function

Ensure it only completes the current hole, not the selected hole:

```swift
private func completeHole() {
    guard viewModel.isViewingCurrentHole else { return }

    let completed = viewModel.completeHole(context: viewModel.modelContext)

    if completed {
        // Game complete, navigate to summary
    } else {
        // Move to next hole
        viewModel.selectedHole = viewModel.game.currentHole
    }
}
```

---

## Alternative: Picker-style selector

If you prefer a more compact UI, use a Menu picker:

```swift
Menu {
    ForEach(1...18, id: \.self) { holeNumber in
        Button {
            viewModel.selectedHole = holeNumber
        } label: {
            HStack {
                Text("Hole \(holeNumber)")
                if holeNumber == viewModel.game.currentHole {
                    Image(systemName: "arrow.right")
                }
                if GameProgressService.isHoleComplete(game: viewModel.game, holeNumber: holeNumber) {
                    Image(systemName: "checkmark")
                }
            }
        }
    }
} label: {
    Label("Hole \(viewModel.selectedHole)", systemImage: "arrow.up.arrow.down")
}
```

But the horizontal scrollable selector is more visual and golf-app-like.

---

## Acceptance criteria
- User can tap any hole number (1-18) to view that hole
- Selected hole's score cards are displayed
- Current hole is visually distinct (highlighted)
- Completed holes have visual indicator
- Can edit scores on any hole
- Complete Hole button only appears when viewing current hole
- Smooth animations when changing holes
- Hole selector scrolls to keep selected hole visible

---

## Testing

1. Start a game, complete hole 1
2. Use hole selector to navigate back to hole 1
3. Verify you can see/edit hole 1 scores
4. Navigate to hole 3 (future hole)
5. Verify fields are present but can't complete it
6. Navigate back to hole 2 (current)
7. Complete hole 2
8. Verify selector updates and hole 3 becomes current

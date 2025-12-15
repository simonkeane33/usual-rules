# CURSOR_INSTRUCTIONS_APP_USAGE_GUIDE.md

## Goal
Create an in-app usage guide/tutorial so users understand how to use the Golf Skins app effectively.

## Current state
- Onboarding shows on first launch (basic 3-page intro)
- No in-app help for specific features
- Users may not understand scoring workflow, handicap system, or standings

## Required features
1. **How to Use** view accessible from Settings
2. Step-by-step guide for common tasks
3. Screenshots or illustrations (optional, can use text + icons)
4. Search/navigation within help

---

## Recommended approach: Multi-section help view

Create a scrollable help guide with collapsible sections.

```
┌─────────────────────────────┐
│  < Settings    Help         │
├─────────────────────────────┤
│  Getting Started            │
│  > Starting a New Game      │
│  > Adding Players           │
│  > Selecting a Course       │
│                             │
│  During the Round           │
│  > Entering Scores          │
│  > Navigating Holes         │
│  > Par 3 Closest to Pin     │
│  > Viewing Live Standings   │
│                             │
│  After the Round            │
│  > Viewing Final Results    │
│  > Sharing & Exporting      │
│  > Editing Past Scores      │
│                             │
│  Understanding the App      │
│  > How Handicaps Work       │
│  > Skins & Rollovers        │
│  > Par 3 Challenge          │
│  > Settlements              │
└─────────────────────────────┘
```

---

## Implementation

### Create HelpView.swift

Create `Views/Settings/HelpView.swift`:

```swift
import SwiftUI

struct HelpView: View {
    var body: some View {
        List {
            Section("Getting Started") {
                NavigationLink("Starting a New Game") {
                    HelpDetailView(topic: .startingGame)
                }
                NavigationLink("Adding Players") {
                    HelpDetailView(topic: .addingPlayers)
                }
                NavigationLink("Selecting a Course") {
                    HelpDetailView(topic: .selectingCourse)
                }
            }

            Section("During the Round") {
                NavigationLink("Entering Scores") {
                    HelpDetailView(topic: .enteringScores)
                }
                NavigationLink("Navigating Between Holes") {
                    HelpDetailView(topic: .navigatingHoles)
                }
                NavigationLink("Par 3 Closest to Pin") {
                    HelpDetailView(topic: .par3Closest)
                }
                NavigationLink("Viewing Live Standings") {
                    HelpDetailView(topic: .liveStandings)
                }
                NavigationLink("Completing a Hole") {
                    HelpDetailView(topic: .completingHole)
                }
            }

            Section("After the Round") {
                NavigationLink("Viewing Final Results") {
                    HelpDetailView(topic: .finalResults)
                }
                NavigationLink("Sharing Results") {
                    HelpDetailView(topic: .sharing)
                }
                NavigationLink("Editing Past Scores") {
                    HelpDetailView(topic: .editingScores)
                }
            }

            Section("Understanding the App") {
                NavigationLink("How Handicaps Work") {
                    HelpDetailView(topic: .handicaps)
                }
                NavigationLink("Skins & Rollovers") {
                    HelpDetailView(topic: .skins)
                }
                NavigationLink("Par 3 Challenge") {
                    HelpDetailView(topic: .par3Challenge)
                }
                NavigationLink("Settlements") {
                    HelpDetailView(topic: .settlements)
                }
            }

            Section("Managing Data") {
                NavigationLink("Player Management") {
                    HelpDetailView(topic: .playerManagement)
                }
                NavigationLink("Course Management") {
                    HelpDetailView(topic: .courseManagement)
                }
                NavigationLink("Deleting Games") {
                    HelpDetailView(topic: .deletingGames)
                }
            }
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
    }
}
```

### Create HelpDetailView.swift

```swift
import SwiftUI

enum HelpTopic {
    case startingGame
    case addingPlayers
    case selectingCourse
    case enteringScores
    case navigatingHoles
    case par3Closest
    case liveStandings
    case completingHole
    case finalResults
    case sharing
    case editingScores
    case handicaps
    case skins
    case par3Challenge
    case settlements
    case playerManagement
    case courseManagement
    case deletingGames
}

struct HelpDetailView: View {
    let topic: HelpTopic

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(content.title)
                    .font(.title2.bold())

                ForEach(content.steps, id: \.self) { step in
                    HelpStepView(step: step)
                }
            }
            .padding()
        }
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var content: HelpContent {
        HelpContent.content(for: topic)
    }
}

struct HelpStepView: View {
    let step: HelpStep

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let number = step.number {
                HStack(alignment: .top, spacing: 12) {
                    Text("\(number)")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(width: 28, height: 28)
                        .background(Color.accentColor)
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(step.title)
                            .font(.headline)
                        Text(step.description)
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(step.title)
                        .font(.headline)
                    Text(step.description)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }

            if let tip = step.tip {
                Label(tip, systemImage: "lightbulb.fill")
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .padding(8)
                    .background(Color.orange.opacity(0.1))
                    .cornerRadius(8)
            }
        }
        .padding(.vertical, 4)
    }
}
```

### Create HelpContent model

```swift
import Foundation

struct HelpContent {
    let title: String
    let steps: [HelpStep]

    static func content(for topic: HelpTopic) -> HelpContent {
        switch topic {
        case .startingGame:
            return HelpContent(
                title: "Starting a New Game",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "Tap the + Button",
                        description: "From the home screen, tap the blue + button (bottom right) or the + icon in the top toolbar.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Select Game Type",
                        description: "Choose 'Usual Rules' or your custom game type. You can customize skins and par 3 values.",
                        tip: "Leave settings as default for a standard game."
                    ),
                    HelpStep(
                        number: 3,
                        title: "Choose a Course",
                        description: "Select the course you're playing. Greystones Golf Club is pre-loaded.",
                        tip: "You can add more courses in Settings."
                    ),
                    HelpStep(
                        number: 4,
                        title: "Select Players",
                        description: "Choose 2-4 players from your roster or add new players. Recent players appear first.",
                        tip: "You need at least 2 players to start a game."
                    ),
                    HelpStep(
                        number: 5,
                        title: "Start Game",
                        description: "Tap 'Start Game' and you'll be taken to hole 1 to begin scoring.",
                        tip: nil
                    )
                ]
            )

        case .enteringScores:
            return HelpContent(
                title: "Entering Scores",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "View Current Hole",
                        description: "The screen shows the current hole number, name, par, and stroke index.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Enter Gross Scores",
                        description: "For each player, tap the 'Gross Score' field and enter their score (1-15). The net score calculates automatically based on their handicap.",
                        tip: "Gross score is the actual number of strokes, before handicap."
                    ),
                    HelpStep(
                        number: 3,
                        title: "Par 3 Information",
                        description: "On par 3 holes, toggle 'Hit green' and select which player was 'Closest to pin' (if 2+ players hit the green).",
                        tip: "Only players who hit the green AND scored par or better are eligible for the par 3 prize."
                    ),
                    HelpStep(
                        number: 4,
                        title: "Complete the Hole",
                        description: "Once all players have scores entered, tap 'Complete Hole' to move to the next hole.",
                        tip: "The app saves automatically, so you can quit anytime and resume later."
                    )
                ]
            )

        case .navigatingHoles:
            return HelpContent(
                title: "Navigating Between Holes",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Hole Selector",
                        description: "At the top of the score screen, you'll see a horizontal row showing holes 1-18.",
                        tip: "Tap any hole number to jump to that hole."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Hole Status Indicators",
                        description: "• Gray background = Completed holes\n• Colored with border = Current hole (in progress)\n• Light gray = Future holes",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Viewing Other Holes",
                        description: "You can view and edit any hole's scores, not just the current one. Jump back to review past holes or ahead to pre-enter scores.",
                        tip: "Only the current hole can be 'completed' to advance the game."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Jump to Current Hole",
                        description: "If you're viewing a different hole, tap 'Jump to Current Hole' to return to where you left off.",
                        tip: nil
                    )
                ]
            )

        case .par3Closest:
            return HelpContent(
                title: "Par 3 Closest to Pin",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Who is Eligible?",
                        description: "A player is eligible for the par 3 prize if they:\n• Hit the green in regulation\n• Scored par or better on that hole",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Mark Hit Green",
                        description: "For each player on a par 3 hole, toggle 'Hit green' if they reached the green in regulation.",
                        tip: "Hitting the green doesn't guarantee winning - they must also score par or better."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Select Closest to Pin",
                        description: "If 2 or more players are eligible, toggle 'Closest to pin' for the player who was closest. Only one player can be selected.",
                        tip: "The app will require this selection before you can complete the hole."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Par 3 Rollovers",
                        description: "If no one is eligible or only one player is eligible (no contest), the pot rolls over to the next par 3.",
                        tip: "The final par 3 rollover is forfeited if unclaimed (house wins)."
                    )
                ]
            )

        case .handicaps:
            return HelpContent(
                title: "How Handicaps Work",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "WHS Handicaps",
                        description: "The app uses World Handicap System (WHS) handicaps. Players provide their official handicap (0.0 to 54.0).",
                        tip: "Decimal handicaps are supported, e.g., 14.8"
                    ),
                    HelpStep(
                        number: nil,
                        title: "Stroke Allocation",
                        description: "Strokes are allocated based on the hole's stroke index. Lower handicap players receive strokes on harder holes (lower stroke index).",
                        tip: "The app calculates this automatically."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Net Score",
                        description: "Net score = Gross score - Strokes received\n\nThis is the score used to determine skins winners.",
                        tip: "A player with handicap 18 gets 1 stroke on every hole."
                    )
                ]
            )

        // Add more cases for other topics...

        default:
            return HelpContent(
                title: "Help Topic",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Coming Soon",
                        description: "This help topic is being written.",
                        tip: nil
                    )
                ]
            )
        }
    }
}

struct HelpStep: Hashable {
    let number: Int?
    let title: String
    let description: String
    let tip: String?
}
```

### Add Help to Settings

Update `SettingsView.swift`:

```swift
Section("Help & Info") {
    NavigationLink {
        HelpView()
    } label: {
        Label("How to Use the App", systemImage: "questionmark.circle")
    }

    NavigationLink {
        RulesView()
    } label: {
        Label("Game Rules", systemImage: "book.fill")
    }
}
```

---

## Content to include

The help guide should cover:

### Getting Started
- Starting a new game
- Adding players (including handicaps)
- Selecting a course

### During the Round
- Entering scores (gross score explanation)
- Navigating holes with hole selector
- Par 3 closest to pin selection
- Viewing live standings
- Completing holes
- Quitting and resuming

### After the Round
- Viewing final results
- Understanding the summary
- Sharing and exporting results
- Editing past scores

### Understanding Calculations
- How handicaps work (WHS system, stroke allocation)
- Skins game rules (net score, rollovers, hole 18 forfeit)
- Par 3 challenge (eligibility, rollovers, final forfeit)
- Settlements (who pays whom)

### Managing Data
- Editing players (name, handicap)
- Deleting players (restrictions)
- Managing courses
- Deleting games

---

## Alternative: Contextual help tooltips

Add small (?) info buttons throughout the app that show contextual help:

```swift
HStack {
    Text("Gross Score")
    Button {
        showingHelp = true
    } label: {
        Image(systemName: "questionmark.circle")
            .font(.caption)
            .foregroundStyle(.secondary)
    }
}
.popover(isPresented: $showingHelp) {
    Text("Your actual score before handicap strokes are applied.")
        .padding()
        .presentationCompactAdaptation(.popover)
}
```

---

## Recommendation

Implement **both**:
1. **Comprehensive Help View** (this brief) - for learning the app
2. **Contextual tooltips** (optional enhancement) - for quick reminders

---

## Acceptance criteria
- Help view accessible from Settings
- All major features documented
- Clear step-by-step instructions
- Tips and warnings where appropriate
- Easy navigation between topics
- Searchable/browsable content

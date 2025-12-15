//
//  HelpContent.swift
//  usual-rules
//
//  Created by Simon Keane on 14/12/2025.
//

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

        case .addingPlayers:
            return HelpContent(
                title: "Adding Players",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "Go to Settings",
                        description: "Tap the gear icon in the top right corner of the home screen.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Select Players",
                        description: "Tap 'Players' to view your player roster.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 3,
                        title: "Add New Player",
                        description: "Tap the + button to add a new player. Enter their name and handicap (0.0 to 54.0).",
                        tip: "Decimal handicaps are supported, e.g., 14.8"
                    ),
                    HelpStep(
                        number: 4,
                        title: "Save Player",
                        description: "Tap 'Save' to add the player to your roster. They'll now appear when starting a new game.",
                        tip: "Recent players appear first in the player selection screen."
                    )
                ]
            )

        case .selectingCourse:
            return HelpContent(
                title: "Selecting a Course",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Pre-loaded Courses",
                        description: "Greystones Golf Club is included by default with all 18 holes configured.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Adding Custom Courses",
                        description: "Go to Settings → Courses → + to add a new course. Enter course name, location, and configure all 18 holes (par and stroke index).",
                        tip: "You can edit courses later if needed."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Course Selection",
                        description: "When starting a new game, select the course you're playing from the list.",
                        tip: "The course determines par and stroke index for each hole."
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

        case .liveStandings:
            return HelpContent(
                title: "Viewing Live Standings",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Access Standings",
                        description: "While playing, tap the 'Standings' tab at the bottom of the game screen to see current standings.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "What You'll See",
                        description: "The standings show:\n• Total winnings per player (skins + par 3s)\n• Entry fees paid\n• Net payout (winnings - entry fees)\n• Who owes whom",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Live Updates",
                        description: "Standings update automatically as you complete holes. See who's winning in real-time!",
                        tip: "Skins and par 3 pots accumulate as you play."
                    )
                ]
            )

        case .completingHole:
            return HelpContent(
                title: "Completing a Hole",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "Enter All Scores",
                        description: "Make sure all players have gross scores entered for the current hole.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Par 3 Requirements",
                        description: "On par 3 holes, if 2+ players are eligible, you must select exactly one 'Closest to pin' winner before completing.",
                        tip: "The app will show a warning if this is required."
                    ),
                    HelpStep(
                        number: 3,
                        title: "Complete Hole",
                        description: "Tap 'Complete Hole' at the bottom of the screen. The app will advance to the next hole automatically.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 4,
                        title: "Game Completion",
                        description: "After completing hole 18, you'll see the final game summary with all results and settlements.",
                        tip: "You can review and share the results from the summary screen."
                    )
                ]
            )

        case .finalResults:
            return HelpContent(
                title: "Viewing Final Results",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Game Summary",
                        description: "After completing hole 18, the game summary automatically appears showing:\n• All skins won per hole\n• Par 3 winners\n• Total winnings per player\n• Entry fees\n• Net payouts\n• Settlement breakdown",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Reviewing Past Games",
                        description: "From the home screen, tap any completed game to view its summary again.",
                        tip: "You can also export game results as CSV."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Understanding Settlements",
                        description: "The settlement shows who pays whom. Players with negative net payouts owe money to players with positive payouts.",
                        tip: "The app calculates the most efficient settlement (fewest transactions)."
                    )
                ]
            )

        case .sharing:
            return HelpContent(
                title: "Sharing Results",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Export as CSV",
                        description: "From the game summary screen, tap 'Export' to generate a CSV file with all game data.",
                        tip: "The CSV includes scores, winnings, and settlements."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Share Options",
                        description: "Use iOS share sheet to send the CSV via email, Messages, AirDrop, or save to Files.",
                        tip: "CSV files can be opened in Excel, Numbers, or Google Sheets."
                    )
                ]
            )

        case .editingScores:
            return HelpContent(
                title: "Editing Past Scores",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "Access Edit Mode",
                        description: "While in a game, tap 'Edit Scores' in the top right corner of the score screen.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Select a Hole",
                        description: "Choose the hole you want to edit from the list. You can edit any completed hole.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 3,
                        title: "Modify Scores",
                        description: "Change gross scores, hit green status, or closest to pin selection. Tap 'Save' when done.",
                        tip: "Standings will automatically recalculate after saving."
                    ),
                    HelpStep(
                        number: 4,
                        title: "Undo Last Hole",
                        description: "To undo the last completed hole, tap 'Undo' on the current hole screen. This clears all scores for that hole.",
                        tip: "Useful if you made a mistake and need to re-enter scores."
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
                    ),
                    HelpStep(
                        number: nil,
                        title: "Example",
                        description: "Player with handicap 10 gets 1 stroke on holes with stroke index 1-10. On hole 1 (SI 1), if they score 5 gross, their net score is 4.",
                        tip: nil
                    )
                ]
            )

        case .skins:
            return HelpContent(
                title: "Skins & Rollovers",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Winning a Skin",
                        description: "A player wins a skin by having the lowest net score on a hole outright. No ties allowed.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Skin Value",
                        description: "Each hole's base pot = €0.50 × number of players. Example: 4 players = €2.00 per hole.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Rollovers",
                        description: "If two or more players tie for lowest net score, the skin rolls over to the next hole. Rollovers accumulate until someone wins outright.",
                        tip: "Example: Holes 1-2 tied, hole 3 won = winner gets €6.00 (€2 + €2 + €2)."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Hole 18 Forfeit",
                        description: "If hole 18 is tied, all accumulated skins for that hole are forfeited. No money is awarded.",
                        tip: "This prevents games from ending with unresolved rollovers."
                    )
                ]
            )

        case .par3Challenge:
            return HelpContent(
                title: "Par 3 Challenge",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Eligibility",
                        description: "To be eligible for a par 3 pot, a player must:\n• Hit the green in regulation (GIR)\n• Score par or better",
                        tip: "Both conditions must be met."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Winning",
                        description: "If only one player is eligible, they win. If multiple players are eligible, closest to pin wins.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Pot Value",
                        description: "Base pot per par 3 = €1.00 × (number of players - 1). The winner doesn't contribute to their own pot.",
                        tip: "Example: 4 players = €3.00 pot (€1 × 3)."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Rollovers",
                        description: "If no players are eligible, the pot rolls to the next par 3. Rollovers accumulate until won.",
                        tip: "Final par 3 rollover is forfeited if unclaimed."
                    )
                ]
            )

        case .settlements:
            return HelpContent(
                title: "Settlements",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "Net Payout",
                        description: "Net payout = Total winnings - Entry fees\n\nEntry fees:\n• Skins: €0.50 × 18 holes\n• Par 3s: €1.00 × number of par 3 holes",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Who Pays Whom",
                        description: "Players with negative net payouts owe money. Players with positive net payouts receive money.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Efficient Settlement",
                        description: "The app calculates the most efficient settlement (fewest transactions). Example: If Player A owes €10 and Player B owes €5, and Player C wins €15, Player A pays €10 to C and Player B pays €5 to C.",
                        tip: "This minimizes the number of payments needed."
                    )
                ]
            )

        case .playerManagement:
            return HelpContent(
                title: "Player Management",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "View Players",
                        description: "Go to Settings → Players to see all players in your roster.",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Edit Player",
                        description: "Tap a player to edit their name or handicap. Changes take effect immediately.",
                        tip: "You can't edit players who have participated in games (data integrity)."
                    ),
                    HelpStep(
                        number: 3,
                        title: "Delete Player",
                        description: "Swipe left on a player row and tap 'Delete'. You can only delete players who have never played a game.",
                        tip: "This prevents data loss for historical games."
                    ),
                    HelpStep(
                        number: 4,
                        title: "Guest Players",
                        description: "Mark players as 'Guest' if they're not regular players. Guest players don't appear in player stats.",
                        tip: "Useful for one-time players or visitors."
                    )
                ]
            )

        case .courseManagement:
            return HelpContent(
                title: "Course Management",
                steps: [
                    HelpStep(
                        number: nil,
                        title: "View Courses",
                        description: "Go to Settings → Courses to see all available courses.",
                        tip: nil
                    ),
                    HelpStep(
                        number: nil,
                        title: "Add Course",
                        description: "Tap + to add a new course. Enter name, location, and configure all 18 holes (par and stroke index).",
                        tip: "Stroke index determines handicap stroke allocation."
                    ),
                    HelpStep(
                        number: nil,
                        title: "Edit Course",
                        description: "Tap a course to edit hole details. Changes affect future games only, not past games.",
                        tip: nil
                    )
                ]
            )

        case .deletingGames:
            return HelpContent(
                title: "Deleting Games",
                steps: [
                    HelpStep(
                        number: 1,
                        title: "Access Game List",
                        description: "From the home screen, you'll see all your games (in progress and completed).",
                        tip: nil
                    ),
                    HelpStep(
                        number: 2,
                        title: "Swipe to Delete",
                        description: "Swipe left on a completed game and tap 'Delete'.",
                        tip: "You can delete completed games, but not in-progress games (abandon them instead)."
                    ),
                    HelpStep(
                        number: 3,
                        title: "Confirm Deletion",
                        description: "Confirm the deletion. This permanently removes the game and all its scores.",
                        tip: "This action cannot be undone."
                    ),
                    HelpStep(
                        number: 4,
                        title: "Player Stats Update",
                        description: "After deletion, player statistics are automatically recalculated to remove the deleted game's impact.",
                        tip: "If you delete a player's last game, their stats reset to zero."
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


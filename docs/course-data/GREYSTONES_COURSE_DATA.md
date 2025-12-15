# Greystones Golf Club - Course Data

## Course Information
- **Name**: Greystones Golf Club
- **Location**: Co. Wicklow, Ireland
- **Total Holes**: 18
- **Par 3 Holes**: 5 (Holes 1, 5, 11, 14, 16)

## Full Scorecard (Men's Blue/Green Tees)

| Hole | Name | Blue (m) | Green (m) | Par | Stroke Index |
|------|------|----------|-----------|-----|--------------|
| 1 | Pigs Hollow | 160 | 150 | 3 | 13 |
| 2 | Crowe Abbey | 391 | 382 | 4 | 5 |
| 3 | Sugar Loaf | 364 | 355 | 4 | 1 |
| 4 | Garden | 329 | 322 | 4 | 11 |
| 5 | La Touche | 113 | 107 | 3 | 17 |
| 6 | Campbells | 336 | 325 | 4 | 3 |
| 7 | View Rock | 279 | 276 | 4 | 9 |
| 8 | Burnaby | 333 | 324 | 4 | 15 |
| 9 | The Bell | 406 | 400 | 5 | 7 |
| 10 | Ridge | 405 | 399 | 4 | 2 |
| 11 | Oozler | 161 | 151 | 3 | 16 |
| 12 | Spinney | 300 | 293 | 4 | 8 |
| 13 | Narrows | 308 | 297 | 4 | 10 |
| 14 | Dolly | 132 | 122 | 3 | 18 |
| 15 | Mill | 474 | 468 | 5 | 6 |
| 16 | Rookery | 139 | 134 | 3 | 14 |
| 17 | Big Tree | 350 | 349 | 4 | 4 |
| 18 | Farm | 335 | 330 | 4 | 12 |

**Total Yardage**: 5,315m (Blue) / 5,184m (Green)  
**Course Par**: 69

## Par 3 Holes Summary
The course has **5 par 3 holes**:
1. **Hole 1** - Pigs Hollow (Stroke Index 13)
2. **Hole 5** - La Touche (Stroke Index 17)
3. **Hole 11** - Oozler (Stroke Index 16)
4. **Hole 14** - Dolly (Stroke Index 18)
5. **Hole 16** - Rookery (Stroke Index 14)

## Game Entry Fees (4 Players)
Based on Greystones Golf Club:
- **Skins**: €0.50 × 18 holes × 4 players = €36.00 total pot (€9.00 per player)
- **Par 3s**: €1.00 × 5 par 3 holes × 4 players = €20.00 total pot (€5.00 per player)
- **Total entry per player**: €14.00

## SwiftData Model Implementation

```swift
// Greystones Golf Club preset course
static let greystonesGolfClub = Course(
    name: "Greystones Golf Club",
    location: "Co. Wicklow, Ireland",
    holes: [
        Hole(number: 1, name: "Pigs Hollow", par: 3, strokeIndex: 13, yardage: 150),
        Hole(number: 2, name: "Crowe Abbey", par: 4, strokeIndex: 5, yardage: 382),
        Hole(number: 3, name: "Sugar Loaf", par: 4, strokeIndex: 1, yardage: 355),
        Hole(number: 4, name: "Garden", par: 4, strokeIndex: 11, yardage: 322),
        Hole(number: 5, name: "La Touche", par: 3, strokeIndex: 17, yardage: 107),
        Hole(number: 6, name: "Campbells", par: 4, strokeIndex: 3, yardage: 325),
        Hole(number: 7, name: "View Rock", par: 4, strokeIndex: 9, yardage: 276),
        Hole(number: 8, name: "Burnaby", par: 4, strokeIndex: 15, yardage: 324),
        Hole(number: 9, name: "The Bell", par: 5, strokeIndex: 7, yardage: 400),
        Hole(number: 10, name: "Ridge", par: 4, strokeIndex: 2, yardage: 399),
        Hole(number: 11, name: "Oozler", par: 3, strokeIndex: 16, yardage: 151),
        Hole(number: 12, name: "Spinney", par: 4, strokeIndex: 8, yardage: 293),
        Hole(number: 13, name: "Narrows", par: 4, strokeIndex: 10, yardage: 297),
        Hole(number: 14, name: "Dolly", par: 3, strokeIndex: 18, yardage: 122),
        Hole(number: 15, name: "Mill", par: 5, strokeIndex: 6, yardage: 468),
        Hole(number: 16, name: "Rookery", par: 3, strokeIndex: 14, yardage: 134),
        Hole(number: 17, name: "Big Tree", par: 4, strokeIndex: 4, yardage: 349),
        Hole(number: 18, name: "Farm", par: 4, strokeIndex: 12, yardage: 330)
    ]
)
```

## Stroke Index Priority (Hardest to Easiest)
1. Hole 3 - Sugar Loaf (Par 4)
2. Hole 10 - Ridge (Par 4)
3. Hole 6 - Campbells (Par 4)
4. Hole 17 - Big Tree (Par 4)
5. Hole 2 - Crowe Abbey (Par 4)
6. Hole 15 - Mill (Par 5)
7. Hole 9 - The Bell (Par 5)
8. Hole 12 - Spinney (Par 4)
9. Hole 7 - View Rock (Par 4)
10. Hole 13 - Narrows (Par 4)
11. Hole 4 - Garden (Par 4)
12. Hole 18 - Farm (Par 4)
13. Hole 1 - Pigs Hollow (Par 3)
14. Hole 16 - Rookery (Par 3)
15. Hole 8 - Burnaby (Par 4)
16. Hole 11 - Oozler (Par 3)
17. Hole 5 - La Touche (Par 3)
18. Hole 14 - Dolly (Par 3)

## Notes
- Using Green tees yardage for standard play (5,184m)
- Course par is 69 (not the standard 72)
- All 5 par 3 holes are eligible for the Par 3 Challenge

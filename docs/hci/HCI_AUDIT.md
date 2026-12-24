# HCI audit

Heuristic review of the baseline by reading the code and running the app. No users took part. Severity: 0 none, 4 blocks the task or misleads.

| # | Screen | Observed issue (evidence) | Principle | Sev | Proposal and expected benefit |
|---|---|---|---|---|---|
| 1 | Inventory | Pantry held only in memory, lost on restart (`InventoryBloc`) | Recognition over recall, user control | 4 | Save it; no re-entry |
| 2 | Recipe cards | Every card says "30 min" (`recipe_card_widget.dart`) | Match with the real world | 4 | Real time; choices can be trusted |
| 3 | Favourites | A failed save replaced the card with an empty "Recipe" | Error recovery | 4 | Revert and say so |
| 4 | Loading | Progress steps never advance, no cancel, no timeout, raw exception on failure | Visibility of status, user control | 3 | Honest wait with cancel |
| 5 | Results | No empty state; over-time and unmatched recipes listed as cookable; no reason per card | Visibility, error prevention | 3 | Filter and show "You have 4 of 9" |
| 6 | Search | Heart does nothing; no time filter; prominent search icon does nothing | Affordance, efficiency | 3 | Remove dead controls, add time chips |
| 7 | Inventory | 4 of 15 categories shown; 86x23 px Add/Delete; no undo | Fitts, error prevention | 3 | Whole tile toggles, all categories, undo |
| 8 | Bottom bar | Centre button has no label and pulses forever; 10 px grey labels | Recognition, contrast | 3 | Labelled "Cook", larger text |
| 9 | Colours | White on `#FF4C5A` 3.26:1; grey body text 2.68:1 | WCAG 1.4.3 | 3 | Darker red for text and buttons |
| 10 | Cook sheet | "Generate Recipe" though it only matches; 23-stop slider; disabled button unexplained | Match, Hick | 2 | "Find recipes", preset chips, explanation |
| 11 | Details | "0" calories, "90m", off-brand colours, steps cannot be marked | Consistency, memory load | 2 | Hide unknowns, checkable steps |
| 12 | Onboarding | English only, "thousands of recipes", images need network | Match, honesty | 2 | Localised, accurate, offline |
| 13 | Login | "Forgot password" does nothing; guest "Sign Up" opens Login | Consistency | 2 | Remove dead link, correct label |
| 14 | Whole app | No `Semantics` or semantic labels, 1 tooltip | WCAG 4.1.2 | 3 | Label controls |
| 15 | Recipe editor, My recipes, email verification | English only and unreadable in dark mode | Consistency, WCAG 1.4.3 | 3 | Translate, use theme colours |
| 16 | Recipe editor | Back discards everything without asking | Error prevention | 3 | Confirm first |
| 17 | Chef page | Blue "verified" badge on every chef | Match with the real world | 2 | Remove |
| 18 | All chefs | Names cut off, 8 px label, unnamed arrows | Recognition, WCAG 4.1.2 | 2 | Grid, larger text, names |
| 19 | Account screens | Raw exceptions shown | Error recovery | 3 | Plain message and retry |

## Hypotheses that need user testing

- Users understand "Cook" as "find recipes from my kitchen".
- One grid with two tabs is faster than two stacked lists.
- Time chips are enough without a slider.
- Guests want to save recipes without an account.

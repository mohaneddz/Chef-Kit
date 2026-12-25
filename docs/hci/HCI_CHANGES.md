# Changes

All are implemented. None is validated with users yet.

| Before | Problem | Principle | After | Expected benefit |
|---|---|---|---|---|
| Pantry lost on restart | Rework | Recall, control | Saved on the device | No re-entry |
| "30 min" on every card | False information | Real world match | Real duration | Trustworthy choices |
| Failed favourite broke the card | Data looks corrupted | Error recovery | Reverts with a message | User knows what happened |
| Fake progress, no exit | Feels stuck | Status, control | Spinner, slow notice, Cancel | Can leave |
| Unfiltered results | Irrelevant matches | Error prevention | Time limit enforced, match count, empty state | Faster decision |
| Dead heart and icon | False affordance | Affordance | Removed or working | No wasted taps |
| No time filter | Cannot find quick meals | Efficiency | Time chips | One tap |
| Small Add/Delete buttons | Hard to hit, no undo | Fitts, error prevention | Tile toggle, undo | Fewer mistakes |
| Unlabelled centre button | Unknown function | Recognition | "Cook" label | Discoverable |
| Low contrast | Hard to read | WCAG 1.4.3 | `#CE2C3D` (5.2:1), darker grey | Readable |
| "Generate Recipe" | Overpromises | Real world match | "What can I cook?" | Correct expectation |
| Plain step list | Lose your place | Memory load | Tap to tick steps | Easier cooking |
| English onboarding with web images | Excludes, breaks offline | Consistency | Three languages, icons | Works offline |
| Blank screen with server down | Nothing to do | Error recovery | Bundled recipes and a notice | App stays usable |
| Grey placeholder, no recipe photos in the data | Recipes hard to tell apart | Recognition over recall | Stock photo by dish type, ingredient pictures offline | Faster scanning. The photos illustrate the category, not the exact dish |

## Second pass: account, chefs, recipe editing and scanner

| Before | Problem | Principle | After | Expected benefit |
|---|---|---|---|---|
| Recipe editor in English, unreadable in dark mode | Chefs cannot use it in their language | Consistency, WCAG 1.4.3 | Translated, follows the theme | Usable in all three languages |
| Leaving the editor lost everything silently | Lost work | Error prevention | Asks before discarding changes | Fewer accidents |
| Raw exceptions shown to users | Nobody can act on them | Error recovery | Plain message and a retry | Users know what to do |
| "Verified" badge on every chef | Untrue | Match with the real world | Removed | Trust |
| Chefs in a sideways strip, unnamed page arrows | Names cut off, hard to browse | Recognition | Grid with named page buttons | Easier browsing |
| Saved recipes sorted by an endless looping carousel | No end for a screen reader, half-hidden cards | Consistency, WCAG 4.1.2 | Same category chips as the inventory | One way to filter |
| Steps only usable by scrolling and tapping | Hands are busy or dirty while cooking | Flexibility, accessibility | Hands-free mode: read aloud, voice commands, large buttons | Cook without touching the phone |
| Guest profile and member profile built differently | Settings in different places | Consistency | Same layout | One place to look |
| Signed-out My recipes was a dead end | No way forward | User control | Sign in button | Task continues |
| Ingredients typed one by one | Effort | Recognition over recall | Optional fridge scanner, see `ar/HCI_JUSTIFICATION.md` | Fewer steps, to be measured |

Pictures of the result are in `evidence/screens`.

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
| Low contrast | Hard to read | WCAG 1.4.3 | Darker grey; darker red in High contrast only (the brand red stays at 3.3:1) | Readable |
| "Generate Recipe" | Overpromises | Real world match | "What can I cook?" | Correct expectation |
| Plain step list | Lose your place | Memory load | Tap to tick steps | Easier cooking |
| English onboarding with web images | Excludes, breaks offline | Consistency | Three languages, icons | Works offline |
| Blank screen with server down | Nothing to do | Error recovery | Bundled recipes and a notice | App stays usable |
| Grey placeholder, no recipe photos in the data | Recipes hard to tell apart | Recognition over recall | Bundled photo of the dish, else its ingredient pictures | Recipes are told apart without showing a photo of a different dish |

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

## Third pass: carried over from the team's website evaluation

Source: the team's summary "ChefKit: problems and changes". Five people tried four tasks on the original **website** and completed 11 of 20; an AI-assisted heuristic evaluation listed 48 problems. These results are about the website, not this app. Nothing below is validated with users.

| Website problem | In the app now |
|---|---|
| Finished timer gave no alert | Step timers with vibration, a spoken alert and an optional slow flash |
| Screen hard to use with dirty hands | Hands-free cooking with voice commands |
| Missing ingredients not named, no swaps | Owned and missing marked, "Or use" suggestions, shopping list |
| Text contrast, one screen for everyone | "Make it yours": text size, high contrast, less movement, timer flash |
| Typing what you have | Say it: ingredients are added by voice |

Added afterwards:

| Website problem or feature | In the app now |
|---|---|
| Wrong diet labels | "Foods to avoid": dishes that name them are hidden. Name matching only, not an allergy check |
| Difficulty not shown | Easy, medium or takes care on cards and recipe pages, estimated from the recipe's length |
| One screen does not suit everyone | Simple layout; beginner sees cooking words explained, expert does not |
| Screen hard to use with dirty hands | A hand passed over the front camera moves to the next step |
| Stuck in the middle of a recipe | "Ask ChefKit" from cooking mode, typed or spoken, answered by Groq through the ChefKit server with no key to set up |
| Food spoiling | "Use soon" marks, ranking those recipes first |

**Not tried on a phone:** wave control, the companion and voice. The cooking word list is short, especially in French and Arabic.

Ingredient swaps are general kitchen substitutions written by the developers' AI assistant. They have not been checked by a cook and are not diet or allergy advice.


## Fourth pass: warmth and movement

The earlier screens were readable but plain. The look now follows the team's website.

| Change | Principle |
|---|---|
| Cream background, coral to orange buttons, accent word in headings | Aesthetic design and one identity across app and website |
| Ingredient pictures in the hero banner, onboarding and bowl | Recognition rather than recall |
| Difficulty as a coloured badge that keeps its word | Colour supports the text and never replaces it |
| Picture grows when an ingredient is added | Immediate feedback |

Movement stops after about five seconds and is off with the "Less movement" setting or the system's reduced motion setting (WCAG 2.2.2, 2.3.3). Whether users prefer this look has not been tested. The movement is covered by widget tests and was seen running on a software-rendered emulator, not on a physical phone, so its smoothness has not been judged.

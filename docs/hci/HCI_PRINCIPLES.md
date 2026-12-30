# HCI principles and their evidence

Each row names the principle, where the app applies it, and what shows it. Nothing here has been tested with users: that work is the team's user research and evaluation.

Paths are under `lib/views/` unless they start with `lib/` or `test/`. Pictures are in `evidence/screens`, drawn by `test/helpers/render_screens.dart` from the real app code with sample data. A test named in quotes runs with `flutter test`.

## Nielsen's heuristics

| Principle | Where | Evidence |
|---|---|---|
| 1. Visibility of system status | `screens/recipe/recipe_loading_page.dart` says when a search is slow and can be cancelled; `widgets/offline_notice.dart` says when saved recipes are shown | `test/fridge_scanner` "names each failure"; `test/discovery` "shows loading indicator when loading" |
| 2. Match with the real world | Real cooking times on cards; "What can I cook?" for a matching feature; scanner says "Not sure, please check" instead of percentages | `discovery_light.png`, `scannerReview_light.png` |
| 3. User control and freedom | Undo after adding or removing an ingredient (`screens/inventory/inventory_page.dart`, `shopping_list_page.dart`); Cancel on a running search; Back leaves the scan review first | "tapping a tile adds or removes, with undo", "back leaves the review before the scanner" |
| 4. Consistency and standards | One theme for both modes (`lib/common/constants.dart`); Outfit and Tajawal as on the team's website; same layout for guest and member profile | `profile_light.png`; "every text style falls back to Tajawal for Arabic" |
| 5. Error prevention | Asks before discarding an edited recipe (`screens/recipe/add_edit_recipe_page.dart`); unsure scan results start unticked; time limit enforced on results | "rankByPantry honours the time limit and puts best matches first", "sample photo to kitchen, unsure items left out" |
| 6. Recognition rather than recall | Ingredient pictures, dish photos, labelled "Cook" button, scanner labels on the photo, saved pantry (`lib/common/pantry_store.dart`) | `inventory_light.png`, `scannerDone_light.png`; "saves the pantry so it survives a restart" |
| 7. Flexibility and efficiency | A stepped time slider, add by voice, hands-free cooking, hand-wave control, simple layout, expert mode | "reads each step and moves on by voice", "picks every ingredient out of a spoken sentence" |
| 8. Aesthetic and minimalist design | Unknown values are hidden; dead buttons removed; one accent word per heading | `recipeDetails_light.png`; `HCI_AUDIT.md` rows 6 and 11 |
| 9. Recovering from errors | Failed favourite reverts with a message; scanner failures each have a message and keep the photo | "ToggleFavorite reverts state on failure", "a failure keeps the photo so it can be retried" |
| 10. Help and documentation | Cooking words explained for beginners, ingredient swaps, "Ask ChefKit" | "explains the cooking words in a step", "offers a stand-in for the right ingredient" |

## Gestalt, hierarchy and information architecture

| Principle | Where | Evidence |
|---|---|---|
| Proximity and common region | Time, preparation, cooking, level, servings and calories are boxes in one block on a recipe | `recipeDetails_light.png` |
| Similarity | Every ingredient is the same tile; owned ones share a green border and a tick | `inventory_light.png` |
| Figure and ground | White cards on cream, with shadow | `discovery_light.png` |
| Visual hierarchy | Heading, then supporting line, then one filled button | `onboarding_light.png`, `login_light.png` |
| Information architecture | Five labelled destinations, the main task in the centre | `layout/custom_bottom_navbar.dart` |

## Motor and cognitive laws

| Principle | Where | Evidence |
|---|---|---|
| Fitts's law | The whole ingredient tile is the toggle; buttons are at least 48 by 48 dp; "Cook" is large and central | "the whole tile adds the ingredient"; the tap target guideline on every screen |
| Hick's law | A slider over seven useful times replaces 23 ten minute stops | `HCI_AUDIT.md` row 10, `evidence/before`, `evidence/after/04_cook_sheet.png` |
| Cognitive load | One step at a time when cooking; steps can be ticked off | `cooking_light.png` |

## Feedback and affordance

| Principle | Where | Evidence |
|---|---|---|
| Immediate feedback | Ingredient picture grows when added; food moves into the bowl | "an added ingredient bounces past its size and back" |
| Affordance and signifiers | Add and tick icons on tiles; filled, outlined and text buttons keep their meaning | `inventory_light.png` |
| Motion that does not get in the way | Stops after about five seconds; off with "Less movement" or the phone's setting | "floating food bobs, then comes to rest", "Less movement holds everything still" |

## Accessibility

`test/accessibility/screens_test.dart` opens every screen in English (light, dark) and Arabic (light, dark, and twice the text size). It checks text contrast, tap targets of 48 dp, a spoken label on every tappable control, and no overflow. `ACCESSIBILITY.md` says what these checks miss.

Contrast ratios, computed from the colours in `lib/common/constants.dart` (WCAG 1.4.3 asks 4.5, or 3 for large text):

| Text | Ratio |
|---|---|
| Muted text on cream, on white | 6.02, 6.22 |
| Red text and buttons on white, on cream | 5.18, 5.02 |
| White on the button gradient, at its two ends | 4.66, 4.53 |
| "In my kitchen" green on white | 6.25 |
| Heading accent, lightest end, on cream (large text) | 4.39 |
| Dark theme muted text on background, on card | 7.88, 6.45 |
| Dark theme red text on background, on card | 6.79, 5.56 |

The baseline's white on `#FF4C5A` was 3.26.

## On a device

On 26 December 2026 the debug build was driven on a headless Android 16 emulator with the server unreachable, reading Android's accessibility tree on each screen. Pictures are in `evidence/device`.

| Flow | Pictures |
|---|---|
| Onboarding, sign up, continue as guest | `01` to `03` |
| Search, a recipe with its bundled photo, hands-free cooking | `04` to `08` |
| Kitchen, bowl, "What can I cook?", empty result | `09` to `12` |
| Scanner: camera refused, then the sample photo | `13` to `15` |
| Guest profile, Arabic profile, settings, discovery and kitchen | `16` to `20` |

Every control the app exposed had a name. One kind was under 48 dp: the food labels on the scanner photo are 26 dp tall. Tapping one only scrolls to its row, which has full size controls, and 26 dp meets the 24 pixel minimum of WCAG 2.5.8 (the last row also measured short because the bottom bar covered part of it).

Dark mode and the largest text were not reached: the emulator crashed. They are covered by the tests only.

## Optional fridge scanner

See `ar/HCI_JUSTIFICATION.md`. Gemini's accuracy has not been measured and the camera has not been tried on a phone.

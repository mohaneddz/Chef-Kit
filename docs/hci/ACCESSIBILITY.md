# Accessibility

## Automated checks

`flutter test test/accessibility` opens 17 screens, plus the signed-out version of 3 of them, with sample data. Each is checked three ways:

| Check | Rule |
|---|---|
| Light theme and dark theme | Text contrast (WCAG 1.4.3, 4.5:1, or 3:1 for large text; text in or on the brand red and orange is not held to it), targets of at least 48 dp, a spoken label on every tappable control |
| Arabic, light and dark | Targets and labels as above, and text contrast sampled at the phone's resolution (`test/helpers/phone_contrast.dart`) |
| Arabic at 200% text | No layout overflow |

First run, 24 December 2026: 20 passed and 40 failed. Some of those failures came from the test setup, not the app. After the fixes: 60 passed.

Arabic contrast was added on 26 December 2026 with the Tajawal typeface. Flutter's own check samples one pixel per logical point, where thin Arabic strokes are mostly antialiasing, so the Arabic screens are sampled at phone resolution with the same colour rule. Tajawal Regular was left out, so Arabic body text is drawn in Medium.

These checks only see the part of each screen that is visible when it opens. They do not cover dialogs, reading order, or how clear a spoken label is. Passing them is not WCAG conformance, and no level is claimed.

## Hands-free cooking

For people who cannot use their hands while cooking, or find small text hard to read. Open a recipe, then "Cook hands-free".

- One step at a time in large text, read aloud in the step's language.
- "Next", "back", "repeat" and "stop" by voice in English, French and Arabic, including common Algerian words.
- The microphone is off until the user turns it on, and closes while the app is speaking so it does not hear itself.
- Two large buttons do the same without voice.
- When a screen reader is on, the app does not read aloud over it.
- On Android the screen stays on.

Speech recognition is the phone's own service and may send audio to its provider. **Not yet tried on a phone**: recognition accuracy, Arabic voices and kitchen noise are unknown.

## Make it yours

Profile, "Make it yours": three text sizes on top of the phone's own, high contrast, less movement, and a flash when a timer ends (once a second, below the three-flash limit of WCAG 2.3.1). Choices stay on the phone. It also has a simple layout, hand-wave control while cooking (frames are read on the phone and none is saved), and an expert mode. Ingredients can also be added by voice from the inventory.

## Problems found and fixed

| Screen | Problem | Fix |
|---|---|---|
| Email verification | English only, text contrast 2.3 to 3.2:1 | Translated, theme colours |
| Personal info, My recipes, recipe editor | White boxes or invisible text in dark mode | Colours follow the theme |
| My recipes, recipe editor, personal info | Icon buttons without a name, under 48 dp | Named, for example "Delete Couscous" |
| Sign in and sign up | 21 dp high links, unnamed password button | 48 dp, "Show password" |
| All chefs | Cards without a label, 8 px text, names cut off | One label per card, larger text, grid that grows |
| Header | Notification bell without a name, wrong side in Arabic | Named, follows the reading direction |
| Forms | Labels cut off, two columns too narrow at large text | Outlined fields, one column when text is enlarged |
| Text buttons | Red on white at 3.3:1 | Kept at the brand red `#FF4C5A` to match the identity; High contrast darkens it to `#9B1526` |

Earlier work: labels on ingredient tiles, favourite buttons and recipe steps, grids that grow with the text size, no information given by colour alone in the scanner.

## Not verified

- TalkBack on a phone. Control names were read from the accessibility tree on an emulator (`HCI_PRINCIPLES.md`), which is not the same as listening to them.
- Arabic, dark mode and large text on a phone. Arabic in light mode was seen on an emulator (`evidence/device`). The pictures in `evidence/screens` are drawn by a test from the real app code.
- Accessibility Scanner or any other tool on a phone.
- People with disabilities. This needs participants.

## Known limits

- Food labels on the scanner photo are 26 dp tall. The list under the photo does the same with full size controls.
- Navigation bar labels stop growing at 1.3 times the normal size, so that five fit.
- Recipe tags and some ingredient names stay in English in French and Arabic.

## Waiting for feedback

Findings from the accessibility evaluation will be added here before further changes.

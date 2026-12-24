# Accessibility

## Automated checks

`flutter test test/accessibility` opens 17 screens, plus the signed-out version of 3 of them, with sample data. Each is checked three ways:

| Check | Rule |
|---|---|
| Light theme and dark theme | Text contrast (WCAG 1.4.3, 4.5:1, or 3:1 for large text), targets of at least 48 dp, a spoken label on every tappable control |
| Arabic at 200% text | No layout overflow |

First run, 24 December 2026: 20 passed and 40 failed. Some of those failures came from the test setup, not the app. After the fixes: 60 passed.

These checks only see the part of each screen that is visible when it opens. They do not cover dialogs, reading order, or how clear a spoken label is. Passing them is not WCAG conformance, and no level is claimed.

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
| Text buttons | Red on white at 3.3:1 | `#CE2C3D`, 5.2:1 |

Earlier work: labels on ingredient tiles, favourite buttons and recipe steps, grids that grow with the text size, no information given by colour alone in the scanner.

## Not verified

- TalkBack on a phone.
- Arabic, dark mode and large text on a phone. The pictures in `evidence/screens` are drawn by a test from the real app code, not photographed on a device.
- Accessibility Scanner or any other tool on a phone.
- People with disabilities. This needs participants.

## Known limits

- Navigation bar labels stop growing at 1.3 times the normal size, so that five fit.
- Recipe tags and some ingredient names stay in English in French and Arabic.

## Waiting for feedback

Findings from the accessibility evaluation will be added here before further changes.

# Fridge scanner: HCI justification

Adding a full fridge by hand means searching for each item. The scanner is an optional shortcut. Every benefit below is a **design expectation** until the user test in `EVALUATION_PROTOCOL.md` is run.

| Principle | How the scanner applies it |
|---|---|
| Recognition over recall (Nielsen 6) | Labels sit on the photo next to the food. The user recognises items instead of remembering their names |
| User control (3) | Untick, rename, add or leave at any point. Nothing is saved before confirming. Back from the review asks for a new photo, it does not close the scanner |
| Error prevention (5) | Uncertain items start unticked. Owned items cannot be added twice |
| Visibility of status (1) | Separate states for camera, searching, review, done and failure. The wait is described ("up to half a minute") without a fake progress bar |
| Error recovery (9) | Network, time limit, busy service, refused key and empty photo each have their own message and next step |
| Match with the real world (2) | "Recognised" and "Not sure, please check" instead of percentages |
| Flexibility (7) | Camera, photo library, sample photo, or the unchanged manual inventory |
| Trust and privacy | The app asks before the first photo is sent, and says who receives it |

## Accessibility

- State is shown by colour, icon, line style and words together.
- Everything on the photo is also in the list below it, so the photo is not needed to finish the task.
- The camera is never required.
- English, French and Arabic, right to left, light and dark, large text.

## Expected effort, not measured

For 8 items by hand: open the search, type a few letters, tap the item and clear, 8 times, so roughly 50 actions. With the scanner: open, take the photo, correct what is wrong, confirm, so roughly 5 to 10. These are counts made by walking through the screens, not user data.

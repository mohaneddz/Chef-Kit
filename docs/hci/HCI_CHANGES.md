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

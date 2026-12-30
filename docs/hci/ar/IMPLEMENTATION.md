# Fridge scanner: implementation

## What it is

The user takes or picks one photo. A vision model returns food names with 2D boxes, and the app draws tappable labels over the photo. It is augmented photo review, not tracked AR: there is no ARCore or ARKit, and no live detection.

## Flow

1. Inventory, Scan. Camera, photo library, or a sample photo.
2. First real scan only: the app says the photo goes to Google Gemini and asks for agreement.
3. Review. Items the model is certain about are ticked. Uncertain ones are amber, dashed and unticked. Owned ones are marked.
4. The user unticks, renames, or adds missed items. Nothing is saved before "Add to my kitchen".
5. Then "What can I cook?".

## Files

| File | Role |
|---|---|
| `lib/domain/fridge_scanner/fridge_vision_service.dart` | Gemini request, photo downsizing, sample photo |
| `lib/domain/fridge_scanner/ingredient_normalizer.dart` | Matches model names to the app's ingredients, groups repeats, marks owned items |
| `lib/domain/fridge_scanner/fridge_scanner_config.dart` | API key and photo agreement |
| `lib/blocs/fridge_scanner/` | Scan states |
| `lib/views/screens/inventory/fridge_scanner_page.dart` | Camera, consent, key and errors |
| `lib/views/widgets/inventory/fridge_scan_review.dart`, `fridge_spatial_overlay.dart`, `fridge_camera_view.dart` | Review list, labels on the photo, viewfinder |

## Decisions

- **Model:** `gemini-3.8-flash`, then `gemini-3.5-flash-lite` if the first is busy or retired. The benchmarks in `BENCHMARKS.md` show the on-device models miss far more, so they are the offline option. It named Gemini 2.5 Flash, which has since been retired.
- **No percentages.** The model answers certain or not certain. "87%" would suggest a precision nobody has measured.
- **Labels avoid each other** and stay off the food when there is room, with a line to the item.

## Privacy

- The photo is downsized to 1280 px and sent only after the user agrees.
- On the free plan Google may use it to improve its products. The app says so.
- The key is sent in a header, never in the address, and no key is in the repository. A key typed in the app is stored unencrypted on the phone.

## Setup

Create a free key at aistudio.google.com and enter it with the key button in the scanner, or build with `--dart-define=GEMINI_API_KEY=...`. A key built into an APK can be extracted, so do not share that APK.

## Checked

- Automated tests in `test/fridge_scanner` cover name matching, model replies, errors, permission, consent and the review flow.
- The screens pass the checks in `../ACCESSIBILITY.md`.
- **Not done:** a scan with a real key, the camera on a phone, iOS.

`screenshots/` shows the sample photo, whose labels were placed by hand. It is not a model result.

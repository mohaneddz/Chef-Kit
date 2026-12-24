# Implementation — Smart Fridge Scanner

Branch: `hci/fridge-scanner` (git worktree at `Chef-Kit-fridge-scanner`, branched from `main`, so it does not touch the `hci/ui-ux` work).

## What it actually is (honest capability statement)

**Capture-then-review object detection with 2D spatial overlays.** It is *not* world-anchored AR (no ARCore/ARKit, no tracking, no live video detection). The user takes or imports one photo; a vision model returns labelled 2D boxes; the app draws them over the still photo. "AR-style" refers only to the overlaid, tappable boxes and labels. It is not image classification either: each detection carries a box.

## Decision (from `BENCHMARKS.md`)

Local pretrained detectors failed on real fridges (best F1 0.32 for the lightweight ones; Grounding DINO 0.45 but 690 MB / 7 s CPU). A multimodal VLM with box output (Gemini 2.5 Flash) is the primary engine, behind an interface so an on-device model can be swapped in.

> Gemini was **not benchmarked** here (no API key available in this session). It was chosen from the research and from the local benchmarks showing that semantic/packaging understanding is what the small detectors lack. Its real accuracy is unmeasured and must be measured (see `LIMITATIONS.md`).

## Architecture

| File | Role |
|---|---|
| `lib/domain/fridge_scanner/detected_ingredient.dart` | `NormalizedBoundingBox`, `RawIngredientDetection`, `DetectedIngredient`, `FridgeScanResult` |
| `lib/domain/fridge_scanner/ingredient_normalizer.dart` | label → ChefKit catalog (exact, alias dictionary, whole-word, fuzzy ≥0.78), grouping of multiple instances, duplicate-vs-inventory flagging |
| `lib/domain/fridge_scanner/fridge_vision_service.dart` | `FridgeVisionService` interface; `GeminiFridgeVisionService` (REST, JSON `box_2d` 0–1000); `DemoFridgeVisionService` (offline sample) |
| `lib/domain/fridge_scanner/fridge_scanner_config.dart` | API key lookup: `--dart-define`, `.env`, then user-entered (SharedPreferences) |
| `lib/blocs/fridge_scanner/*` | `FridgeScannerCubit` state machine: permission → camera → analyzing → reviewing → confirmed / error |
| `lib/views/screens/inventory/fridge_scanner_page.dart` | camera, gallery, all states, editable list |
| `lib/views/widgets/inventory/fridge_spatial_overlay.dart` | box/pill painter aligned to the letterboxed image |

Integration: a "Scan" button next to the Inventory search bar (`inventory_page.dart`); confirmed items go through the existing `AddIngredientEvent`; "Discover Recipes" reuses the existing `RecipeGenerationModal` → `RecipeLoadingPage`. `InventoryBloc.AddIngredientEvent` now ignores duplicates (small guard).

## Requirement mapping

- Permissions/preview: `permission_handler` + `camera`; Android `CAMERA`, iOS `NSCameraUsageDescription`.
- Captured-image recognition (no live detection, by design: stability over spectacle).
- Normalization + duplicates: normalizer; "Already in inventory" rows are locked and never re-added.
- Uncertain predictions: confidence < 0.65 or unmatched ⇒ dashed amber box, **unchecked by default**.
- Editing: toggle, remap via searchable catalog, remove, add missing.
- Confirmation: nothing is added until "Add N to Inventory".
- Fallbacks: gallery, offline sample demo, manual entry; permission-denied (with Open Settings), no-camera, missing-key, network, rate-limit, timeout, empty-result states.

## Privacy / secrets
Photos are downsized to 1024 px and sent to Google's Gemini API only when a key is configured. Free-tier data may be used by Google to improve products. No key is committed.

## Verification performed
- `flutter test test/fridge_scanner`: 14 tests (normalizer, parsing, cubit, widget flow) pass.
- Pre-existing `test/inventory` suite: 7 pass / 8 fail both before and after my changes (unrelated layout/teardown failures).
- Screenshots: `docs/hci/ar/screenshots/` are rendered by a Flutter test using the offline demo (calibrated boxes, **not** a live model run).
- **Not done:** run on a physical device/emulator camera; live Gemini call; screen recording; iOS build.

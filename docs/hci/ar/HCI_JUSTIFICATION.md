# Phase 4 — HCI Justification: ChefKit Smart Fridge Scanner

## 1. Problem Context

ChefKit's core value proposition is turning ingredients a user already owns into actionable recipes. However, entering 8–15 refrigerator items manually through a categorized grid and text search bar introduces a classic **data-entry bottleneck**: users must visually inspect their fridge, remember each item, translate it into the app's taxonomy, search or scroll, and tap `+ Add` repeatedly. This friction often causes users to abandon inventory updates or enter only 2–3 items, degrading recipe recommendation quality.

The Smart Fridge Scanner introduces an **optional, AI-assisted visual capture workflow** with interactive 2D spatial bounding-box overlays, explicit human-in-the-loop review, and seamless fallback to manual entry.

---

## 2. Alignment with HCI Principles & Nielsen's Heuristics

### 2.1 Recognition Rather Than Recall (Nielsen Heuristic #6)
- **Before (Manual Entry):** Users must recall every item in their refrigerator and recall the exact wording used by ChefKit (e.g., *"Bell Pepper"* vs. *"Capsicum"*, *"Cheddar Cheese"* vs. *"Cheese"*).
- **After (Smart Fridge Scanner):** The scanner captures the fridge shelf and overlays **spatially anchored labels and bounding boxes** directly onto the photo, paired with ChefKit's canonical ingredient thumbnails and localized names (`en`, `fr`, `ar`). Users merely *recognize and verify* highlighted items instead of recalling names from memory.
- **Edit-by-Recognition:** When correcting a mislabeled item, tapping its detection card or bounding box opens a searchable picker pre-populated with ChefKit's canonical ingredients and fuzzy-matched suggestions.

### 2.2 Cognitive Load Reduction (Sweller's Cognitive Load Theory)
- **Extraneous Load Eliminated:** Visual scanning removes repetitive mental context switching between looking at physical shelves and typing/scrolling on a phone.
- **Chunked Verification:** Multiple instances of the same ingredient (e.g., 6 tomatoes or 10 eggs) are spatially localized on the image but **grouped and deduplicated** in the confirmation list (showing e.g. `Eggs (×6)`), preventing repetitive decision fatigue.
- **Confidence-Tiered Visual Hierarchy:** High-confidence matches are pre-selected with crisp green overlays, while uncertain predictions (`< 65%` confidence) are visually distinguished with amber dashed borders and left **unchecked by default** (or flagged with a `"Verify?"` badge) so the user's attention goes straight to ambiguous items.

### 2.3 Interaction Efficiency (GOMS / Keystroke-Level Model)
- **Manual Workflow (8 items):** Open Inventory → tap search → type ~4–6 chars → tap `+ Add` → clear search → repeat 8× ≈ **48–65 discrete interactions** (taps + keystrokes).
- **AI Scanner Workflow (8 items):** Tap `Scan Fridge` → tap shutter (or pick photo) → review overlay (toggle 0–2 corrections) → tap `Confirm & Add (N)` ≈ **4–7 discrete interactions** — an order-of-magnitude reduction in physical effort for multi-item updates.
- **Direct Recipe Transition:** After confirming detected ingredients, a one-tap `"Find Recipes"` action launches ChefKit's existing `RecipeGenerationModal` pre-loaded with the user's updated inventory.

### 2.4 Multimodal Interaction
- **Visual + Tactile Direct Manipulation:** Users can interact with detections through two synchronized channels:
  1. **Spatial (Visual-AR Overlay):** Tap any bounding box directly on the fridge photo to highlight, toggle, or edit that specific item in place.
  2. **Structured List (Touch Controls):** Review a scrollable checklist below the image with ingredient thumbnails, confidence badges, edit buttons, and quick remove actions.
- **Dual Capture Modalities:** Supports both **live camera viewfinder capture** and **photo library import** (helpful when taking a quick photo with the fridge door open and reviewing it after closing the door to save energy).

### 2.5 User Control and Freedom (Nielsen Heuristic #3)
- **Human-in-the-Loop Confirmation:** The scanner **never** silently mutates the user's inventory. Every scan enters an explicit review state where the user can:
  - Toggle any detected item on/off.
  - Re-label a misidentified detection to any ChefKit ingredient.
  - Remove false positives with one tap.
  - Add missed ingredients manually from within the review sheet (`"+ Add Missing"`).
  - Discard the scan or retake the photo at any time without side effects.
- **Non-Intrusive Optionality:** Manual browsing and search on `InventoryPage` remain 100% intact and immediately accessible; the scanner is an optional accelerator, never a forced gate.

### 2.6 Error Prevention (Nielsen Heuristic #5)
- **Catalog Normalization:** Raw AI labels (e.g., `"red tomatoes"`, `"skim milk jug"`, `"hellmann's mayo"`) are normalized via a deterministic alias + fuzzy-matching pipeline (`IngredientNormalizer`) against ChefKit's canonical database so malformed or duplicate text entries never pollute recipe queries.
- **Duplicate Protection:** Ingredients already present in `InventoryBloc.state.available` are clearly tagged `"Already in inventory"` and excluded from redundant insertion, preventing duplicate state bugs.
- **Uncertain Prediction Safeguards:** Low-confidence detections are visually flagged in amber and require explicit user opt-in rather than being blindly accepted.
- **Graceful Degradation:** If no network/API key is available or an error occurs, the scanner clearly communicates the active mode (Cloud VLM vs. On-Device Offline vs. Manual Fallback) instead of failing silently.

### 2.7 Visibility of System Status (Nielsen Heuristic #1)
Every phase of the scanning lifecycle provides clear, immediate feedback:
- **Permission Check:** Explains *why* camera access is needed before/after denial, with a one-tap `"Open Settings"` button plus immediate `"Pick from Gallery"` and `"Manual Entry"` alternatives.
- **Camera Ready:** Viewfinder framing guide + subtle positioning hint (*"Frame fridge shelves clearly in good lighting"*).
- **Analyzing State:** Animated scan-line overlay over the frozen captured photo with clear progress copy (*"Detecting visible ingredients..."*) and active engine badge (`Gemini Vision` / `On-Device`).
- **Review State:** Explicit detection count, confidence indicators, already-owned badges, and live count on the confirmation button (`"Add 5 Ingredients"`).
- **Error / Empty States:** Actionable recovery options (`Retry Scan`, `Choose Another Photo`, `Add Manually`).

### 2.8 Accessibility Through Alternative Input Methods
- **No Camera Lock-In:** Users who deny camera permissions, use devices with broken cameras, have motor/steadiness difficulties holding a phone inside a fridge, or prefer browsing in low-light environments can use:
  1. **Gallery Photo Import** (capture steadily or import an existing photo).
  2. **Manual Quick-Add Fallback** (directly from permission-denied, error, or review screens).
  3. **Existing Inventory Search & Browse** (unchanged).
- **Accessible Contrast & Semantics:** Detection overlays combine **color + iconography + text labels** (never relying on color alone to distinguish high vs. low confidence or already-owned items), respect ChefKit's Light and Dark themes, and support ChefKit's three locales (`en`, `fr`, `ar`, including RTL layout).

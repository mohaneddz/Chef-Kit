# Known Limitations & Failure Cases

## Evidence gaps (important)
1. **Gemini accuracy is unmeasured.** Only local models were benchmarked. Run `scratch`-style evaluation with a key on the 8 images before claiming any number.
2. **Benchmark is small**: 8 photos, 37 ground-truth items, one labeller (me), set-level scoring, thresholds not tuned per model. Treat as indicative, not statistically meaningful. YOLOv8n-OIV7's 0 recall may partly reflect my class mapping / 0.20 threshold.
3. The hybrid row's size/CPU latency are partly estimated (CLIP size 338 MB added; CPU = YOLO ONNX + 420 ms constant), not measured.
4. Latency numbers are desktop (Ryzen 7 / RTX 4070), not phone.
5. Not tested on a device camera; no screen recording exists yet. Screenshots use calibrated demo output.
6. Several benchmark photos' ground truth is ambiguous (e.g. green bottles, "milk" in a skim jug).

## Product constraints
- Requires internet and an API key for real scans; offline only gives the fixed sample demo (no local fallback model shipped).
- Not live/real-time, not world-anchored AR.
- Free-tier rate limits and data-use terms apply; privacy notice needed in the UI before a study with private photos.
- Catalog is 85 items: anything else (aubergine, cucumber, grapes, oranges…) shows as "Not in catalog". Normalizer aliases are English-centric; FR/AR labels rely on catalog names.
- Quantities are not tracked; ×N is only a box count.
- VLM boxes can be loose, merge instances or hallucinate unseen items (that is why uncertain items default to unchecked).
- Packaged foods with generic containers (opaque tubs, foil) are commonly missed or guessed.
- UI strings in the scanner are hard-coded English (not yet in the `.arb` files), so no FR/AR/RTL support yet.
- Deprecated `withOpacity` info lints (matching the existing code base).
- API key typed by the user is stored in plain SharedPreferences.

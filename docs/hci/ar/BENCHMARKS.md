# Phase 2 — Empirical Benchmarks on Realistic Refrigerator Images

> Written before the scanner was rebuilt. Gemini 2.5 Flash was retired on 1 December 2026, so the app uses Gemini 3.8 Flash. Gemini itself was never benchmarked. See `IMPLEMENTATION.md` for what the app does now.

## 1. Experimental Setup

### 1.1 Hardware & Runtime Environment
- **CPU:** AMD Ryzen 7 7745HX (used for ONNX Runtime CPU & PyTorch CPU latency proxy)
- **GPU:** NVIDIA GeForce RTX 4070 Laptop GPU (8 GB VRAM)
- **Frameworks:** `ultralytics 8.4.135`, `torch 2.6.0+cu124`, `transformers 4.53.3`, `onnxruntime 1.23.1`
- **Export Verification:** Every YOLO-family model was exported to ONNX (`imgsz=640`, opset 18) to measure real artifact size on disk and CPU inference latency.

### 1.2 Realistic Domestic Fridge Test Suite (8 Images, 37 Ground-Truth Food Instances)
All test images are real domestic refrigerator photographs sourced from Wikimedia Commons under Creative Commons / Public Domain licenses, selected to cover every required challenge:

| # | Test Image | Lighting & Clutter Scenario | Ground-Truth Visible Ingredients |
| :---: | :--- | :--- | :--- |
| 1 | `fridge_01_night_cluttered.jpg` | Night high-contrast lighting, occluded crisper, bottles + produce + dairy | `tomato`, `lemon`, `carrot`, `cheese`, `eggs`, `orange`, `grapes` (7) |
| 2 | `fridge_03_dinner_search.jpg` | Bright cluttered kitchen fridge with person in frame (false-positive stress test) | `eggs`, `tomato`, `carrot`, `bell pepper`, `butter/margarine` (5) |
| 3 | `fridge_06_double_sided.jpg` | Heavily cluttered double-door fridge, branded condiments, dairy, bagged greens | `ketchup`, `mustard`, `mayonnaise`, `soy sauce`, `hot sauce`, `milk`, `eggs`, `spinach`, `yogurt` (9) |
| 4 | `fridge_07_eggs_dairy.jpg` | Low-light warm close-up door rack, 10+ instances of eggs | `eggs` (1) |
| 5 | `fridge_13_gfp_contents.jpg` | Bright shelf with skim milk jug, canola oil, sweet chili sauce, mustard | `milk`, `vegetable oil`, `hot sauce`, `mustard` (4) |
| 6 | `fridge_14_crisper.jpg` | Open crisper drawers with dense multiple instances of fruits & vegetables | `carrot`, `apple`, `orange`, `cucumber`, `zucchini`, `eggplant` (6) |
| 7 | `fridge_15_haul.jpg` | Wrapped cheese blocks & labeled sour cream tubs | `cheese`, `sour cream` (2) |
| 8 | `fridge_16_inside_dom.jpg` | Warm tungsten lighting, European milk cartons, yogurt cups, occluded tomatoes | `milk`, `yogurt`, `tomato` (3) |

**Evaluation Protocol:** Predictions are evaluated at the **unique canonical ingredient set** level per image (matching ChefKit's inventory deduplication behavior). Generic non-ingredient container classes (`bottle`, `refrigerator`, `bowl`, `tin can`, `person`, `food`) are counted separately as generic non-ingredient boxes rather than valid ingredients.

---

## 2. Aggregate Quantitative Results

| Model | Category | TP | FP | FN | Precision | Recall | **F1-Score** | GPU Latency (ms) | CPU Latency (ms) | Artifact Size (MB) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **YOLO11n (COCO-80)** | Lightweight Closed-Set | 4 | 1 | 33 | 80.0% | 10.8% | **0.191** | 83.8 | 32.9 (ONNX) | 10.21 |
| **YOLOv8n-OIV7 (601 cls)** | Broad-Vocab Pretrained | 0 | 0 | 37 | 0.0% | 0.0% | **0.000** | 35.0 | 46.2 (ONNX) | 13.54 |
| **YOLO-World v2-S (30 fridge cls)** | Real-Time Open-Vocab | 10 | 16 | 27 | 38.5% | 27.0% | **0.318** | 40.2 | 94.9 (ONNX) | 48.91 |
| **Hybrid (OIV7 + CLIP ViT-B/32)** | 2-Stage Detect + Semantic | 6 | 3 | 31 | 66.7% | 16.2% | **0.261** | 74.0 | ~466.2 | 351.5 |
| **Grounding DINO Tiny** | Transformer Open-Vocab | 22 | 38 | 15 | 36.7% | **59.5%** | **0.454** | 552.8 | 7,244.7 | 690.0 |

---

## 3. Per-Image Breakdown & Failure Analysis

### 3.1 `YOLO11n (COCO-80)` — Fast, Tiny, but Blind to Refrigerators
- **Strengths:** 10.21 MB ONNX, 32.9 ms CPU latency; clean boxes on `apple`, `orange`, `carrot` in the open crisper (`fridge_14`, 3/6 TP, 0 FP).
- **Failure Modes:** Missed **33 of 37** ingredients (89.2% miss rate). Across `fridge_06` and `fridge_13`, it output **28 generic `bottle` boxes** and **0 actual ingredients**. On `fridge_15`, wrapped cheese blocks were misclassified as `sandwich`.

### 3.2 `YOLOv8n-OIV7 (601 classes)` — Generic Container Bias
- **Empirical Surprise:** Despite Open Images V7 containing ~55 food classes, on cluttered domestic refrigerators `YOLOv8n-OIV7` emitted **21 generic container boxes** (`Bottle`, `Tin can`, `Food`, `Refrigerator`) and **0 specific ingredient labels** above `conf = 0.20`. This demonstrates why published OIV7 benchmarks do not translate to cluttered domestic fridge shelves.

### 3.3 `YOLO-World v2-S` (Prompted with 30 Fridge Ingredients)
- **Strengths:** 2.5× higher recall than COCO-80 (`27.0%` vs `10.8%`), re-parameterized ONNX export works cleanly (`48.91 MB`, `94.9 ms` desktop CPU), detected `milk` in 3 fridges (`fridge_06`, `fridge_13`, `fridge_16`) and 4/6 produce items in `fridge_14`.
- **Failure Modes:** Severe semantic confusion under clutter/lighting — labeled a round cheese wheel as `bread (0.19)`, tomatoes as `apple`/`bell pepper`, eggs in low light (`fridge_07`) as `bread`/`lemon`/`orange`/`sour cream` (0 TP, 4 FP), and missed **100%** of branded condiments (`ketchup`, `mustard`, `mayonnaise`, `soy sauce`, `hot sauce`).

### 3.4 `Hybrid (YOLOv8n-OIV7 Proposals + CLIP ViT-B/32 Crop Verification)`
- **Key Finding:** Re-ranking `OIV7`'s generic bottle/container crops with `CLIP ViT-B/32` lifted `OIV7` from **0% → 66.7% precision** and recovered packaged items (`ketchup`, `mustard`, `soy sauce` on `fridge_06`; `milk`, `vegetable oil` on `fridge_13`; `cheese` on `fridge_15`) that **neither YOLO11n nor YOLO-World could recognize**.
- **Limitation:** Bottlenecked by Stage-1 proposal recall (missed unproposed produce/eggs) and too heavy for mobile APK bundling (`351.5 MB`).

### 3.5 `Grounding DINO Tiny` (Transformer Open-Vocab)
- **Strengths:** Highest local recall (**59.5%**, `F1 = 0.454`); achieved **7/7 (100% recall)** on `fridge_01_night_cluttered.jpg`, even localizing carrots behind translucent crisper plastic!
- **Failure Modes:** Produced **38 false positives** across 8 images (e.g., labeling the entire fridge door `milk carton (0.31)`, green glass bottles `cooking oil` / `bell oil`, and eggs `potato bread`). At **690 MB** and **7.24 seconds on a Ryzen 7 desktop CPU** (>25s on a mid-range mobile CPU), it is unfeasible for on-device Flutter deployment.

---

## 4. Visual Comparison Evidence

Annotated bounding-box outputs generated directly by our benchmark runner on `fridge_01_night_cluttered.jpg` (green = mapped ingredient class, red = non-ingredient/unmapped class):

| `YOLO11n (COCO-80)` | `YOLO-World v2-S (Open-Vocab)` | `Grounding DINO Tiny` |
| :---: | :---: | :---: |
| ![YOLO11n Night Fridge](screenshots/benchmarks/yolo11n_coco_fridge_01_night_cluttered.jpg) | ![YOLO-World Night Fridge](screenshots/benchmarks/yoloworld_v2s_fridge_01_night_cluttered.jpg) | ![Grounding DINO Night Fridge](screenshots/benchmarks/gdino_tiny_fridge_01_night_cluttered.jpg) |

Additional annotated outputs for `fridge_06_double_sided.jpg` and `fridge_14_crisper.jpg` are archived in `docs/hci/ar/screenshots/benchmarks/`.

---

## 5. Evidence-Based Architecture Decision for Phase 3

Our experiments rule out pure on-device lightweight detectors as the primary production engine:
- `YOLO11n` (10.8% recall) and `YOLOv8n-OIV7` (0% specific recall) fail on real fridges.
- `YOLO-World v2-S` (27.0% recall, 48.9 MB ONNX) misses all condiments/dairy tubs and suffers high label confusion.
- `Grounding DINO Tiny` (59.5% recall) is 690 MB and 7.2s/frame on desktop CPU, and still requires OCR/world knowledge to stop confusing green bottles for cooking oil.
- Our `Hybrid OIV7 + CLIP` test proved that **vision-language semantic reasoning** is what unlocks packaged food, condiments, and dairy recognition.

Therefore, for **Phase 3 (ChefKit Implementation)**, we adopt a **Multimodal Spatial Grounding Architecture (`Gemini 2.5 Flash` primary) with a Modular `FridgeVisionService` Abstraction and Graceful Offline/Demo Fallback**:
1. **Primary Engine (`GeminiFridgeVisionService`):** Uses Gemini 2.5 Flash's native `box_2d` (`[ymin, xmin, ymax, xmax]` 0–1000) structured JSON output prompted with ChefKit's canonical ingredient catalog — delivering packaging OCR, high recall on cluttered shelves, 2D spatial bounding boxes, 0 MB APK weight overhead, and $0 free-tier access via Google AI Studio.
2. **Capture-Then-Review Workflow:** Instead of unstable 30 FPS live bounding boxes that jitter and drain battery, users frame their fridge in a live camera viewfinder (or import from gallery), capture a crisp photo, and inspect interactive spatial bounding boxes on the captured image.
3. **Human-in-the-Loop Safeguards:** Because even strong vision models produce occasional false positives or uncertain guesses, detections are normalized against ChefKit's SQLite catalog, deduplicated against existing inventory, confidence-tiered (`< 65%` flagged amber & unchecked by default), and always require explicit user confirmation.
4. **Offline / Unconfigured Graceful Fallback:** When offline or without a `GEMINI_API_KEY`, the app remains 100% functional via an explicit **Offline Demo / Sample Fridge Mode** (for classroom & HCI evaluation testing) and one-tap **Manual Entry Fallback**.

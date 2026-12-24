# Phase 1 — Research: AI/AR Smart Fridge Scanner for ChefKit

> Written before the scanner was rebuilt. Gemini 2.5 Flash was retired on 1 December 2026, so the app uses Gemini 3.8 Flash. Gemini itself was never benchmarked. See `IMPLEMENTATION.md` for what the app does now.

## 1. Objective & Problem Framing

ChefKit currently requires users to manually browse or search through an 85-item local ingredient catalog (`lib/domain/repositories/ingredients/ingredient_repo.dart`) and tap each ingredient individually to populate their inventory before generating recipe recommendations. For a typical refrigerator containing 8–15 visible items, manual entry creates repetitive search-and-tap friction and relies on user recall.

The goal of this research phase is to evaluate practical, **pretrained** computer vision approaches that can:
1. Identify visible ingredients inside realistic domestic refrigerators (produce, dairy, eggs, meats, packaged jars/cartons/bottles, cluttered shelves, partial occlusion).
2. Localize detected ingredients with 2D bounding boxes to render spatially associated AR-style overlays on the camera or captured frame.
3. Map raw model labels cleanly onto ChefKit's canonical multilingual inventory (`en`, `fr`, `ar`).
4. Operate reliably on student/consumer Android and iOS devices without requiring custom dataset collection or model training unless strictly necessary.

> **Technical Honesty Note (AR vs. 2D Spatial Overlays):** Ordinary whole-image classification (e.g., ImageNet/Food-101) cannot localize multiple items on a shelf and must not be presented as AR. True 6-DoF AR (ARCore/ARKit world-anchored 3D meshes) is unnecessary for a 2D shelf snapshot and adds heavy device/battery overhead. In this project, we target **AR-style 2D spatial augmentation**: normalized 2D bounding boxes (`[ymin, xmin, ymax, xmax]`) and interactive spatial anchor chips overlaid directly over detected ingredients on the camera view or captured frame.

---

## 2. Candidate Approaches Investigated

### 2.1 Lightweight Closed-Set YOLO (COCO-80)
- **Representative Models:** Ultralytics `YOLO11n`, `YOLOv8n` pretrained on MS COCO (80 classes).
- **Strengths:** Ultra-fast on-device inference (15–45 ms on mobile NPU/GPU via TFLite/ONNX), compact footprint (5–12 MB), mature Flutter tooling, 100% offline.
- **Critical Weakness for ChefKit:** COCO-80 contains only **10 food classes** (`banana`, `apple`, `sandwich`, `orange`, `broccoli`, `carrot`, `hot dog`, `pizza`, `donut`, `cake`) plus generic containers (`bottle`, `bowl`, `cup`). It cannot distinguish milk cartons, egg cartons, tomatoes, onions, bell peppers, cheese, butter, yogurt, chicken, or condiment jars. Coverage of ChefKit's 85-ingredient catalog is under **8%**.

### 2.2 Broad-Vocabulary & Food-Specific Pretrained Detection Models
- **Representative Models:**
  - **Ultralytics `YOLOv8n-OIV7` / `YOLOv8s-OIV7`**: Official pretrained checkpoints on **Open Images V7 (601 classes)**, including ~55 food and grocery classes (`Tomato`, `Carrot`, `Apple`, `Lemon`, `Bell pepper`, `Broccoli`, `Potato`, `Egg (Food)`, `Milk`, `Cheese`, `Bread`, `Pasta`, `Cucumber`, `Orange`, `Banana`, `Mushroom`, `Cabbage`, `Dairy Product`, `Bottle`, `Tin can`, `Food`).
  - **Community Food/Fridge Checkpoints (Roboflow Universe / HuggingFace FoodSeg103):** Typically trained on small academic/crowdsourced datasets (15–40 classes).
- **Strengths:** `YOLOv8-OIV7` retains single-stage YOLO speed and mobile exportability (ONNX / TFLite, ~7–23 MB) while expanding food vocabulary ~5× over COCO without custom training.
- **Limitations:** Open Images V7 labels are still general-purpose (`Bottle`, `Food`, `Dairy Product`, `Vegetable`) and cannot read packaging text (e.g., milk vs. juice, mayonnaise vs. yogurt). Community Roboflow models often have inconsistent label quality, narrow class lists, and non-commercial or unclear licensing.

### 2.3 Open-Vocabulary Object Detection (OVD)
- **Representative Models:**
  - **Real-Time CNN/Hybrid OVD:** `YOLO-World v2` (`yolov8s-worldv2`) and `YOLOE` (`yoloe-11s-seg`) via Ultralytics. Accepts arbitrary text prompts (e.g., ChefKit's fridge-visible ingredient list) and supports **offline vocabulary re-parameterization** (baking text embeddings into the detection head so the exported ONNX model runs without a runtime CLIP text encoder).
  - **Transformer OVD:** `Grounding DINO Tiny` (`IDEA-Research/grounding-dino-tiny`) and `OWLv2` (`google/owlv2-base-patch16-ensemble`).
- **Strengths:** Directly targetable to ChefKit's exact ingredient catalog with zero custom training; produces 2D bounding boxes for every matched item.
- **Limitations:**
  - `YOLO-World v2` small models exhibit noticeably lower zero-shot recall on cluttered, occluded, or packaged fridge items compared to larger transformers or VLMs, and exporting to INT8 TFLite requires care (ONNX FP32/FP16 is much cleaner).
  - `Grounding DINO` (~690 MB) and `OWLv2` (~600–1400 MB) are far too large and slow (1.5–8+ seconds on CPU) for on-device mobile inference; they require a GPU server.

### 2.4 Multimodal Vision APIs (VLMs with Spatial Grounding)
- **Representative Models:**
  - **Google Gemini 2.5 Flash / Gemini 2.0 Flash:** Supports native **zero-shot 2D bounding-box detection** via structured JSON (`{"box_2d": [ymin, xmin, ymax, xmax], "label": "..."}` on a 0–1000 normalized grid) alongside full semantic reasoning and OCR over packaging labels.
  - **OpenAI GPT-4o-mini / Anthropic Claude Sonnet:** Strong ingredient identification and packaging OCR, but lack Gemini's native calibrated `box_2d` spatial grounding training.
- **Strengths:** Highest real-world accuracy on messy refrigerators—reads text on milk cartons, yogurt tubs, condiment jars, and butter wraps; handles partial occlusion and cluttered shelves; can output normalized ChefKit ingredient keys directly via prompt schema.
- **Costs & Free Tier:** Gemini API offers a **$0 Developer Free Tier** via Google AI Studio (rate-limited by RPM/RPD, suitable for prototyping and ENSIA HCI evaluation) and very low pay-as-you-go pricing (~$0.30 / 1M input tokens, ~$2.50 / 1M output tokens — roughly $0.0005–$0.0015 per fridge scan).
- **Limitations:** Requires internet connectivity and an API key; network round-trip latency is ~1.5–4.0 seconds (suitable for capture-then-review, not 30 FPS live video); free-tier data privacy caveats require user transparency.

### 2.5 Hybrid Detection + Semantic Verification
- **Architecture:**
  1. **Stage 1 (Fast Local Detector):** Run an on-device lightweight detector (`YOLOv8n-OIV7` or re-parameterized `YOLO-World v2` via ONNX Runtime) to localize visible produce and containers with tight 2D bounding boxes offline in ~100–350 ms.
  2. **Stage 2 (Semantic Verification / Cloud Enrichment):**
     - *Online mode:* Send the captured frame (or ambiguous crops) to **Gemini 2.5 Flash** with ChefKit's canonical ingredient catalog to identify packaged items, refine labels, and return calibrated 2D bounding boxes.
     - *Offline / No-API-Key fallback:* Use the local on-device detector (`YOLOv8-OIV7` / `YOLO-World v2` ONNX) + optional local CLIP/heuristic verification, with graceful confidence tagging so uncertain items are flagged for user confirmation rather than silently added.
- **Why Hybrid Matters for HCI & Reliability:** Eliminates the single point of failure of cloud-only apps (still works offline or when API quotas/keys are absent) while achieving VLM-grade accuracy and packaging comprehension whenever connectivity is available.

### 2.6 On-Device Mobile Inference Runtimes for Flutter
| Runtime | Flutter Package | Pros | Cons |
| :--- | :--- | :--- | :--- |
| **ONNX Runtime** | `flutter_onnxruntime` (`^1.9.1`) | Direct export from Ultralytics (`model.export(format="onnx")`), supports YOLO-World re-parameterized heads, cross-platform (Android, iOS, Windows, macOS) | Adds ~15–20 MB native binary per ABI; preprocessing/NMS written in Dart |
| **TensorFlow Lite / LiteRT** | `tflite_flutter` / `tflite_flutter_gdx_plus` | Smaller runtime (~3–6 MB), hardware delegates (NNAPI, CoreML, GPU) | Ultralytics TFLite export can be brittle for open-vocab heads; frequent ABI/16KB page-size churn on Android |
| **Google ML Kit** | `google_mlkit_object_detection` | Zero-effort setup, fast, tiny APK overhead | Built-in coarse classifier only outputs 5 categories (`Food`, `Home Good`, etc.) — cannot name specific ingredients unless paired with a custom `.tflite` classifier |

---

## 3. Comprehensive Comparison Matrix

| Criterion | Lightweight YOLO (COCO-80) | Broad-Vocab YOLO (`YOLOv8-OIV7`) | Open-Vocab Real-Time (`YOLO-World v2`) | Open-Vocab Transformer (`Grounding DINO`) | Multimodal Vision API (`Gemini 2.5 Flash`) | Hybrid (On-Device ONNX + Gemini VLM) |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **Ingredient Coverage** | Very Low (~10 food classes; <8% of ChefKit) | Moderate (~55 food classes; ~35% of ChefKit) | High (custom text prompt for all ~85 items) | High (arbitrary text prompts) | **Very High** (all 85+ items + brand/packaging OCR) | **Very High** (online) / Moderate-High (offline) |
| **Detection Accuracy (Cluttered Fridge)** | Poor (misses dairy, eggs, condiments, most produce) | Low–Moderate (good on whole produce, weak on packaging) | Moderate (better on produce, noisy on jars/cartons) | Moderate–High (strong localization, weak OCR) | **High** (semantic context + OCR + occlusion) | **High** (online) / Moderate (offline) |
| **Localization Capabilities** | 2D bounding boxes (tight) | 2D bounding boxes (tight) | 2D bounding boxes (moderate) | 2D bounding boxes (tight) | 2D bounding boxes (`box_2d` 0–1000 normalized) | **2D bounding boxes in both modes** |
| **Inference Latency** | 15–50 ms (mobile CPU/NPU) | 30–120 ms (mobile CPU) | 80–350 ms (mobile CPU, re-param ONNX) | 1,500–8,000+ ms (CPU); ~150 ms (desktop GPU) | 1,500–4,000 ms (network + cloud VLM) | 100–350 ms (offline) / 1.5–4.0 s (cloud VLM) |
| **Mobile Hardware Requirements** | Low (any mid/low-end phone) | Low (any mid/low-end phone) | Low–Moderate (2 GB+ RAM) | **Unfeasible on-device** (needs GPU server) | Minimal (HTTP + JPEG compression only) | Low–Moderate |
| **Model Size (Disk)** | ~6–12 MB | ~7–23 MB | ~25–50 MB (re-param ONNX) | ~690 MB (weights only) | 0 MB on device | ~12–25 MB (if bundling ONNX) / 0 MB (cloud-only) |
| **API Cost & Free Tier** | $0 (free) | $0 (free) | $0 (free) | $0 (self-hosted GPU cost) | **$0 Free Tier** (AI Studio); ~$0.001/scan paid | **$0 Free Tier** + $0 offline fallback |
| **Offline Capabilities** | Full | Full | Full (after re-param export) | Server-only (not mobile offline) | None (requires internet) | **Graceful offline degradation** |
| **Flutter Integration Complexity** | Moderate (FFI/ONNX + NMS) | Moderate (FFI/ONNX + NMS) | Moderate–High (re-param export + NMS) | High (requires custom backend server) | **Low** (standard `http` POST + JSON parsing) | Moderate (clean provider abstraction) |
| **Licensing** | AGPL-3.0 (Ultralytics) | AGPL-3.0 (Ultralytics) | GPL-3.0 (Tencent) / AGPL-3.0 | Apache-2.0 | Proprietary API (Google AI ToS) | Depends on local backend (Apache-2.0 or AGPL-3.0 academic) |

---

## 4. Why We Do Not Train a Custom Model

Training a custom object detector for ChefKit is **not justified** at this stage:
1. **Data Bottleneck:** Reliable refrigerator recognition requires thousands of annotated images spanning regional packaging (e.g., Algerian, European, North American dairy/condiment brands), lighting variations, and occlusions. A small student-labeled dataset (<500 images) would overfit severely and underperform pretrained models.
2. **Pretrained Coverage:** Open-vocabulary detectors (`YOLO-World`, `Grounding DINO`), broad-vocabulary detectors (`YOLOv8-OIV7`), and spatial multimodal VLMs (`Gemini 2.5 Flash`) already cover ChefKit's ingredient space zero-shot.
3. **Engineering Focus:** For an HCI project, user trust, editable spatial overlays, inventory normalization, duplicate handling, and error recovery deliver far higher usability gains than marginal mAP improvements from a custom model.

---

## 5. Next Step: Empirical Benchmarking (Phase 2)

Published benchmarks (COCO mAP, LVIS AP) do **not** reflect messy, backlit, partially occluded domestic refrigerators. In Phase 2 (`BENCHMARKS.md`), we evaluate representative pretrained models directly on a diverse set of realistic refrigerator images to measure actual Precision, Recall, F1, false positives, missed items, and real CPU/GPU inference latency before selecting the final implementation architecture.

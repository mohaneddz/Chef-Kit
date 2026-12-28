"""Exports the on-device fridge scanner model.

    python tool/export_fridge_model.py path/to/yolov8s-worldv2.pt

Needs ultralytics with CLIP. The names must stay in the order of
localModelLabels in lib/domain/fridge_scanner/local_fridge_vision_service.dart.
"""

import shutil
import sys
from pathlib import Path

from ultralytics import YOLO

PROMPTS = [
    "chicken breast", "ground beef", "salmon fillet", "egg", "tofu", "tomato",
    "potato", "onion", "garlic", "carrot", "broccoli", "spinach", "bell pepper",
    "lemon", "avocado", "milk", "butter", "cheese", "bread", "rice", "pasta",
    "yogurt", "sour cream", "cream cheese", "honey", "ketchup", "mustard",
    "mayonnaise", "soy sauce", "hot sauce",
]

model = YOLO(sys.argv[1])
model.set_classes(PROMPTS)
exported = model.export(format="onnx", imgsz=640, opset=17, simplify=False)
target = Path(__file__).resolve().parents[1] / "assets/models/fridge_yolo_world.onnx"
shutil.copyfile(exported, target)

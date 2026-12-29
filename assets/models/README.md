Two models run the on-device fridge scanner. Their class names and order are in
`lib/domain/fridge_scanner/local_fridge_vision_service.dart`, and
`docs/hci/ar/BENCHMARKS.md` says how they were chosen.

`fridge_yolo_foods.onnx` (10.6 MB) is a YOLO11n trained on fridge photos,
`model.onnx` from
[BeimingJingli/smart-fridge-yolo11n](https://huggingface.co/BeimingJingli/smart-fridge-yolo11n),
unchanged. AGPL-3.0. Its training set is the Roboflow "fridge food images" v14,
CC BY 4.0.

`fridge_yolo_world.onnx` (51 MB) is YOLO-World v2-S (Ultralytics, AGPL-3.0;
original model by Tencent, GPL-3.0) exported with 62 ingredient names baked in.
Rebuild it with `tool/export_fridge_model.py`.

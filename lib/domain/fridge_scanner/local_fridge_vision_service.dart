import 'dart:math';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/domain/fridge_scanner/ingredient_normalizer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_onnxruntime/flutter_onnxruntime.dart';
import 'package:image/image.dart' as img;

const _inputSize = 640;

/// The classes of `fridge_yolo_foods.onnx`, a YOLO11n trained on fridge
/// photos, in its output order. Null is a food the catalog does not have.
const foodModelLabels = [
  'Apple', 'Banana', null, 'Bread', 'Eggplant', 'Butter', 'Cabbage',
  'Bell Pepper', 'Carrot', 'Cheddar Cheese', 'Chicken Breast',
  'Dark Chocolate', null, 'Cucumber', 'Eggs', 'All-Purpose Flour',
  'Heavy Cream', 'Ginger', null, 'Green Chili', null, 'Lemon', 'Ground Beef',
  'Milk', 'Mushrooms', 'Potato', 'Shrimp', 'Strawberry', 'Potato', 'Tomato', //
];

/// The classes baked into `fridge_yolo_world.onnx`, in its output order.
const worldModelLabels = [
  'Chicken Breast', 'Ground Beef', 'Salmon Fillet', 'Eggs', 'Tofu', 'Tomato',
  'Potato', 'Onion', 'Garlic', 'Carrot', 'Broccoli', 'Spinach', 'Bell Pepper',
  'Lemon', 'Avocado', 'Milk', 'Butter', 'Cheddar Cheese', 'Bread', 'Rice',
  'Pasta', 'Yogurt', 'Sour Cream', 'Cream Cheese', 'Honey', 'Ketchup',
  'Mustard', 'Mayonnaise', 'Soy Sauce', 'Hot Sauce', 'Apple', 'Orange', 'Lime',
  'Banana', 'Strawberry', 'Grapes', 'Watermelon', 'Cucumber', 'Zucchini',
  'Eggplant', 'Lettuce', 'Cabbage', 'Cauliflower', 'Celery', 'Mushrooms',
  'Peas', 'Green Chili', 'Olives', 'Parsley', 'Turkey', 'Shrimp', 'Fish',
  'Lamb', 'Margarine', 'Mozzarella', 'Parmesan', 'Feta Cheese', 'Heavy Cream',
  'Vegetable Oil', 'Olive Oil', 'Water', 'Tomato Sauce', //
];

/// Finds ingredients without sending the photo anywhere, and misses far more
/// than the online model.
///
/// Two models share the work. The one trained on fridge photos answers for the
/// foods it knows, and the open-vocabulary one only adds the rest, where it is
/// less reliable. The thresholds were chosen on photos kept apart from the ones
/// the pair was scored on.
class LocalFridgeVisionService implements FridgeVisionService {
  OrtSession? _foods;
  OrtSession? _world;

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) async {
    final input = await compute(letterbox, imageBytes);
    if (input == null) {
      throw const FridgeVisionException(FridgeVisionErrorCode.invalidResponse);
    }
    final foods = _foods ??= await OnnxRuntime().createSessionFromAsset(
      'assets/models/fridge_yolo_foods.onnx',
    );
    final world = _world ??= await OnnxRuntime().createSessionFromAsset(
      'assets/models/fridge_yolo_world.onnx',
    );

    return FridgeScanResult(
      detections: IngredientNormalizer.normalizeAndGroup(
        rawDetections: mergeDetections(
          foods: await _run(foods, input),
          world: await _run(world, input),
          photo: input,
        ),
        catalog: catalog,
        existingInventoryKeys: existingInventoryKeys,
      ),
    );
  }

  Future<List<double>> _run(OrtSession session, LetterboxedPhoto photo) async {
    final tensor = await OrtValue.fromList(photo.pixels, [
      1,
      3,
      _inputSize,
      _inputSize,
    ]);
    final outputs = await session.run({session.inputNames.first: tensor});
    final output = outputs.values.first;
    final values = (await output.asFlattenedList()).cast<double>();
    await tensor.dispose();
    await output.dispose();
    return values;
  }
}

/// Joins the two models' raw outputs, leaving to the first every food it knows.
@visibleForTesting
List<RawIngredientDetection> mergeDetections({
  required List<double> foods,
  required List<double> world,
  required LetterboxedPhoto photo,
}) => [
  ...decodeDetections(foods, photo, labels: foodModelLabels, threshold: 0.07),
  ...decodeDetections(
    world,
    photo,
    labels: worldModelLabels,
    threshold: 0.3,
  ).where((found) => !foodModelLabels.contains(found.label)),
];

class LetterboxedPhoto {
  /// Channel-first RGB in 0 to 1.
  final Float32List pixels;

  /// The part of the square the photo covers, the rest being padding.
  final int width;
  final int height;

  const LetterboxedPhoto(this.pixels, this.width, this.height);
}

@visibleForTesting
LetterboxedPhoto? letterbox(Uint8List bytes) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    return null;
  }
  if (decoded == null) return null;
  final upright = img.bakeOrientation(decoded);
  final scale = _inputSize / max(upright.width, upright.height);
  final photo = img.copyResize(
    upright,
    width: (upright.width * scale).round(),
    height: (upright.height * scale).round(),
    interpolation: img.Interpolation.linear,
  );

  const area = _inputSize * _inputSize;
  final pixels = Float32List(3 * area)..fillRange(0, 3 * area, 114 / 255);
  for (final pixel in photo) {
    final at = pixel.y * _inputSize + pixel.x;
    pixels[at] = pixel.r / 255;
    pixels[area + at] = pixel.g / 255;
    pixels[2 * area + at] = pixel.b / 255;
  }
  return LetterboxedPhoto(pixels, photo.width, photo.height);
}

/// Reads YOLO's flat `[4 + classes, anchors]` output, keeping one box where
/// several of the same class overlap.
@visibleForTesting
List<RawIngredientDetection> decodeDetections(
  List<double> values,
  LetterboxedPhoto photo, {
  required List<String?> labels,
  required double threshold,
  double certain = 0.4,
}) {
  final anchors = values.length ~/ (4 + labels.length);
  final found = <({int label, double score, NormalizedBoundingBox box})>[];
  for (var i = 0; i < anchors; i++) {
    var label = 0;
    var score = 0.0;
    for (var c = 0; c < labels.length; c++) {
      final value = values[(4 + c) * anchors + i];
      if (value > score) {
        score = value;
        label = c;
      }
    }
    if (score < threshold || labels[label] == null) continue;
    final x = values[i];
    final y = values[anchors + i];
    final w = values[2 * anchors + i];
    final h = values[3 * anchors + i];
    final box = NormalizedBoundingBox(
      xmin: ((x - w / 2) / photo.width).clamp(0.0, 1.0),
      ymin: ((y - h / 2) / photo.height).clamp(0.0, 1.0),
      xmax: ((x + w / 2) / photo.width).clamp(0.0, 1.0),
      ymax: ((y + h / 2) / photo.height).clamp(0.0, 1.0),
    );
    if (box.isValid) found.add((label: label, score: score, box: box));
  }

  found.sort((a, b) => b.score.compareTo(a.score));
  final kept = <({int label, double score, NormalizedBoundingBox box})>[];
  for (final item in found) {
    final isRepeat = kept.any(
      (other) =>
          other.label == item.label && _overlap(other.box, item.box) > 0.5,
    );
    if (!isRepeat) kept.add(item);
  }
  return [
    for (final item in kept)
      RawIngredientDetection(
        label: labels[item.label]!,
        isCertain: item.score >= certain,
        box: item.box,
      ),
  ];
}

double _overlap(NormalizedBoundingBox a, NormalizedBoundingBox b) {
  final width = max(0.0, min(a.xmax, b.xmax) - max(a.xmin, b.xmin));
  final height = max(0.0, min(a.ymax, b.ymax) - max(a.ymin, b.ymin));
  final shared = width * height;
  double area(NormalizedBoundingBox box) =>
      (box.xmax - box.xmin) * (box.ymax - box.ymin);
  return shared / (area(a) + area(b) - shared);
}

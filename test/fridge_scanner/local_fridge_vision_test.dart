import 'dart:typed_data';

import 'package:chefkit/domain/fridge_scanner/local_fridge_vision_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps one box per food and maps it back onto the photo', () {
    const anchors = 3;
    final values = List<double>.filled(
      (4 + worldModelLabels.length) * anchors,
      0,
    );
    void put(int anchor, List<double> box, String label, double score) {
      for (var i = 0; i < 4; i++) {
        values[i * anchors + anchor] = box[i];
      }
      values[(4 + worldModelLabels.indexOf(label)) * anchors + anchor] = score;
    }

    put(0, [320, 160, 64, 32], 'Tomato', 0.8);
    put(1, [322, 161, 64, 32], 'Tomato', 0.3);
    put(2, [100, 100, 50, 50], 'Lemon', 0.05);

    final found = decodeDetections(
      values,
      LetterboxedPhoto(Float32List(0), 640, 320),
      labels: worldModelLabels,
      threshold: 0.1,
    );

    expect(found.single.label, 'Tomato');
    expect(found.single.isCertain, isTrue);
    expect(found.single.box!.xmin, closeTo(0.45, 0.001));
    expect(found.single.box!.ymin, closeTo(0.45, 0.001));
  });

  test('takes a food from the model trained on it, the rest from the other', () {
    List<double> output(List<String?> labels, Map<String, double> scores) {
      final values = List<double>.filled(
        (4 + labels.length) * scores.length,
        0,
      );
      for (final (anchor, entry) in scores.entries.indexed) {
        for (final (i, side) in [320.0, 160.0, 64.0, 32.0].indexed) {
          values[i * scores.length + anchor] = side;
        }
        values[(4 + labels.indexOf(entry.key)) * scores.length + anchor] =
            entry.value;
      }
      return values;
    }

    final found = mergeDetections(
      foods: output(foodModelLabels, {'Milk': 0.1}),
      world: output(worldModelLabels, {
        'Tomato': 0.9,
        'Ketchup': 0.35,
        'Mustard': 0.2,
      }),
      photo: LetterboxedPhoto(Float32List(0), 640, 640),
    );

    expect([for (final item in found) item.label], ['Milk', 'Ketchup']);
  });
}

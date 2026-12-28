import 'dart:typed_data';

import 'package:chefkit/domain/fridge_scanner/local_fridge_vision_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps one box per food and maps it back onto the photo', () {
    const anchors = 3;
    final values = List<double>.filled(
      (4 + localModelLabels.length) * anchors,
      0,
    );
    void put(int anchor, List<double> box, String label, double score) {
      for (var i = 0; i < 4; i++) {
        values[i * anchors + anchor] = box[i];
      }
      values[(4 + localModelLabels.indexOf(label)) * anchors + anchor] = score;
    }

    put(0, [320, 160, 64, 32], 'Tomato', 0.8);
    put(1, [322, 161, 64, 32], 'Tomato', 0.3);
    put(2, [100, 100, 50, 50], 'Lemon', 0.05);

    final found = decodeDetections(
      values,
      LetterboxedPhoto(Float32List(0), 640, 320),
    );

    expect(found.single.label, 'Tomato');
    expect(found.single.isCertain, isTrue);
    expect(found.single.box!.xmin, closeTo(0.45, 0.001));
    expect(found.single.box!.ymin, closeTo(0.45, 0.001));
  });
}

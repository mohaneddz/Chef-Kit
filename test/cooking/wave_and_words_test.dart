import 'package:chefkit/domain/cooking/cooking_words.dart';
import 'package:chefkit/domain/cooking/wave_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026);
  DateTime at(int ms) => start.add(Duration(milliseconds: ms));

  test('counts one wave when the picture darkens and clears', () {
    final detector = WaveDetector();
    expect(detector.add(120, at(0)), isFalse);
    expect(detector.add(40, at(100)), isFalse);
    expect(detector.add(118, at(400)), isTrue);
  });

  test('ignores a light being switched off', () {
    final detector = WaveDetector()..add(120, at(0));
    detector.add(40, at(100));
    detector.add(40, at(2000));
    expect(detector.add(42, at(2100)), isFalse);
  });

  test('explains the cooking words in a step', () {
    expect(wordsExplainedIn('Simmer for 10 minutes.', 'en'), hasLength(1));
    expect(wordsExplainedIn('Serve warm.', 'en'), isEmpty);
  });
}

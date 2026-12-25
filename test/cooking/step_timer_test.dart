import 'package:chefkit/domain/cooking/step_timer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads the waiting time from a step', () {
    expect(timerIn('Bake for 25 minutes.'), const Duration(minutes: 25));
    expect(timerIn('Simmer 10-15 min.'), const Duration(minutes: 15));
    expect(timerIn('Laisser 2 heures au frais.'), const Duration(hours: 2));
    expect(timerIn('اطه لمدة 7 دقائق'), const Duration(minutes: 7));
    expect(timerIn('Add 2 cups of water.'), isNull);
  });
}

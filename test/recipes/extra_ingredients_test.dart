import 'dart:io';

import 'package:chefkit/domain/repositories/ingredients/extra_ingredients.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every added ingredient has a known category and a unique name', () {
    final rows = extraIngredients.trim().split('\n').map((l) => l.split('|'));

    for (final row in rows) {
      expect(row, hasLength(5), reason: row.join('|'));
      expect(extraIngredientTypes, contains(row[3]), reason: row.first);
    }
    expect(rows.map((row) => row.first).toSet(), hasLength(rows.length));
  });

  test('every bundled picture an added ingredient names is in the assets', () {
    for (final line in extraIngredients.trim().split('\n')) {
      final picture = line.split('|').last;
      if (!picture.startsWith('@')) continue;
      final path = 'assets/images/ingredients/${picture.substring(1)}.webp';
      expect(File(path).existsSync(), isTrue, reason: path);
    }
  });
}

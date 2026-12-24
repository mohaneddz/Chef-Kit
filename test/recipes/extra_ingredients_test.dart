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
}

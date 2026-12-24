import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/mocks.dart';

void main() {
  group('lineUsesIngredient', () {
    test('finds a name inside a measured line, plural or not', () {
      expect(lineUsesIngredient('3 large eggs, beaten', 'Eggs'), isTrue);
      expect(lineUsesIngredient('2 ripe tomatoes', 'Tomato'), isTrue);
      expect(lineUsesIngredient('1 cup unsalted butter', 'Butter'), isTrue);
    });

    test('does not mistake a different ingredient for a pantry item', () {
      expect(lineUsesIngredient('1 cup peanut butter', 'Butter'), isFalse);
      expect(lineUsesIngredient('2 tbsp tomato paste', 'Tomato'), isFalse);
      expect(lineUsesIngredient('1 large eggplant', 'Eggs'), isFalse);
    });
  });

  test('rankByPantry honours the time limit and puts best matches first', () {
    final omelette = createTestRecipe(
      id: 'omelette',
      name: 'Omelette',
      prepTime: 5,
      cookTime: 5,
    ).copyWith(ingredients: ['2 eggs', '1 tbsp butter']);
    final cake = createTestRecipe(
      id: 'cake',
      name: 'Cake',
      prepTime: 20,
      cookTime: 60,
    ).copyWith(ingredients: ['4 eggs', 'butter']);
    final pasta = createTestRecipe(
      id: 'pasta',
      name: 'Pasta',
      prepTime: 5,
      cookTime: 10,
    ).copyWith(ingredients: ['pasta', '1 egg', 'cream']);
    final salad = createTestRecipe(
      id: 'salad',
      name: 'Salad',
      prepTime: 5,
      cookTime: 0,
    ).copyWith(ingredients: ['lettuce']);

    final ranked = rankByPantry(
      [pasta, cake, salad, omelette],
      ['Eggs', 'Butter'],
      maxMinutes: 30,
    );

    expect(ranked.map((r) => r.id), ['omelette', 'pasta']);
  });
}

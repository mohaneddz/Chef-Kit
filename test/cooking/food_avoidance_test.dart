import 'package:chefkit/domain/food_avoidance.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_level.dart';
import 'package:flutter_test/flutter_test.dart';

Recipe _recipe(List<String> ingredients, {int prep = 10, int steps = 3}) =>
    Recipe.fromJson({
      'recipe_id': '1',
      'recipe_name': 'Test',
      'recipe_ingredients': ingredients,
      'recipe_instructions': List.filled(steps, 'Cook.'),
      'recipe_prep_time': prep,
    });

void main() {
  test('hides dishes that name an avoided food', () {
    final omelette = _recipe(['3 eggs', '1 tbsp butter']);
    expect(suits(omelette, {}), isTrue);
    expect(suits(omelette, {AvoidedFood.eggs}), isFalse);
    expect(suits(omelette, {AvoidedFood.fish, AvoidedFood.nuts}), isTrue);
    expect(suits(_recipe(['peanut butter']), {AvoidedFood.dairy}), isTrue);
  });

  test('rates longer recipes as more work', () {
    expect(levelOf(_recipe(['1 egg'])), RecipeLevel.easy);
    expect(
      levelOf(_recipe(List.filled(12, 'x'), prep: 90, steps: 14)),
      RecipeLevel.takesCare,
    );
  });
}

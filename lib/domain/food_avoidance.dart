import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';

/// Food groups a household can choose not to see. Matching is by ingredient
/// name, so it is a convenience and not an allergy safeguard.
enum AvoidedFood {
  meat([
    'meat',
    'beef',
    'lamb',
    'veal',
    'steak',
    'sausage',
    'merguez',
    'mutton',
    'escalope',
    'meatball',
  ]),
  poultry(['chicken', 'turkey', 'duck']),
  fish([
    'fish',
    'tuna',
    'salmon',
    'sardine',
    'shrimp',
    'prawn',
    'anchovy',
    'cod',
    'crab',
  ]),
  eggs(['egg', 'mayonnaise']),
  dairy([
    'milk',
    'butter',
    'cheese',
    'cream',
    'yogurt',
    'buttermilk',
    'cheddar',
    'mozzarella',
    'parmesan',
    'feta',
  ]),
  nuts([
    'nut',
    'almond',
    'walnut',
    'pecan',
    'peanut',
    'pistachio',
    'hazelnut',
    'cashew',
  ]),
  gluten([
    'flour',
    'bread',
    'pasta',
    'noodle',
    'couscous',
    'semolina',
    'bulgur',
    'vermicelli',
    'tortilla',
    'pita',
    'wheat',
    'freekeh',
    'spaghetti',
  ]);

  final List<String> words;

  const AvoidedFood(this.words);
}

bool suits(Recipe recipe, Set<AvoidedFood> avoided) {
  if (avoided.isEmpty) return true;
  final lines = [
    recipe.name,
    ...recipe.ingredients,
    ...recipe.basicIngredients,
  ];
  return !avoided.any(
    (food) => food.words.any(
      (word) => lines.any((line) => lineUsesIngredient(line, word)),
    ),
  );
}

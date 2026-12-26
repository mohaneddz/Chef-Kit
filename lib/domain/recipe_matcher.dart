import 'package:chefkit/domain/models/recipe.dart';

class IngredientMatch {
  final List<String> owned;
  final List<String> missing;

  const IngredientMatch({required this.owned, required this.missing});

  int get total => owned.length + missing.length;
}

/// Words that turn a pantry name into a different ingredient, so "Butter" does
/// not count as "peanut butter".
const _differentWhenPrecededBy = {
  'butter': {'peanut', 'almond', 'apple', 'cocoa', 'pear'},
  'milk': {'coconut', 'almond', 'condensed', 'soy'},
  'cheese': {'cream'},
  'potato': {'sweet'},
  'sugar': {'brown', 'powdered'},
};

/// The same, for the word that follows: "Tomato" is not "tomato paste".
const _differentWhenFollowedBy = {
  'tomato': {'paste', 'sauce', 'soup'},
  'coconut': {'milk', 'oil', 'cream'},
  'almond': {'extract', 'butter', 'milk'},
  'peanut': {'butter', 'oil'},
  'bread': {'flour', 'crumb'},
  'egg': {'white', 'noodle'},
  'chicken': {'broth', 'stock'},
};

String _singular(String word) {
  if (word.length > 4 && word.endsWith('oes')) {
    return word.substring(0, word.length - 2);
  }
  if (word.length > 3 && word.endsWith('s') && !word.endsWith('ss')) {
    return word.substring(0, word.length - 1);
  }
  return word;
}

List<String> _words(String text) => text
    .toLowerCase()
    .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
    .where((word) => word.isNotEmpty)
    .map(_singular)
    .toList();

/// Whether a recipe line such as "3 large eggs" calls for [ingredientName].
bool lineUsesIngredient(String line, String ingredientName) {
  final lineWords = _words(line);
  final nameWords = _words(ingredientName);
  if (nameWords.isEmpty) return false;

  for (var start = 0; start + nameWords.length <= lineWords.length; start++) {
    final matches = Iterable<int>.generate(
      nameWords.length,
    ).every((offset) => lineWords[start + offset] == nameWords[offset]);
    if (!matches) continue;
    if (nameWords.length > 1) return true;

    final name = nameWords.single;
    final before = start > 0 ? lineWords[start - 1] : null;
    final after = start + 1 < lineWords.length ? lineWords[start + 1] : null;
    final isAnotherIngredient =
        (_differentWhenPrecededBy[name]?.contains(before) ?? false) ||
        (_differentWhenFollowedBy[name]?.contains(after) ?? false);
    if (!isAnotherIngredient) return true;
  }
  return false;
}

IngredientMatch matchIngredients(Recipe recipe, Iterable<String> pantry) {
  final lines = recipe.ingredients.isNotEmpty
      ? recipe.ingredients
      : recipe.basicIngredients;
  final owned = <String>[];
  final missing = <String>[];
  for (final line in lines) {
    final isOwned = pantry.any((name) => lineUsesIngredient(line, name));
    (isOwned ? owned : missing).add(line);
  }
  return IngredientMatch(owned: owned, missing: missing);
}

/// Recipes that use at least one pantry item and fit [maxMinutes], best first.
/// The weights are the ones used by the backend's cooking.py.
List<Recipe> rankByPantry(
  List<Recipe> recipes,
  Iterable<String> pantry, {
  int? maxMinutes,
}) {
  final scored = <({Recipe recipe, int score})>[];
  for (final recipe in recipes) {
    if (maxMinutes != null && recipe.totalMinutes > maxMinutes) continue;
    final match = matchIngredients(recipe, pantry);
    if (match.owned.isEmpty) continue;
    scored.add((
      recipe: recipe,
      score: match.owned.length * 5 - match.missing.length * 3,
    ));
  }
  scored.sort((a, b) => b.score.compareTo(a.score));
  return [for (final entry in scored) entry.recipe];
}

/// [recipes] with those that use more of the soon-to-spoil food first. Ties
/// keep their order.
List<Recipe> useSoonFirst(List<Recipe> recipes, Iterable<String> useSoon) {
  if (useSoon.isEmpty) return recipes;
  final scored = [
    for (final (index, recipe) in recipes.indexed)
      (
        recipe: recipe,
        index: index,
        uses: matchIngredients(recipe, useSoon).owned.length,
      ),
  ];
  scored.sort((a, b) => a.uses == b.uses ? a.index - b.index : b.uses - a.uses);
  return [for (final entry in scored) entry.recipe];
}

import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';

/// How much work a recipe asks for, judged from its length. An estimate.
enum RecipeLevel { easy, medium, takesCare }

RecipeLevel levelOf(Recipe recipe) {
  final ingredients = recipe.ingredients.isNotEmpty
      ? recipe.ingredients.length
      : recipe.basicIngredients.length;
  final active = recipe.prepTime;
  final work = recipe.instructions.length + ingredients;
  if (work <= 12 && active <= 30) return RecipeLevel.easy;
  if (work <= 20 && active <= 60) return RecipeLevel.medium;
  return RecipeLevel.takesCare;
}

String levelName(AppLocalizations l10n, RecipeLevel level) => switch (level) {
  RecipeLevel.easy => l10n.levelEasy,
  RecipeLevel.medium => l10n.levelMedium,
  RecipeLevel.takesCare => l10n.levelTakesCare,
};

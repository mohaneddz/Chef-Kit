import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';

/// The ways to browse recipes on Discovery, matched by the server's tags.
enum RecipeCategory {
  quick('< 30 Mins', '⏱️'),
  breakfast('Breakfast', '🍳'),
  chicken('Chicken', '🍗'),
  vegetables('Vegetable', '🥦'),
  desserts('Dessert', '🍰'),
  breads('Breads', '🥖'),
  healthy('Healthy', '🥗'),
  algerian('Algerian', '🍲'),
  asian('Asian', '🍜');

  const RecipeCategory(this.tag, this.emoji);

  final String tag;
  final String emoji;

  /// The categories that get their own row of recipes.
  static const shelves = [quick, breakfast, algerian, desserts, healthy];

  bool matches(Recipe recipe) =>
      recipe.tags.contains(tag) ||
      (this == quick && recipe.totalMinutes > 0 && recipe.totalMinutes <= 30);

  String label(AppLocalizations l10n) => switch (this) {
    quick => l10n.quickRecipes,
    breakfast => l10n.categoryBreakfast,
    chicken => l10n.categoryChicken,
    vegetables => l10n.categoryVegetables,
    desserts => l10n.categoryDesserts,
    breads => l10n.categoryBreads,
    healthy => l10n.categoryHealthy,
    algerian => l10n.categoryAlgerian,
    asian => l10n.categoryAsian,
  };
}

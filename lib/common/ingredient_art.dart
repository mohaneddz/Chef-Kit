import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/domain/repositories/ingredients/ingredient_repo.dart';

/// Finds bundled ingredient pictures for recipes that have no photo.
class IngredientArt {
  static List<({String name, String imagePath})> _pictures = const [];
  static final Map<String, List<String>> _byRecipe = {};

  static Future<void> warmUp() async {
    final rows = await IngredientsRepo.getInstance().getAllIngredients();
    _pictures = [
      for (final row in rows)
        if ('${row['image_path']}'.startsWith('assets/'))
          (name: '${row['name_en']}', imagePath: '${row['image_path']}'),
    ]..sort((a, b) => b.name.length.compareTo(a.name.length));
  }

  static List<String> forRecipe(Recipe recipe) =>
      _byRecipe[recipe.id] ??= _find(recipe);

  static List<String> _find(Recipe recipe) {
    final found = <String>{};
    for (final line in [recipe.name, ...recipe.ingredientLines]) {
      for (final picture in _pictures) {
        if (lineUsesIngredient(line, picture.name)) {
          found.add(picture.imagePath);
          break;
        }
      }
      if (found.length == 3) break;
    }
    return found.toList();
  }
}

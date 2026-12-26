import 'package:chefkit/common/constants.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chefkit/common/dish_photos.dart';
import 'package:chefkit/common/ingredient_art.dart';
import 'package:chefkit/common/stock_dish_photos.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:flutter/material.dart';

/// The recipe's photo. Without one, the bundled photo of its dish or else a
/// stock one for its dish type, and its main ingredients while neither can show.
class RecipeCover extends StatelessWidget {
  final Recipe recipe;

  const RecipeCover({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    final url = recipe.imageUrl;
    final fallback = _IngredientCover(recipe: recipe);
    final hasPhoto =
        url.startsWith('http') && !url.contains('via.placeholder.com');

    final asset = url.startsWith('assets/')
        ? url
        : hasPhoto
        ? null
        : dishPhotoFor(recipe.name);

    if (asset != null) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    // Cached, so a photo seen once still shows without a connection.
    return CachedNetworkImage(
      imageUrl: hasPhoto ? url : stockPhotoFor(recipe),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) => fallback,
      errorWidget: (_, _, _) => fallback,
    );
  }
}

class _IngredientCover extends StatelessWidget {
  final Recipe recipe;

  const _IngredientCover({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final pictures = IngredientArt.forRecipe(recipe);
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: context.isDarkTheme
                ? const [Color(0xFF3A2A26), Color(0xFF3A2326)]
                : const [Color(0xFFFFF1E4), Color(0xFFFFDDD3)],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (pictures.isEmpty) {
              return Center(
                child: Icon(
                  Icons.restaurant_menu,
                  size: constraints.biggest.shortestSide * 0.4,
                  color: context.brandText,
                ),
              );
            }
            final size = constraints.biggest.shortestSide * 0.62;
            return Center(
              child: SizedBox(
                width: size * (1 + 0.55 * (pictures.length - 1)),
                height: size,
                child: Stack(
                  children: [
                    for (final (index, path) in pictures.indexed)
                      PositionedDirectional(
                        start: size * 0.55 * index,
                        child: Image.asset(
                          path,
                          width: size,
                          height: size,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

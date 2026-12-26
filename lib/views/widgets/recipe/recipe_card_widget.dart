import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe/favorite_button.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:chefkit/domain/recipe_level.dart';
import 'package:flutter/material.dart';

/// Two-column grid whose rows grow with the user's text size.
SliverGridDelegate recipeGridDelegate(
  BuildContext context, {
  bool showsMatch = false,
}) {
  final textHeight = MediaQuery.textScalerOf(
    context,
  ).scale(showsMatch ? 116 : 92);
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    mainAxisExtent: 128 + 24 + textHeight,
  );
}

class RecipeCardWidget extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final VoidCallback? onFavoritePressed;
  final String? heroTag;

  /// For example "You have 4 of 9".
  final String? matchLabel;

  const RecipeCardWidget({
    super.key,
    required this.recipe,
    required this.onTap,
    this.onFavoritePressed,
    this.heroTag,
    this.matchLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final title = recipe.titleFor(Localizations.localeOf(context).languageCode);
    final cover = RecipeCover(recipe: recipe);

    return Material(
      color: context.cardSurface,
      elevation: context.isDarkTheme ? 0 : 3,
      shadowColor: const Color(0x331D1617),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 128,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  heroTag == null ? cover : Hero(tag: heroTag!, child: cover),
                  if (onFavoritePressed != null)
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: FavoriteButton(
                        recipeName: title,
                        isFavorite: recipe.isFavorite,
                        onPressed: onFavoritePressed!,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.3,
                        fontWeight: FontWeight.w700,
                        color: theme.textTheme.titleLarge?.color,
                      ),
                    ),
                    const Spacer(),
                    if (matchLabel != null)
                      _CardDetail(
                        icon: Icons.kitchen_outlined,
                        label: matchLabel!,
                        color: context.ownedText,
                      ),
                    if (recipe.totalMinutes > 0)
                      _CardDetail(
                        icon: Icons.timer_outlined,
                        label: formatDuration(l10n, recipe.totalMinutes),
                        color: context.mutedText,
                      ),
                    _CardDetail(
                      icon: Icons.signal_cellular_alt,
                      label: levelName(l10n, levelOf(recipe)),
                      color: context.mutedText,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardDetail extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _CardDetail({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

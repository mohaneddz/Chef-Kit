import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe/favorite_button.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:chefkit/views/widgets/wave_edge.dart';
import 'package:chefkit/domain/recipe_level.dart';
import 'package:flutter/material.dart';

const _photoHeight = 148.0;

/// Two-column grid whose rows grow with the user's text size.
SliverGridDelegate recipeGridDelegate(
  BuildContext context, {
  bool showsMatch = false,
}) {
  final textHeight = MediaQuery.textScalerOf(
    context,
  ).scale(showsMatch ? 98 : 74);
  return SliverGridDelegateWithMaxCrossAxisExtent(
    maxCrossAxisExtent: 240,
    crossAxisSpacing: 16,
    mainAxisSpacing: 16,
    mainAxisExtent: _photoHeight + 24 + textHeight,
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
      elevation: context.isDarkTheme ? 0 : 6,
      shadowColor: const Color(0x3DCF4A08),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: _photoHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  heroTag == null ? cover : Hero(tag: heroTag!, child: cover),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: WaveEdge(color: context.cardSurface),
                  ),
                  PositionedDirectional(
                    bottom: 16,
                    start: 8,
                    end: 8,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: _LevelBadge(levelOf(recipe)),
                    ),
                  ),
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

class _LevelBadge extends StatelessWidget {
  final RecipeLevel level;

  const _LevelBadge(this.level);

  @override
  Widget build(BuildContext context) {
    final colour = switch (level) {
      RecipeLevel.easy => const Color(0xFF17703A),
      RecipeLevel.medium => const Color(0xFFB8430A),
      RecipeLevel.takesCare => const Color(0xFFC9283A),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colour,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        child: Text(
          levelName(AppLocalizations.of(context)!, level),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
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

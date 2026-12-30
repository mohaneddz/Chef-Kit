import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_category.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:flutter/material.dart';

/// One recipe shown large, to rest the eye between the grids.
class TodaysPickCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const TodaysPickCard({super.key, required this.recipe, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      child: Material(
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RecipeCover(recipe: recipe),
                // Keeps the title readable over a pale photo.
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.center,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xE6000000)],
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 20,
                  end: 20,
                  bottom: 16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.todaysPick,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        recipe.titleFor(
                          Localizations.localeOf(context).languageCode,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A short piece of cooking advice that changes each day.
class CookingTipCard extends StatelessWidget {
  final DateTime date;

  const CookingTipCard({super.key, required this.date});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tips = [
      l10n.tipSalt,
      l10n.tipRest,
      l10n.tipHotPan,
      l10n.tipRead,
      l10n.tipHerbs,
    ];
    return _Banner(
      icon: Icons.lightbulb_outline,
      title: l10n.tipOfTheDay,
      message: tips[date.difference(DateTime(2026)).inDays % tips.length],
    );
  }
}

/// Opens a recipe at random, for when nothing on the page appeals.
class SurpriseCard extends StatelessWidget {
  final VoidCallback onTap;

  const SurpriseCard({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return _Banner(
      icon: Icons.casino_outlined,
      title: l10n.surpriseMe,
      message: l10n.surpriseMeHint,
      onTap: onTap,
    );
  }
}

/// The categories as large tiles, a way out of scrolling.
class CategoryTiles extends StatelessWidget {
  final ValueChanged<RecipeCategory> onSelected;

  const CategoryTiles({super.key, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDarkTheme;
    return SizedBox(
      height: 120,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: RecipeCategory.values.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = RecipeCategory.values[index];
          return SizedBox(
            width: 120,
            child: Semantics(
              button: true,
              child: Material(
                color: isDark
                    ? const Color(0xFF3A2326)
                    : const Color(0xFFFFDDE0),
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelected(category),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        ExcludeSemantics(
                          child: Text(
                            category.emoji,
                            style: const TextStyle(fontSize: 32),
                          ),
                        ),
                        Flexible(
                          child: Text(
                            category.label(l10n),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final VoidCallback? onTap;

  const _Banner({
    required this.icon,
    required this.title,
    required this.message,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    return Semantics(
      button: onTap != null,
      child: Material(
        color: isDark ? const Color(0xFF33261D) : const Color(0xFFFFE6D2),
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              spacing: 16,
              children: [
                ExcludeSemantics(
                  child: Icon(icon, size: 32, color: context.brandText),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(message, style: TextStyle(color: context.mutedText)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

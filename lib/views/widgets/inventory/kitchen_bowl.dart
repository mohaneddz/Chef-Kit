import 'dart:math';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/local_recipe_catalogue.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:flutter/material.dart';

/// The pantry gathered in a bowl, with a ring for how close the best recipe is.
/// Tapping it asks what can be cooked.
class KitchenBowl extends StatefulWidget {
  /// The owned ingredients, newest last.
  final List<Map<String, String>> items;
  final VoidCallback onTap;

  const KitchenBowl({super.key, required this.items, required this.onTap});

  @override
  State<KitchenBowl> createState() => _KitchenBowlState();
}

class _KitchenBowlState extends State<KitchenBowl> {
  static const _shownAtMost = 7;
  static const _size = 184.0;
  static const _pictureSize = 54.0;

  /// A recipe missing this many lines or fewer counts as close.
  static const _closeWithin = 2;

  late final Future<List<Recipe>> _recipes = const LocalRecipeCatalogue()
      .load();

  /// Where each picture sits, from the middle of the bowl.
  static Offset _spot(int index, int count) {
    if (count == 1) return Offset.zero;
    final ring = count > 5 ? count - 1 : count;
    if (index >= ring) return Offset.zero;
    final angle = 2 * pi * index / ring - pi / 2;
    final radius = count < 4 ? 30.0 : 48.0;
    return Offset(cos(angle), sin(angle)) * radius;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    context.watchAvoidedFoods();
    final shown = widget.items.reversed.take(_shownAtMost).toList();
    final pantry = [for (final item in widget.items) item['key']!];

    return FutureBuilder<List<Recipe>>(
      future: _recipes,
      builder: (context, snapshot) {
        var ready = 0;
        var close = 0;
        var best = 0.0;
        for (final recipe in context.suitable(snapshot.data ?? const [])) {
          final match = matchIngredients(recipe, pantry);
          if (match.owned.isEmpty) continue;
          if (match.missing.isEmpty) {
            ready++;
          } else if (match.missing.length <= _closeWithin) {
            close++;
          }
          best = max(best, match.owned.length / match.total);
        }
        final summary = l10n.bowlSummary(ready, close);

        return Semantics(
          button: true,
          label: '${l10n.bowlLabel(widget.items.length)}. $summary',
          excludeSemantics: true,
          onTap: widget.onTap,
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                children: [
                  SizedBox.square(
                    dimension: _size,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          margin: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: context.isDarkTheme
                                  ? [context.brandTint, context.brandTint]
                                  : const [
                                      Colors.white,
                                      Color(0xFFFFF0E6),
                                      Color(0xFFFFDCC8),
                                    ],
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x33FE4C5A),
                                blurRadius: 24,
                                offset: Offset(0, 8),
                              ),
                            ],
                          ),
                        ),
                        SizedBox.expand(
                          child: CircularProgressIndicator(
                            value: best,
                            strokeWidth: 7,
                            color: AppColors.red600,
                            backgroundColor: context.brandTint,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        for (final (index, item) in shown.indexed)
                          Transform.translate(
                            offset: _spot(index, shown.length),
                            child: Floating(
                              key: ValueKey(item['key']),
                              phase: index * 0.19,
                              child: SizedBox.square(
                                dimension: _pictureSize,
                                child: IngredientPicture(item['imageUrl']!),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    summary,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

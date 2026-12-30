import 'dart:math';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:flutter/material.dart';

/// The chosen ingredients gathered in a bowl, with a ring that turns while
/// recipes are being found.
class KitchenBowl extends StatelessWidget {
  final List<String> pictures;

  const KitchenBowl({super.key, required this.pictures});

  static const _shownAtMost = 7;
  static const _size = 184.0;
  static const _pictureSize = 54.0;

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
    final shown = pictures.take(_shownAtMost).toList();

    return ExcludeSemantics(
      child: SizedBox.square(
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
                // A full, still ring when the user asked for less movement.
                value: MediaQuery.disableAnimationsOf(context) ? 1 : null,
                strokeWidth: 7,
                color: AppColors.red600,
                backgroundColor: context.brandTint,
                strokeCap: StrokeCap.round,
              ),
            ),
            for (final (index, picture) in shown.indexed)
              Transform.translate(
                offset: _spot(index, shown.length),
                child: Floating(
                  phase: index * 0.19,
                  child: SizedBox.square(
                    dimension: _pictureSize,
                    child: IngredientPicture(picture),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

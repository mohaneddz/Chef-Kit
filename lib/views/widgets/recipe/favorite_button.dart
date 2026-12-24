import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';

import 'package:chefkit/l10n/app_localizations.dart';

/// Heart toggle with a 48 dp target and a spoken label.
class FavoriteButton extends StatelessWidget {
  final String recipeName;
  final bool isFavorite;
  final VoidCallback onPressed;

  const FavoriteButton({
    super.key,
    required this.recipeName,
    required this.isFavorite,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return IconButton(
      onPressed: onPressed,
      tooltip: isFavorite
          ? l10n.unsaveRecipe(recipeName)
          : l10n.saveRecipe(recipeName),
      icon: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: context.cardSurface.withValues(alpha: 0.92),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFavorite ? Icons.favorite : Icons.favorite_border,
          size: 20,
          color: isFavorite
              ? context.brandText
              : Theme.of(context).iconTheme.color,
        ),
      ),
    );
  }
}

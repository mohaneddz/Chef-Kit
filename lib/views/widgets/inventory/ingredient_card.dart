import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A tile that is one large toggle: tap to add or remove from the kitchen.
class IngredientCard extends StatelessWidget {
  final String imageUrl;
  final String ingredientName;
  final String ingredientType;
  final bool isOwned;
  final VoidCallback onPressed;

  const IngredientCard({
    super.key,
    required this.imageUrl,
    required this.ingredientName,
    required this.ingredientType,
    required this.isOwned,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accent = isOwned ? context.ownedText : context.mutedText;
    return Semantics(
      button: true,
      toggled: isOwned,
      label: isOwned
          ? l10n.removeIngredientNamed(ingredientName)
          : l10n.addIngredientNamed(ingredientName),
      excludeSemantics: true,
      onTap: onPressed,
      child: Material(
        color: context.cardSurface,
        elevation: context.isDarkTheme ? 0 : 3,
        shadowColor: const Color(0x33CF4A08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: isOwned
              ? BorderSide(color: context.ownedText, width: 2)
              : BorderSide(color: Theme.of(context).dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Icon(
                    isOwned ? Icons.check_circle : Icons.add_circle_outline,
                    size: 22,
                    color: accent,
                  ),
                ),
                Expanded(
                  child: AnimatedScale(
                    scale: isOwned ? 1.12 : 1,
                    duration: MediaQuery.disableAnimationsOf(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 280),
                    curve: Curves.easeOutBack,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          colors: [
                            AppColors.orange.withValues(alpha: 0.22),
                            AppColors.orange.withValues(alpha: 0),
                          ],
                        ),
                      ),
                      child: SizedBox.expand(
                        child: IngredientPicture(imageUrl),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  ingredientName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.titleLarge?.color,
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

/// A bundled picture, or the emoji of an `emoji:` entry.
class IngredientPicture extends StatelessWidget {
  final String source;

  const IngredientPicture(this.source, {super.key});

  @override
  Widget build(BuildContext context) {
    if (source.startsWith('emoji:')) {
      return FittedBox(child: Text(source.substring(6)));
    }
    return Image.asset(
      source,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => FittedBox(
        child: Icon(Icons.restaurant, size: 40, color: context.mutedText),
      ),
    );
  }
}

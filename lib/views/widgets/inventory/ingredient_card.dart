import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/ingredient_categories.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// A tile that is one large toggle: tap to add or remove from the kitchen.
class IngredientCard extends StatelessWidget {
  final String imageUrl;
  final String ingredientName;

  /// The English category name, which picks the corner mark.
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
    final category = IngredientCategory.of(ingredientType);
    final categoryColour = category.colourIn(context);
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
        shadowColor: AppColors.warmShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: isOwned
              ? BorderSide(color: context.brandText, width: 2)
              : BorderSide(color: Theme.of(context).dividerColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Stack(
            fit: StackFit.expand,
            children: [
              PositionedDirectional(
                bottom: 0,
                end: 0,
                child: CustomPaint(
                  painter: _CornerWave(
                    colour: categoryColour.withValues(alpha: 0.16),
                    isRtl: Directionality.of(context) == TextDirection.rtl,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(30, 8, 9, 7),
                    child: Icon(category.icon, size: 16, color: categoryColour),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8),
                child: Stack(
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 12),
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
                        ),
                        const SizedBox(height: 6),
                        // Room for two lines on every tile, so pictures line up.
                        SizedBox(
                          height: MediaQuery.textScalerOf(context).scale(32),
                          child: Center(
                            child: Text(
                              ingredientName,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.2,
                                fontWeight: FontWeight.w600,
                                color: Theme.of(
                                  context,
                                ).textTheme.titleLarge?.color,
                              ),
                            ),
                          ),
                        ),
                        // Keeps a long name clear of the corner mark.
                        const SizedBox(height: 14),
                      ],
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: Opacity(
                        opacity: isOwned ? 1 : 0,
                        child: Icon(
                          Icons.check_circle,
                          size: 22,
                          color: context.brandText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A soft swell rising into the bottom end corner.
class _CornerWave extends CustomPainter {
  final Color colour;
  final bool isRtl;

  const _CornerWave({required this.colour, required this.isRtl});

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final Size(width: w, height: h) = size;
    canvas.drawPath(
      Path()
        ..moveTo(0, h)
        ..cubicTo(w * 0.5, h, w * 0.4, h * 0.12, w, 0)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = colour,
    );
  }

  @override
  bool shouldRepaint(_CornerWave old) =>
      old.colour != colour || old.isRtl != isRtl;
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

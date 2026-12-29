import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Open Doodles drawings (CC0, opendoodles.com) in assets/images/states.
enum StateArt {
  offline('laying'),
  failed('clumsy'),
  nothingFound('sitting'),
  emptyKitchen('unboxing'),
  noFavourites('loving'),
  noRecipes('reading'),
  emptyShopping('strolling'),
  noNotifications('meditating'),
  camera('selfie'),
  done('jumping'),
  signIn('swinging');

  const StateArt(this.file);

  final String file;

  String get asset => 'assets/images/states/$file.svg';
}

/// Shared layout for empty, error and "sign in first" states: what happened,
/// why, and the next step.
class StateMessage extends StatelessWidget {
  final StateArt art;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Quieter alternatives, shown under the main action.
  final Map<String, VoidCallback> otherActions;

  const StateMessage({
    super.key,
    required this.art,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.otherActions = const {},
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StateDrawing(art),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: theme.textTheme.titleLarge?.color,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 8),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.45,
                  color: context.mutedText,
                ),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onAction,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(160, 48),
                ),
                child: Text(actionLabel!),
              ),
            ],
            for (final MapEntry(key: label, value: onPressed)
                in otherActions.entries)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TextButton(
                  onPressed: onPressed,
                  style: TextButton.styleFrom(
                    foregroundColor: context.brandText,
                    minimumSize: const Size(160, 48),
                  ),
                  child: Text(label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// A drawing repainted in the app's colours, over a soft orange glow.
class StateDrawing extends StatelessWidget {
  final StateArt art;
  final double width;

  const StateDrawing(this.art, {super.key, this.width = 240});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              AppColors.orange.withValues(alpha: isDark ? 0.16 : 0.22),
              AppColors.orange.withValues(alpha: 0),
            ],
          ),
        ),
        child: SvgPicture(
          SvgAssetLoader(
            art.asset,
            colorMapper: _BrandInk(
              ink: isDark
                  ? AppColors.creamTint.withValues(alpha: 0.82)
                  : AppColors.browmpod.withValues(alpha: 0.88),
              accent: AppColors.red600,
            ),
          ),
          width: width,
          height: width * 0.75,
        ),
      ),
    );
  }
}

/// The drawings use black for linework and one pink for the accent.
@immutable
class _BrandInk extends ColorMapper {
  final Color ink;
  final Color accent;

  const _BrandInk({required this.ink, required this.accent});

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color.toARGB32()) {
    0xFF000000 => ink,
    0xFFFF5678 => accent,
    _ => color,
  };

  // The loader caches by mapper, so equal colours must compare equal.
  @override
  bool operator ==(Object other) =>
      other is _BrandInk && other.ink == ink && other.accent == accent;

  @override
  int get hashCode => Object.hash(ink, accent);
}

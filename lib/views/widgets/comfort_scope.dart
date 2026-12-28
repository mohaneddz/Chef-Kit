import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:flutter/material.dart';

/// Applies the user's comfort choices to everything below it.
class ComfortScope extends StatelessWidget {
  final Comfort comfort;
  final Widget child;

  const ComfortScope({super.key, required this.comfort, required this.child});

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final theme = Theme.of(context);
    final ink = theme.brightness == Brightness.dark
        ? Colors.white
        : Colors.black;

    return MediaQuery(
      data: media.copyWith(
        textScaler: comfort.textSize == TextSize.normal
            ? media.textScaler
            : TextScaler.linear(
                media.textScaler.scale(1) * comfort.textSize.factor,
              ),
        highContrast: media.highContrast || comfort.hasHighContrast,
        disableAnimations: media.disableAnimations || comfort.hasLessMovement,
      ),
      child: Theme(
        data: theme.copyWith(
          dividerColor: comfort.hasHighContrast ? ink : null,
          colorScheme: comfort.hasHighContrast
              ? theme.colorScheme.copyWith(outline: ink, outlineVariant: ink)
              : null,
          pageTransitionsTheme: comfort.hasLessMovement
              ? const PageTransitionsTheme(
                  builders: {
                    TargetPlatform.android: _NoTransition(),
                    TargetPlatform.iOS: _NoTransition(),
                  },
                )
              : null,
        ),
        child: child,
      ),
    );
  }
}

class _NoTransition extends PageTransitionsBuilder {
  const _NoTransition();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

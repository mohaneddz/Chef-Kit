import 'dart:math';

import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';

/// The warm coral and peach glow behind a screen.
class BrandBackdrop extends StatelessWidget {
  final Widget child;

  const BrandBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final strength = context.isDarkTheme ? 0.16 : 0.2;
    Widget glow(Alignment centre, Color colour, Widget? child) => DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: centre,
          radius: 1.1,
          colors: [
            colour.withValues(alpha: strength),
            colour.withValues(alpha: 0),
          ],
        ),
      ),
      child: child,
    );

    return glow(
      const Alignment(-1, -1),
      AppColors.red600,
      glow(const Alignment(1.1, -0.5), AppColors.orange, child),
    );
  }
}

/// Bobs its child for a few seconds after it appears, then rests.
class Floating extends StatelessWidget {
  final Widget child;

  /// Where in the bob this one starts, so neighbours move out of step.
  final double phase;

  const Floating({super.key, required this.child, this.phase = 0});

  static const _bobs = 3;
  static const _height = 6.0;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 4800),
      child: child,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(
          0,
          sin((t * _bobs + phase) * 2 * pi) * _height * sin(t * pi),
        ),
        child: child,
      ),
    );
  }
}

/// Fades and lifts its child into place, later for a higher [order].
class Rise extends StatelessWidget {
  final Widget child;
  final int order;

  const Rise({super.key, required this.child, this.order = 0});

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final delay = min(order, 6) * 60;
    final total = 320 + delay;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(delay / total, 1, curve: Curves.easeOutBack),
      child: child,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0, 1),
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
    );
  }
}

/// A heading whose last word carries the brand gradient.
class AccentTitle extends StatelessWidget {
  final String text;
  final double size;
  final TextAlign textAlign;

  /// Whether the accented last word starts a new line.
  final bool isStacked;

  const AccentTitle(
    this.text, {
    super.key,
    this.size = 26,
    this.textAlign = TextAlign.start,
    this.isStacked = false,
  });

  @override
  Widget build(BuildContext context) {
    final cut = text.lastIndexOf(' ') + 1;
    final colours = context.isDarkTheme
        ? const [AppColors.red600, AppColors.orange]
        : const [AppColors.red600, AppColors.orange];
    final style = TextStyle(
      fontSize: size,
      height: 1.2,
      fontWeight: FontWeight.w800,
      color: Theme.of(context).textTheme.titleLarge?.color,
    );
    final painter = Paint()
      ..shader = LinearGradient(
        colors: colours,
      ).createShader(Rect.fromLTWH(0, 0, size * 10, size));

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: text.substring(0, cut)),
          if (isStacked && cut > 0) const TextSpan(text: '\n'),
          TextSpan(
            text: text.substring(cut),
            style: TextStyle(
              inherit: false,
              fontFamily: 'Outfit',
              fontFamilyFallback: Theme.of(
                context,
              ).textTheme.bodyMedium?.fontFamilyFallback,
              fontSize: size,
              height: 1.2,
              fontWeight: FontWeight.w800,
              textBaseline: TextBaseline.alphabetic,
              foreground: painter,
            ),
          ),
        ],
      ),
      style: style,
      textAlign: textAlign,
    );
  }
}

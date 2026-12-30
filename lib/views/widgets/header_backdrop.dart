import 'dart:math';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum HeaderArt { kitchenShelf, skillet, recipeBook, chefHat }

/// Lays a drawing in whatever width the title leaves free, or drops it.
class HeaderTitle extends StatelessWidget {
  final HeaderArt art;
  final Widget child;

  const HeaderTitle({super.key, required this.art, required this.child});

  static const _narrowest = 72.0;
  static const _widest = 128.0;
  static const _gap = 12.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, header) => Row(
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: header.maxWidth),
            child: child,
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, free) {
                final width = min(free.maxWidth - _gap, _widest);
                if (width < _narrowest) return const SizedBox.shrink();
                return Align(
                  alignment: AlignmentDirectional.centerEnd,
                  heightFactor: 1,
                  child: Floating(
                    child: Opacity(
                      opacity: context.isDarkTheme ? 0.6 : 0.8,
                      child: SvgPicture.asset(
                        'assets/images/header/${art.name}.svg',
                        width: width,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// The brand glow with soft hills that sway for a moment, then rest.
class HeaderBackdrop extends StatelessWidget {
  const HeaderBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    final strength = context.isDarkTheme ? 0.12 : 0.1;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return BrandBackdrop(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 4800),
        curve: Curves.easeInOut,
        builder: (context, t, _) => ClipRect(
          child: CustomPaint(
            painter: _Hills(sway: t, strength: strength, isRtl: isRtl),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _Hills extends CustomPainter {
  final double sway;
  final double strength;
  final bool isRtl;

  const _Hills({
    required this.sway,
    required this.strength,
    required this.isRtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (isRtl) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    _hill(canvas, size, AppColors.orange, 0.62, 0.16, sway * 2 * pi);
    _hill(canvas, size, AppColors.red600, 0.8, 0.12, 2 - sway * 2 * pi);
  }

  void _hill(
    Canvas canvas,
    Size size,
    Color colour,
    double level,
    double swell,
    double phase,
  ) {
    final path = Path()..moveTo(0, size.height);
    for (var x = 0.0; x <= size.width + 8; x += 8) {
      final wave = sin(x / size.width * 1.5 * pi + phase);
      path.lineTo(x, size.height * (level + swell * wave));
    }
    path
      ..lineTo(size.width + 8, size.height)
      ..close();
    // Fades out at the bottom, so the header melts into the page.
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colour.withValues(alpha: strength),
            colour.withValues(alpha: 0),
          ],
          stops: const [0.45, 1],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Hills old) =>
      old.sway != sway || old.strength != strength || old.isRtl != isRtl;
}

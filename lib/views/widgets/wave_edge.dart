import 'package:flutter/material.dart';

/// A soft wave that carries a panel's colour up into the picture above it.
/// Place it along the bottom of the picture.
class WaveEdge extends StatelessWidget {
  final Color color;
  final double height;

  const WaveEdge({super.key, required this.color, this.height = 20});

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(double.infinity, height),
    painter: _WavePainter(color),
  );
}

class _WavePainter extends CustomPainter {
  final Color color;

  const _WavePainter(this.color);

  /// One wave across the width, [lift] pixels higher than the front one.
  Path _wave(Size size, double lift) {
    final w = size.width;
    final h = size.height;
    return Path()
      ..moveTo(0, h * 0.55 - lift)
      ..cubicTo(
        w * 0.22,
        -h * 0.1 - lift,
        w * 0.38,
        h - lift,
        w * 0.62,
        h * 0.7 - lift,
      )
      ..cubicTo(
        w * 0.8,
        h * 0.45 - lift,
        w * 0.9,
        h * 0.1 - lift,
        w,
        h * 0.3 - lift,
      )
      // Past the bottom edge, so no hairline shows between picture and panel.
      ..lineTo(w, h + 1)
      ..lineTo(0, h + 1)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..drawPath(
        _wave(size, size.height * 0.3),
        Paint()..color = color.withValues(alpha: 0.45),
      )
      ..drawPath(_wave(size, 0), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.color != color;
}

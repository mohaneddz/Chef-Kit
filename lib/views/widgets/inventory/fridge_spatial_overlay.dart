import 'dart:ui' as ui;

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The photo with each recognised ingredient outlined and labelled in place.
/// Labels are spread out so none hides another, with a line back to its box.
class FridgeSpatialOverlay extends StatefulWidget {
  final Uint8List photo;
  final List<DetectedIngredient> detections;
  final String? focusedId;
  final String lang;
  final bool isScanning;
  final ValueChanged<String>? onTapLabel;

  const FridgeSpatialOverlay({
    super.key,
    required this.photo,
    required this.lang,
    this.detections = const [],
    this.focusedId,
    this.isScanning = false,
    this.onTapLabel,
  });

  @override
  State<FridgeSpatialOverlay> createState() => _FridgeSpatialOverlayState();
}

class _FridgeSpatialOverlayState extends State<FridgeSpatialOverlay>
    with SingleTickerProviderStateMixin {
  late final _beam = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  Size? _photoSize;

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateBeam();
  }

  @override
  void didUpdateWidget(FridgeSpatialOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo != widget.photo) _measure();
    _updateBeam();
  }

  void _updateBeam() {
    if (widget.isScanning && !MediaQuery.disableAnimationsOf(context)) {
      if (!_beam.isAnimating) _beam.repeat(reverse: true);
    } else {
      _beam.stop();
    }
  }

  Future<void> _measure() async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(widget.photo);
      final codec = await ui.instantiateImageCodecFromBuffer(buffer);
      // The decoded frame is already rotated upright, unlike the raw header.
      final image = (await codec.getNextFrame()).image;
      final size = Size(image.width.toDouble(), image.height.toDouble());
      image.dispose();
      if (mounted) setState(() => _photoSize = size);
    } catch (_) {
      // Without a size the photo still shows, only the boxes are left out.
    }
  }

  @override
  void dispose() {
    _beam.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: ColoredBox(
        color: const Color(0xFF141414),
        child: InteractiveViewer(
          maxScale: 4,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final area = constraints.biggest;
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.memory(
                    widget.photo,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    excludeFromSemantics: true,
                  ),
                  if (_photoSize case final size?)
                    ..._annotations(context, _photoRect(size, area), area),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  static Rect _photoRect(Size photo, Size area) => Alignment.center.inscribe(
    applyBoxFit(BoxFit.contain, photo, area).destination,
    Offset.zero & area,
  );

  List<Widget> _annotations(BuildContext context, Rect photo, Size area) {
    if (widget.isScanning) {
      return [
        AnimatedBuilder(
          animation: _beam,
          builder: (_, _) =>
              CustomPaint(painter: _BeamPainter(photo, _beam.value)),
        ),
      ];
    }

    final marks = [
      for (final item in widget.detections)
        if (item.boxes.isNotEmpty)
          (
            item: item,
            text: item.boxes.length > 1
                ? '${item.nameIn(widget.lang)} ×${item.boxes.length}'
                : item.nameIn(widget.lang),
            boxes: [
              for (final box in item.boxes)
                Rect.fromLTRB(
                  photo.left + box.xmin * photo.width,
                  photo.top + box.ymin * photo.height,
                  photo.left + box.xmax * photo.width,
                  photo.top + box.ymax * photo.height,
                ),
            ],
          ),
    ];

    final style = DefaultTextStyle.of(context).style.merge(
      const TextStyle(
        color: Colors.white,
        fontSize: 12,
        height: 1.2,
        fontWeight: FontWeight.w600,
        fontFamily: 'Poppins',
      ),
    );
    final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
    final direction = Directionality.of(context);
    final labels = placeLabels(
      anchors: [for (final mark in marks) mark.boxes.first],
      sizes: [
        for (final mark in marks)
          () {
            final painter = TextPainter(
              text: TextSpan(text: mark.text, style: style),
              textDirection: direction,
              textScaler: scaler,
              maxLines: 1,
            )..layout();
            final size = Size(
              painter.width.ceilToDouble() + 38,
              painter.height + 12,
            );
            painter.dispose();
            return Size(size.width.clamp(0, area.width - 8), size.height);
          }(),
      ],
      area: area,
    );

    return [
      CustomPaint(
        painter: _BoxPainter([
          for (final (index, mark) in marks.indexed)
            (
              boxes: mark.boxes,
              label: labels[index],
              color: _accent(mark.item),
              isFocused: mark.item.id == widget.focusedId,
              isDashed: mark.item.needsCheck,
            ),
        ]),
      ),
      for (final (index, mark) in marks.indexed)
        Positioned.fromRect(
          rect: labels[index],
          child: Semantics(
            button: true,
            label: mark.text,
            excludeSemantics: true,
            onTap: () => widget.onTapLabel?.call(mark.item.id),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onTapLabel?.call(mark.item.id),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: mark.item.id == widget.focusedId
                      ? AppColors.brandDeep
                      : const Color(0xE6141414),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _accent(mark.item), width: 1.5),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    spacing: 4,
                    children: [
                      Icon(
                        _icon(mark.item),
                        size: 14,
                        color: mark.item.id == widget.focusedId
                            ? Colors.white
                            : _accent(mark.item),
                      ),
                      Expanded(
                        child: Text(
                          mark.text,
                          style: style,
                          textScaler: scaler,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
    ];
  }

  static Color _accent(DetectedIngredient item) {
    if (item.isOwned) return const Color(0xFFCBD5E1);
    if (item.needsCheck) return const Color(0xFFFFB35C);
    return item.isSelected ? const Color(0xFF4ADE80) : const Color(0xFFCBD5E1);
  }

  static IconData _icon(DetectedIngredient item) {
    if (item.isOwned) return Icons.kitchen_outlined;
    if (item.needsCheck && !item.isSelected) return Icons.help_outline;
    return item.isSelected ? Icons.check_circle : Icons.circle_outlined;
  }
}

/// Finds a spot for each label near its box. Labels never cover each other, and
/// avoid the food itself while there is free space, such as beside the photo.
@visibleForTesting
List<Rect> placeLabels({
  required List<Rect> anchors,
  required List<Size> sizes,
  required Size area,
}) {
  const margin = 4.0;
  final placed = <int, Rect>{};
  final order = [for (var i = 0; i < anchors.length; i++) i]
    ..sort((a, b) => anchors[a].top.compareTo(anchors[b].top));

  for (final index in order) {
    final anchor = anchors[index];
    final size = sizes[index];
    double clampX(double x) => x.clamp(
      margin,
      (area.width - size.width - margin).clamp(margin, double.infinity),
    );
    final columns = {
      clampX(anchor.left),
      clampX(anchor.right - size.width),
      clampX(anchor.right + 12),
      clampX(anchor.left - size.width - 12),
      margin,
      clampX(area.width),
    };
    final preferredY = anchor.top - size.height - margin;

    Rect? best;
    var bestDistance = double.infinity;
    final lastY = area.height - size.height - margin;
    for (var y = margin; y <= lastY; y += 4) {
      for (final x in columns) {
        final spot = Offset(x, y) & size;
        if (placed.values.any(spot.inflate(2).overlaps)) continue;
        var distance = (y - preferredY).abs() + (x - anchor.left).abs() * 0.5;
        for (final box in anchors) {
          final hidden = spot.intersect(box);
          if (hidden.width > 0 && hidden.height > 0) distance += 200;
        }
        if (distance < bestDistance) {
          bestDistance = distance;
          best = spot;
        }
      }
    }
    placed[index] = best ?? Offset(clampX(anchor.left), margin) & size;
  }
  return [for (var i = 0; i < anchors.length; i++) placed[i]!];
}

typedef _Mark = ({
  List<Rect> boxes,
  Rect label,
  Color color,
  bool isFocused,
  bool isDashed,
});

class _BoxPainter extends CustomPainter {
  final List<_Mark> marks;

  _BoxPainter(this.marks);

  @override
  void paint(Canvas canvas, Size size) {
    for (final mark in marks) {
      final stroke = Paint()
        ..color = mark.color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = mark.isFocused ? 3.5 : 2;
      final anchor = mark.boxes.first;
      if (!mark.label.inflate(8).overlaps(anchor)) {
        final from = Offset(
          anchor.center.dx.clamp(mark.label.left, mark.label.right),
          anchor.center.dy.clamp(mark.label.top, mark.label.bottom),
        );
        final to = Offset(
          from.dx.clamp(anchor.left, anchor.right),
          from.dy.clamp(anchor.top, anchor.bottom),
        );
        canvas.drawLine(from, to, stroke);
      }
      for (final box in mark.boxes) {
        final shape = RRect.fromRectAndRadius(box, const Radius.circular(8));
        if (mark.isFocused) {
          canvas.drawRRect(
            shape,
            Paint()..color = mark.color.withValues(alpha: 0.25),
          );
        }
        if (!mark.isDashed) {
          canvas.drawRRect(shape, stroke);
          continue;
        }
        for (final metric in (Path()..addRRect(shape)).computeMetrics()) {
          for (var at = 0.0; at < metric.length; at += 11) {
            canvas.drawPath(metric.extractPath(at, at + 6), stroke);
          }
        }
      }
    }
  }

  @override
  bool shouldRepaint(_BoxPainter oldDelegate) =>
      !listEquals(oldDelegate.marks, marks);
}

class _BeamPainter extends CustomPainter {
  final Rect photo;
  final double progress;

  _BeamPainter(this.photo, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final y = photo.top + photo.height * progress;
    final glow = Rect.fromLTRB(photo.left, y - 28, photo.right, y + 28);
    const color = AppColors.brandSoft;
    canvas
      ..clipRect(photo)
      ..drawRect(
        glow,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: 0),
              color.withValues(alpha: 0.35),
              color.withValues(alpha: 0),
            ],
          ).createShader(glow),
      )
      ..drawLine(
        Offset(photo.left, y),
        Offset(photo.right, y),
        Paint()
          ..color = color
          ..strokeWidth = 2.5,
      );
  }

  @override
  bool shouldRepaint(_BeamPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.photo != photo;
}

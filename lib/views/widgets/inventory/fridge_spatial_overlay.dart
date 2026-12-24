import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:flutter/material.dart';

/// Displays a captured fridge photo with spatially aligned 2D bounding boxes
/// and tappable floating ingredient chips (AR-style 2D overlay).
class FridgeSpatialOverlay extends StatefulWidget {
  final Uint8List imageBytes;
  final List<DetectedIngredient> detections;
  final String? selectedDetectionId;
  final String langCode;
  final bool isScanning;
  final ValueChanged<String>? onTapDetection;

  const FridgeSpatialOverlay({
    super.key,
    required this.imageBytes,
    required this.detections,
    required this.langCode,
    this.selectedDetectionId,
    this.isScanning = false,
    this.onTapDetection,
  });

  @override
  State<FridgeSpatialOverlay> createState() => _FridgeSpatialOverlayState();
}

class _FridgeSpatialOverlayState extends State<FridgeSpatialOverlay>
    with SingleTickerProviderStateMixin {
  Size? _imageSize;
  late final AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    _decodeImageSize();
  }

  @override
  void didUpdateWidget(covariant FridgeSpatialOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.imageBytes != widget.imageBytes) {
      _imageSize = null;
      _decodeImageSize();
    }
  }

  Future<void> _decodeImageSize() async {
    try {
      final codec = await ui.instantiateImageCodec(widget.imageBytes);
      final frame = await codec.getNextFrame();
      if (!mounted) return;
      setState(() {
        _imageSize = Size(
          frame.image.width.toDouble(),
          frame.image.height.toDouble(),
        );
      });
    } catch (_) {
      // Fallback to container aspect if decoding fails
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        color: const Color(0xFF141414),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final containerSize = Size(
              constraints.maxWidth,
              constraints.maxHeight,
            );
            final imgRect = _computeFittedImageRect(
              _imageSize ?? containerSize,
              containerSize,
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                Image.memory(
                  widget.imageBytes,
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
                if (widget.isScanning)
                  AnimatedBuilder(
                    animation: _scanController,
                    builder: (context, _) {
                      final beamY =
                          imgRect.top + imgRect.height * _scanController.value;
                      return CustomPaint(
                        painter: _ScanBeamPainter(
                          imageRect: imgRect,
                          beamY: beamY,
                        ),
                      );
                    },
                  ),
                if (!widget.isScanning && widget.detections.isNotEmpty) ...[
                  CustomPaint(
                    painter: _BoundingBoxesPainter(
                      imageRect: imgRect,
                      detections: widget.detections,
                      selectedId: widget.selectedDetectionId,
                    ),
                  ),
                  ..._buildInteractiveLabels(imgRect),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Rect _computeFittedImageRect(Size imageSize, Size containerSize) {
    if (imageSize.width <= 0 ||
        imageSize.height <= 0 ||
        containerSize.width <= 0 ||
        containerSize.height <= 0) {
      return Offset.zero & containerSize;
    }
    final fitted = applyBoxFit(BoxFit.contain, imageSize, containerSize);
    final dstSize = fitted.destination;
    final dx = (containerSize.width - dstSize.width) / 2;
    final dy = (containerSize.height - dstSize.height) / 2;
    return Rect.fromLTWH(dx, dy, dstSize.width, dstSize.height);
  }

  List<Widget> _buildInteractiveLabels(Rect imgRect) {
    final widgets = <Widget>[];
    for (final det in widget.detections) {
      if (det.boxes.isEmpty) continue;
      final primaryBox = det.boxes.first;
      final left = imgRect.left + primaryBox.xmin * imgRect.width;
      final top = imgRect.top + primaryBox.ymin * imgRect.height;
      final boxWidth = primaryBox.width * imgRect.width;
      final boxHeight = primaryBox.height * imgRect.height;

      final isFocused = det.id == widget.selectedDetectionId;
      final Color accent = _accentFor(det, isFocused);

      // Tappable transparent hit target over the bounding box itself
      widgets.add(
        Positioned(
          left: left,
          top: top,
          width: boxWidth.clamp(28.0, imgRect.width),
          height: boxHeight.clamp(28.0, imgRect.height),
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => widget.onTapDetection?.call(det.id),
            child: const SizedBox.expand(),
          ),
        ),
      );

      // Floating spatial pill anchored near top-left of the box
      final pillTop = (top - 24).clamp(
        imgRect.top + 4,
        (imgRect.bottom - 26).clamp(imgRect.top + 4, double.infinity),
      );
      final pillLeft = left.clamp(
        imgRect.left + 4,
        (imgRect.right - 120).clamp(imgRect.left + 4, double.infinity),
      );

      final pct = (det.confidence * 100).round();
      final countSuffix = det.instanceCount > 1 ? ' ×${det.instanceCount}' : '';
      final labelText = '${det.displayName(widget.langCode)}$countSuffix';

      widgets.add(
        Positioned(
          left: pillLeft,
          top: pillTop,
          child: GestureDetector(
            onTap: () => widget.onTapDetection?.call(det.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: accent.withOpacity(isFocused ? 0.96 : 0.88),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.white.withOpacity(isFocused ? 0.95 : 0.5),
                  width: isFocused ? 1.5 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.35),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    det.isAlreadyInInventory
                        ? Icons.inventory_2_outlined
                        : det.isUncertain
                        ? Icons.help_outline
                        : (det.isSelected
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked),
                    size: 12,
                    color: Colors.white,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '$labelText · $pct%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  static Color _accentFor(DetectedIngredient det, bool isFocused) {
    if (isFocused) return AppColors.red600;
    if (det.isAlreadyInInventory) return const Color(0xFF64748B);
    if (det.isUncertain) return AppColors.orange;
    if (!det.isSelected) return const Color(0xFF6B7280);
    return AppColors.success1;
  }
}

class _BoundingBoxesPainter extends CustomPainter {
  final Rect imageRect;
  final List<DetectedIngredient> detections;
  final String? selectedId;

  _BoundingBoxesPainter({
    required this.imageRect,
    required this.detections,
    required this.selectedId,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final det in detections) {
      final isFocused = det.id == selectedId;
      final color = _FridgeSpatialOverlayState._accentFor(det, isFocused);

      final fillPaint = Paint()
        ..color = color.withOpacity(isFocused ? 0.22 : 0.10)
        ..style = PaintingStyle.fill;

      final borderPaint = Paint()
        ..color = color.withOpacity(isFocused ? 1.0 : 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isFocused ? 2.6 : 1.8;

      final cornerPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = isFocused ? 3.5 : 2.6
        ..strokeCap = StrokeCap.round;

      for (final box in det.boxes) {
        final rect = Rect.fromLTRB(
          imageRect.left + box.xmin * imageRect.width,
          imageRect.top + box.ymin * imageRect.height,
          imageRect.left + box.xmax * imageRect.width,
          imageRect.top + box.ymax * imageRect.height,
        );
        final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(8));
        canvas.drawRRect(rrect, fillPaint);

        if (det.isUncertain) {
          _drawDashedRect(canvas, rect, borderPaint);
        } else {
          canvas.drawRRect(rrect, borderPaint);
        }

        // AR-style corner bracket accents
        final cLen = (rect.shortestSide * 0.22).clamp(6.0, 16.0);
        // Top-left
        canvas.drawLine(rect.topLeft, rect.topLeft + Offset(cLen, 0), cornerPaint);
        canvas.drawLine(rect.topLeft, rect.topLeft + Offset(0, cLen), cornerPaint);
        // Top-right
        canvas.drawLine(rect.topRight, rect.topRight + Offset(-cLen, 0), cornerPaint);
        canvas.drawLine(rect.topRight, rect.topRight + Offset(0, cLen), cornerPaint);
        // Bottom-left
        canvas.drawLine(rect.bottomLeft, rect.bottomLeft + Offset(cLen, 0), cornerPaint);
        canvas.drawLine(rect.bottomLeft, rect.bottomLeft + Offset(0, -cLen), cornerPaint);
        // Bottom-right
        canvas.drawLine(rect.bottomRight, rect.bottomRight + Offset(-cLen, 0), cornerPaint);
        canvas.drawLine(rect.bottomRight, rect.bottomRight + Offset(0, -cLen), cornerPaint);
      }
    }
  }

  void _drawDashedRect(Canvas canvas, Rect rect, Paint paint) {
    const dash = 6.0;
    const gap = 4.0;
    void drawEdge(Offset start, Offset end) {
      final total = (end - start).distance;
      if (total <= 0) return;
      final dir = (end - start) / total;
      double d = 0;
      while (d < total) {
        final next = (d + dash).clamp(0.0, total);
        canvas.drawLine(start + dir * d, start + dir * next, paint);
        d += dash + gap;
      }
    }

    drawEdge(rect.topLeft, rect.topRight);
    drawEdge(rect.topRight, rect.bottomRight);
    drawEdge(rect.bottomRight, rect.bottomLeft);
    drawEdge(rect.bottomLeft, rect.topLeft);
  }

  @override
  bool shouldRepaint(covariant _BoundingBoxesPainter oldDelegate) {
    return oldDelegate.detections != detections ||
        oldDelegate.selectedId != selectedId ||
        oldDelegate.imageRect != imageRect;
  }
}

class _ScanBeamPainter extends CustomPainter {
  final Rect imageRect;
  final double beamY;

  _ScanBeamPainter({required this.imageRect, required this.beamY});

  @override
  void paint(Canvas canvas, Size size) {
    final glowRect = Rect.fromLTRB(
      imageRect.left,
      (beamY - 28).clamp(imageRect.top, imageRect.bottom),
      imageRect.right,
      (beamY + 28).clamp(imageRect.top, imageRect.bottom),
    );
    final shader = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [
        AppColors.red600.withOpacity(0.0),
        AppColors.red600.withOpacity(0.32),
        AppColors.red600.withOpacity(0.0),
      ],
    ).createShader(glowRect);

    canvas.drawRect(glowRect, Paint()..shader = shader);
    canvas.drawLine(
      Offset(imageRect.left, beamY),
      Offset(imageRect.right, beamY),
      Paint()
        ..color = AppColors.red600
        ..strokeWidth = 2.4,
    );
  }

  @override
  bool shouldRepaint(covariant _ScanBeamPainter oldDelegate) {
    return oldDelegate.beamY != beamY || oldDelegate.imageRect != imageRect;
  }
}

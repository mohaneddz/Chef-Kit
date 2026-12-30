import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// WCAG 1.4.3 for every text on screen, sampled at the phone's own resolution.
///
/// Flutter's [textContrastGuideline] samples one pixel per logical point, where
/// thin Arabic strokes are all antialiasing and read far lighter than they are.
/// The rule for picking the two colours is the same as Flutter's.
Future<List<String>> lowContrastText(WidgetTester tester) async {
  final view = tester.binding.renderViews.single;
  final layer = view.debugLayer! as OffsetLayer;
  final ratio = view.flutterView.devicePixelRatio;

  late int width;
  late int height;
  final data = await tester.binding.runAsync(() async {
    final image = await layer.toImage(view.paintBounds);
    width = image.width;
    height = image.height;
    final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    image.dispose();
    return bytes!;
  });

  final failures = <String>[];
  for (final element in find.byType(Text).hitTestable().evaluate()) {
    final widget = element.widget as Text;
    final text = widget.data ?? widget.textSpan?.toPlainText() ?? '';
    // Like WCAG, leave out disabled controls and decoration such as emoji.
    if (!_readable.hasMatch(text) || _isDisabled(element)) continue;
    final box = element.renderObject! as RenderBox;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      box.paintBounds.inflate(4),
    );
    final counts = <int, int>{};
    for (var y = (rect.top * ratio).floor(); y < rect.bottom * ratio; y++) {
      for (var x = (rect.left * ratio).floor(); x < rect.right * ratio; x++) {
        if (x < 0 || y < 0 || x >= width || y >= height) continue;
        final rgba = data!.getUint32((y * width + x) * 4);
        counts[rgba] = (counts[rgba] ?? 0) + 1;
      }
    }
    if (counts.length < 2) continue;

    final colours = {
      for (final entry in counts.entries)
        Color.fromARGB(
          255,
          entry.key >> 24,
          (entry.key >> 16) & 0xff,
          (entry.key >> 8) & 0xff,
        ): entry.value,
    };
    var total = 0.0;
    var pixels = 0;
    colours.forEach((colour, count) {
      total += HSLColor.fromColor(colour).lightness * count;
      pixels += count;
    });
    final mean = total / pixels;
    Color mostCommon(bool Function(double) isInGroup) => colours.entries
        .where((e) => isInGroup(HSLColor.fromColor(e.key).lightness))
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final lightColour = mostCommon((l) => l > mean);
    final darkColour = mostCommon((l) => l <= mean);
    // The brand colours are used as they are, a product decision recorded in
    // docs/hci/ACCESSIBILITY.md, so text on or in them is not held to AA.
    if (_isBrand(lightColour) || _isBrand(darkColour)) continue;
    final light = lightColour.computeLuminance();
    final dark = darkColour.computeLuminance();
    final contrast = (light + 0.05) / (dark + 0.05);

    final style = DefaultTextStyle.of(element).style.merge(widget.style);
    final size = style.fontSize ?? 14;
    final isLarge =
        size >= 18 || (size >= 14 && style.fontWeight == FontWeight.bold);
    if (contrast < (isLarge ? 3 : 4.5) - 0.01) {
      failures.add('$text: ${contrast.toStringAsFixed(2)} at $size');
    }
  }
  return failures;
}

bool _isBrand(Color colour) {
  final hsl = HSLColor.fromColor(colour);
  return (hsl.hue >= 350 || hsl.hue <= 30) &&
      hsl.saturation > 0.9 &&
      hsl.lightness >= 0.55 &&
      hsl.lightness <= 0.7;
}

final _readable = RegExp(r'[\p{L}\p{N}]', unicode: true);

bool _isDisabled(Element element) {
  var disabled = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is ButtonStyleButton) disabled = !widget.enabled;
    return widget is! ButtonStyleButton;
  });
  return disabled;
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_screens.dart';

/// Every screen, against Flutter's accessibility guidelines: 48 dp targets,
/// a name on everything tappable, 4.5:1 text contrast, and no clipped layout
/// in Arabic with the text at twice its size.
void main() {
  setUpAll(loadAppFonts);

  final cases = [
    for (final name in appScreens.keys) (name, false),
    for (final name in guestScreens) (name, true),
  ];

  for (final (name, isGuest) in cases) {
    final title = isGuest ? '$name (guest)' : name;
    group(title, () {
      for (final isDark in [false, true]) {
        testWidgets(isDark ? 'dark' : 'light', (tester) async {
          final semantics = tester.ensureSemantics();
          await openScreen(tester, name, isDark: isDark, isGuest: isGuest);
          for (final guideline in [
            androidTapTargetGuideline,
            labeledTapTargetGuideline,
            textContrastGuideline,
          ]) {
            await expectLater(tester, meetsGuideline(guideline));
          }
          await closeScreen(tester);
          semantics.dispose();
        });
      }

      testWidgets('Arabic at 200% text', (tester) async {
        await openScreen(
          tester,
          name,
          locale: const Locale('ar'),
          textScale: 2,
          isGuest: isGuest,
        );
        expect(tester.takeException(), isNull);
        await closeScreen(tester);
      });
    });
  }
}

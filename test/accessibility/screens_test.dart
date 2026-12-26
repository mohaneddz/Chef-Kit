import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_screens.dart';
import '../helpers/phone_contrast.dart';

/// Every screen, against Flutter's accessibility guidelines: 48 dp targets,
/// a name on everything tappable, 4.5:1 text contrast, and no clipped layout
/// in Arabic with the text at twice its size. Each is checked in Arabic too.
Future<void> checkGuidelines(
  WidgetTester tester,
  String name, {
  required bool isDark,
  required bool isGuest,
  Locale locale = const Locale('en'),
}) async {
  final semantics = tester.ensureSemantics();
  await openScreen(
    tester,
    name,
    isDark: isDark,
    isGuest: isGuest,
    locale: locale,
  );
  final isArabic = locale.languageCode == 'ar';
  for (final guideline in [
    androidTapTargetGuideline,
    labeledTapTargetGuideline,
    if (!isArabic) textContrastGuideline,
  ]) {
    await expectLater(tester, meetsGuideline(guideline));
  }
  if (isArabic) expect(await lowContrastText(tester), isEmpty);
  await closeScreen(tester);
  semantics.dispose();
}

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
          await checkGuidelines(tester, name, isDark: isDark, isGuest: isGuest);
        });
      }

      for (final isDark in [false, true]) {
        testWidgets(isDark ? 'Arabic dark' : 'Arabic light', (tester) async {
          await checkGuidelines(
            tester,
            name,
            isDark: isDark,
            isGuest: isGuest,
            locale: const Locale('ar'),
          );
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

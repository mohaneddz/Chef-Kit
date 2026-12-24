// Draws the app's screens to PNG files, without a phone:
//   flutter test test/helpers/render_screens.dart --update-goldens
//     [--dart-define=SCREENS=scanner,profile]
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_screens.dart';

const _only = String.fromEnvironment('SCREENS');
const _folder = '../../build/screens';

void main() {
  setUpAll(loadAppFonts);

  final variants = {
    'light': (const Locale('en'), false, 1.0),
    'arabicDark': (const Locale('ar'), true, 1.0),
    'large': (const Locale('fr'), false, 1.6),
  };
  final names = _only.isEmpty ? appScreens.keys : _only.split(',');

  for (final name in names) {
    for (final MapEntry(key: variant, value: (locale, isDark, scale))
        in variants.entries) {
      testWidgets('$name $variant', (tester) async {
        debugDisableShadows = false;
        final key = GlobalKey();
        Future<void> capture(String suffix) async {
          await loadPictures(tester);
          while (tester.takeException() != null) {}
          await expectLater(
            find.byKey(key),
            matchesGoldenFile('$_folder/$name${suffix}_$variant.png'),
          );
        }

        await openScreen(
          tester,
          name,
          locale: locale,
          isDark: isDark,
          textScale: scale,
          key: key,
        );
        await capture('');
        if (name == 'scanner') {
          await tester.tap(find.byType(TextButton).last);
          for (var i = 0; i < 4; i++) {
            await loadPictures(tester);
          }
          await capture('Review');
          await tester.tap(find.byType(ElevatedButton).last);
          await tester.pump(const Duration(milliseconds: 500));
          await capture('Done');
        }
        await closeScreen(tester);
        debugDisableShadows = true;
      });
    }
  }
}

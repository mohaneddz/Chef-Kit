import 'package:chefkit/common/constants.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every text style falls back to Tajawal for Arabic', () {
    for (final theme in [lightTheme, darkTheme]) {
      final styles = {
        'headline': theme.textTheme.headlineMedium,
        'title': theme.textTheme.titleLarge,
        'body': theme.textTheme.bodyMedium,
        'label': theme.textTheme.labelLarge,
        'app bar': theme.appBarTheme.titleTextStyle,
        'button': theme.elevatedButtonTheme.style?.textStyle?.resolve({}),
      };
      for (final MapEntry(key: name, value: style) in styles.entries) {
        expect(style?.fontFamilyFallback, contains('Tajawal'), reason: name);
      }
    }
  });
}

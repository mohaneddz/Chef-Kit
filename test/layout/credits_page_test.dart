import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/profile/credits_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('credits name the drawings and lead to the licences', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreditsPage(),
      ),
    );

    expect(find.textContaining('Pablo Stanley'), findsOneWidget);
    await tester.tap(find.text('Open-source licences'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LicensePage), findsOneWidget);
  });
}

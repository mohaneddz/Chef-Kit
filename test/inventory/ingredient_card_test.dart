import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpCard(
    WidgetTester tester, {
    required bool isOwned,
    VoidCallback? onPressed,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 120,
              height: 150,
              child: IngredientCard(
                imageUrl: 'assets/images/ingredients/tomato.png',
                ingredientName: 'Tomato',
                ingredientType: 'Vegetable',
                isOwned: isOwned,
                onPressed: onPressed ?? () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the whole tile adds the ingredient', (tester) async {
    var presses = 0;
    await pumpCard(tester, isOwned: false, onPressed: () => presses++);

    await tester.tap(find.text('Tomato'));
    expect(presses, 1);
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
  });

  testWidgets('tells screen readers what a tap will do', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCard(tester, isOwned: true);

    expect(find.bySemanticsLabel('Remove Tomato'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    handle.dispose();
  });
}

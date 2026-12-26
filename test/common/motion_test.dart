import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/comfort_scope.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _child = SizedBox(key: ValueKey('food'), width: 40, height: 40);

Widget _app(Widget child, {bool lessMovement = false}) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  builder: (context, app) => ComfortScope(
    comfort: Comfort(hasLessMovement: lessMovement),
    child: app!,
  ),
  home: Scaffold(body: Center(child: child)),
);

double _top(WidgetTester tester) =>
    tester.getTopLeft(find.byKey(const ValueKey('food'))).dy;

double _opacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find.ancestor(
        of: find.byKey(const ValueKey('food')),
        matching: find.byType(Opacity),
      ),
    )
    .opacity;

Widget _card({required bool isOwned}) => SizedBox(
  width: 140,
  height: 180,
  child: IngredientCard(
    imageUrl: 'emoji:🍅',
    ingredientName: 'Tomato',
    ingredientType: 'vegetable',
    isOwned: isOwned,
    onPressed: () {},
  ),
);

double _scale(WidgetTester tester) => tester
    .widget<ScaleTransition>(
      find.descendant(
        of: find.byType(AnimatedScale),
        matching: find.byType(ScaleTransition),
      ),
    )
    .scale
    .value;

void main() {
  testWidgets('floating food bobs, then comes to rest', (tester) async {
    await tester.pumpWidget(_app(const Floating(child: _child)));
    final start = _top(tester);

    await tester.pump(const Duration(milliseconds: 600));
    expect((_top(tester) - start).abs(), greaterThan(1));

    await tester.pumpAndSettle();
    expect(_top(tester), moreOrLessEquals(start, epsilon: 0.01));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('cards rise into place, later ones after earlier ones', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const Rise(order: 3, child: _child)));
    final below = _top(tester);
    expect(_opacity(tester), 0);

    await tester.pump(const Duration(milliseconds: 150));
    expect(_opacity(tester), 0, reason: 'still waiting for its turn');

    await tester.pumpAndSettle();
    expect(_opacity(tester), 1);
    expect(below - _top(tester), moreOrLessEquals(24, epsilon: 0.01));
  });

  testWidgets('an added ingredient bounces past its size and back', (
    tester,
  ) async {
    await tester.pumpWidget(_app(_card(isOwned: false)));
    await tester.pumpWidget(_app(_card(isOwned: true)));

    var largest = 0.0;
    for (var frame = 0; frame < 28; frame++) {
      await tester.pump(const Duration(milliseconds: 10));
      if (_scale(tester) > largest) largest = _scale(tester);
    }
    await tester.pumpAndSettle();

    expect(largest, greaterThan(1.125));
    expect(_scale(tester), moreOrLessEquals(1.12, epsilon: 0.001));
  });

  testWidgets('Less movement holds everything still', (tester) async {
    await tester.pumpWidget(
      _app(const Rise(child: Floating(child: _child)), lessMovement: true),
    );
    final start = _top(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(_top(tester), start);
    expect(tester.binding.hasScheduledFrame, isFalse);

    await tester.pumpWidget(_app(_card(isOwned: false), lessMovement: true));
    await tester.pumpAndSettle();
    await tester.pumpWidget(_app(_card(isOwned: true), lessMovement: true));
    await tester.pump(const Duration(milliseconds: 1));
    expect(_scale(tester), 1.12);
  });
}

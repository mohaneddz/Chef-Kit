import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> _item(String en) => {
  'key': en,
  'name_en': en,
  'name_fr': en,
  'name_ar': en,
  'type_en': 'Test',
  'imageUrl': '',
};

void main() {
  testWidgets('sample demo -> review -> confirm adds to inventory', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.reset);

    final inv = InventoryBloc();
    inv.emit(inv.state.copyWith(
      browse: ['Tomato', 'Lemon', 'Carrot', 'Cheddar Cheese', 'Eggs', 'Milk'].map(_item).toList(),
    ));

    await tester.pumpWidget(
      BlocProvider.value(
        value: inv,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FridgeScannerPage(skipCameraInit: true),
        ),
      ),
    );
    await tester.pump();

    expect(find.byKey(const Key('scanner_sample_demo_btn')), findsOneWidget);
    expect(find.byKey(const Key('scanner_pick_gallery_btn')), findsOneWidget);

    await tester.tap(find.byKey(const Key('scanner_sample_demo_btn')));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const Key('scanner_confirm_add_btn')), findsOneWidget);
    expect(find.textContaining('Uncertain'), findsWidgets);

    await tester.tap(find.byKey(const Key('scanner_confirm_add_btn')));
    await tester.pump();
    await tester.pump();

    expect(find.byKey(const Key('scanner_discover_recipes_btn')), findsOneWidget);
    final keys = inv.state.available.map((e) => e['key']).toSet();
    expect(keys, containsAll(['Tomato', 'Lemon', 'Carrot', 'Cheddar Cheese']));
    // uncertain items (Eggs, Milk) must NOT be auto-added
    expect(keys.contains('Eggs'), isFalse);
    expect(keys.contains('Milk'), isFalse);
  });
}

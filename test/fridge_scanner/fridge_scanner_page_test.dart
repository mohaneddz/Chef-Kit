import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fridge_scanner_test.dart' show kitchen;

const _permissions = MethodChannel('flutter.baseflow.com/permissions/methods');

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<InventoryBloc> open(
    WidgetTester tester,
    PermissionStatus camera,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _permissions,
      (call) async => call.method == 'requestPermissions'
          ? {Permission.camera.value: camera.index}
          : camera.index,
    );
    final inventory = kitchen(owned: ['Milk']);
    await tester.pumpWidget(
      BlocProvider.value(
        value: inventory,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const FridgeScannerPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return inventory;
  }

  testWidgets('sample photo to kitchen, unsure items left out', (tester) async {
    final inventory = await open(tester, PermissionStatus.denied);
    expect(find.text('Allow camera'), findsOneWidget);

    await tester.tap(find.text('Try a sample photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('No scan was run'), findsOneWidget);
    expect(find.text('Not sure, please check'), findsOneWidget);
    expect(find.text('Already in your kitchen'), findsOneWidget);

    await tester.tap(find.text('Add 4 to my kitchen'));
    await tester.pumpAndSettle();
    expect(find.text('4 ingredients added'), findsOneWidget);
    final keys = inventory.state.available.map((item) => item['key']);
    expect(keys, containsAll(['Tomato', 'Lemon', 'Carrot', 'Cheddar Cheese']));
    expect(keys, isNot(contains('Eggs')));
  });

  testWidgets('a wrong ingredient can be changed', (tester) async {
    await open(tester, PermissionStatus.denied);
    await tester.tap(find.text('Try a sample photo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Change Tomato'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ketch');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ketchup'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Change Ketchup'), findsOneWidget);
    expect(find.byTooltip('Change Tomato'), findsNothing);
  });

  testWidgets('a blocked camera leads to settings', (tester) async {
    await open(tester, PermissionStatus.permanentlyDenied);
    expect(find.text('Open settings'), findsOneWidget);
    expect(find.text('Choose a photo'), findsOneWidget);
  });

  testWidgets('back leaves the review before the scanner', (tester) async {
    await open(tester, PermissionStatus.denied);
    await tester.tap(find.text('Try a sample photo'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Try a sample photo'), findsOneWidget);
  });
}

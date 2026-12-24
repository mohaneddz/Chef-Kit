// Generates documentation screenshots of the scanner UI.
// Run: flutter test test/fridge_scanner/screenshots_test.dart --update-goldens
import 'dart:io';

import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _loadFont(String family, String path) async {
  final bytes = File(path).readAsBytesSync();
  final loader = FontLoader(family)
    ..addFont(Future.value(ByteData.view(bytes.buffer)));
  await loader.load();
}

Map<String, String> _item(String en, String type) => {
  'key': en,
  'name_en': en,
  'name_fr': en,
  'name_ar': en,
  'type_en': type,
  'imageUrl': '',
};

void main() {
  testWidgets('capture screenshots', (tester) async {
    await _loadFont('Poppins', 'assets/fonts/Poppins/Poppins-Regular.ttf');
    await _loadFont('LeagueSpartan', 'assets/fonts/LeagueSpartan/LeagueSpartan-Regular.ttf');
    await _loadFont('MaterialIcons', r'C:\Users\Mohaned\AppData\Local\Flutter\bin\cache\artifacts\material_fonts\materialicons-regular.otf');
    await _loadFont('packages/lucide_icons/Lucide', r'C:\Users\Mohaned\AppData\Local\Pub\Cache\hosted\pub.dev\lucide_icons-0.257.0\assets\lucide.ttf');
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    final inv = InventoryBloc();
    inv.emit(inv.state.copyWith(
      browse: [
        _item('Tomato', 'Vegetables'),
        _item('Lemon', 'Fruits'),
        _item('Carrot', 'Vegetables'),
        _item('Cheddar Cheese', 'Dairy'),
        _item('Eggs', 'Protein'),
        _item('Milk', 'Dairy'),
      ],
      available: [_item('Milk', 'Dairy')],
    ));

    final key = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: key,
        child: BlocProvider.value(
          value: inv,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const FridgeScannerPage(skipCameraInit: true),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(find.byKey(key), matchesGoldenFile('../../docs/hci/ar/screenshots/01_entry_no_camera.png'));

    await tester.tap(find.byKey(const Key('scanner_sample_demo_btn')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(() async {
      final data = await rootBundle.load('assets/images/sample_fridge.jpg');
      final ctx = tester.element(find.byType(FridgeScannerPage));
      await precacheImage(MemoryImage(data.buffer.asUint8List()), ctx);
    });
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(find.byKey(key), matchesGoldenFile('../../docs/hci/ar/screenshots/02_analyzing.png'));

    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(find.byKey(key), matchesGoldenFile('../../docs/hci/ar/screenshots/03_review_overlay.png'));

    await tester.tap(find.byKey(const Key('scanner_confirm_add_btn')));
    await tester.pump();
    await tester.pump();
    await expectLater(find.byKey(key), matchesGoldenFile('../../docs/hci/ar/screenshots/04_confirmed.png'));
  });
}

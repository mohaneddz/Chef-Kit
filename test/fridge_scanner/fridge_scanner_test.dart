import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_cubit.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/domain/fridge_scanner/ingredient_normalizer.dart';
import 'package:chefkit/domain/repositories/ingredients/extra_ingredients.dart';
import 'package:chefkit/views/widgets/inventory/fridge_spatial_overlay.dart';
import 'package:flutter/widgets.dart' show Offset, Rect, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';

Map<String, String> ingredient(String name) => {
  'key': name,
  'name_en': name,
  'name_fr': name,
  'name_ar': name,
  'type_en': 'Test',
  'imageUrl': 'emoji:🥕',
};

final catalog = [
  'Tomato',
  'Eggs',
  'Milk',
  'Cheddar Cheese',
  'Bell Pepper',
  'Ketchup',
  'Tomato Paste',
  'Carrot',
  'Orange',
  'Lemon',
].map(ingredient).toList();

final photo = Uint8List(1);

class _FakeVision implements FridgeVisionService {
  final Future<List<RawIngredientDetection>> Function() scan;

  _FakeVision(this.scan);

  _FakeVision.finds(List<String> labels)
    : this(
        () async => [
          for (final label in labels)
            RawIngredientDetection(label: label, isCertain: true),
        ],
      );

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) async => FridgeScanResult(
    detections: IngredientNormalizer.normalizeAndGroup(
      rawDetections: await scan(),
      catalog: catalog,
      existingInventoryKeys: existingInventoryKeys,
    ),
  );
}

InventoryBloc kitchen({List<String> owned = const []}) {
  final inventory = InventoryBloc();
  // ignore: invalid_use_of_visible_for_testing_member, invalid_use_of_protected_member
  inventory.emit(
    inventory.state.copyWith(
      available: [
        for (final item in catalog)
          if (owned.contains(item['key'])) item,
      ],
      browse: [
        for (final item in catalog)
          if (!owned.contains(item['key'])) item,
      ],
    ),
  );
  return inventory;
}

String geminiBody(String text) => jsonEncode({
  'candidates': [
    {
      'content': {
        'parts': [
          {'text': 'thinking [1]', 'thought': true},
          {'text': text},
        ],
      },
    },
  ],
});

Matcher failsWith(FridgeVisionErrorCode code) => throwsA(
  isA<FridgeVisionException>().having((error) => error.code, 'code', code),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  String? match(String label) =>
      IngredientNormalizer.matchCatalogItem(label, catalog)?['key'];

  group('matching labels to ingredients', () {
    test('handles plurals, synonyms and packaging words', () {
      expect(match('tomatoes'), 'Tomato');
      expect(match('Skim milk jug'), 'Milk');
      expect(match('capsicum'), 'Bell Pepper');
      expect(match('heinz tomato ketchup bottle'), 'Ketchup');
    });

    test('prefers the most specific ingredient', () {
      expect(match('tomato paste'), 'Tomato Paste');
    });

    test('does not mistake a product for the ingredient in its name', () {
      expect(match('orange juice'), isNull);
      expect(match('carrot cake'), isNull);
      expect(match('spaceship'), isNull);
    });

    test('merges repeats and only ticks what is certain and new', () {
      const box = NormalizedBoundingBox(ymin: 0, xmin: 0, ymax: 1, xmax: 1);
      final rows = IngredientNormalizer.normalizeAndGroup(
        rawDetections: const [
          RawIngredientDetection(label: 'Milk', isCertain: true),
          RawIngredientDetection(label: 'Eggs', isCertain: false),
          RawIngredientDetection(label: 'mystery', isCertain: true),
          RawIngredientDetection(label: 'Tomato', isCertain: true, box: box),
          RawIngredientDetection(label: 'tomatoes', isCertain: false, box: box),
        ],
        catalog: catalog,
        existingInventoryKeys: {'Milk'},
      );
      expect(rows.map((row) => row.rawLabel), [
        'Tomato',
        'Eggs',
        'mystery',
        'Milk',
      ]);
      expect(rows.first.boxes, hasLength(2));
      expect(rows.map((row) => row.isSelected), [true, false, false, false]);
      expect(rows.last.isOwned, isTrue);
    });

    test('every ingredient ChefKit added resolves to itself', () {
      final names = [
        for (final row in extraIngredients.trim().split('\n'))
          row.split('|').first,
      ];
      final added = names.map(ingredient).toList();
      for (final name in names) {
        expect(
          IngredientNormalizer.matchCatalogItem(name, added)?['key'],
          name,
        );
      }
    });
  });

  group('Gemini', () {
    GeminiFridgeVisionService service(
      http.Response Function(http.Request) reply, {
      String? key = 'test',
    }) => GeminiFridgeVisionService(
      httpClient: MockClient((request) async => reply(request)),
      apiKeyProvider: () async => key,
    );

    Future<FridgeScanResult> scan(GeminiFridgeVisionService service) =>
        service.analyzeImage(
          imageBytes: photo,
          catalog: catalog,
          existingInventoryKeys: {},
        );

    test('reads labels, certainty and boxes, skipping thoughts', () {
      final found = GeminiFridgeVisionService.parseGeminiResponse(
        geminiBody(
          '```json\n[{"label":"Egg","certain":true,"box_2d":[100,200,300,400]},'
          '{"label":"Milk","box_2d":[5,5,5]}]\n```',
        ),
      );
      expect(found.first.isCertain, isTrue);
      expect(found.first.box!.xmin, 0.2);
      expect(found.first.box!.ymax, 0.3);
      expect(found.last.isCertain, isFalse);
      expect(found.last.box, isNull);
    });

    test('sends the key in a header, never in the address', () async {
      late http.Request sent;
      final result = await scan(
        service((request) {
          sent = request;
          return http.Response(
            geminiBody('[{"label":"carrots","certain":true}]'),
            200,
          );
        }),
      );
      expect(sent.headers['x-goog-api-key'], 'test');
      expect(sent.url.query, isEmpty);
      expect(result.detections.single.key, 'Carrot');
    });

    test('uses the second model when the first is unavailable', () async {
      final paths = <String>[];
      await scan(
        service((request) {
          paths.add(request.url.path);
          return paths.length == 1
              ? http.Response('retired', 404)
              : http.Response(geminiBody('[]'), 200);
        }),
      );
      expect(paths, hasLength(2));
      expect(paths[0], contains(FridgeScannerConfig.geminiModels[0]));
      expect(paths[1], contains(FridgeScannerConfig.geminiModels[1]));
    });

    test('names each failure', () async {
      final replies = {
        http.Response('{}', 403): FridgeVisionErrorCode.unauthorized,
        http.Response('API key not valid', 400):
            FridgeVisionErrorCode.unauthorized,
        http.Response('{}', 429): FridgeVisionErrorCode.rateLimited,
        http.Response('not json', 200): FridgeVisionErrorCode.invalidResponse,
      };
      for (final MapEntry(key: reply, value: code) in replies.entries) {
        await expectLater(scan(service((_) => reply)), failsWith(code));
      }
      await expectLater(
        scan(service((_) => throw http.ClientException('offline'))),
        failsWith(FridgeVisionErrorCode.networkError),
      );
      await expectLater(
        scan(service((_) => http.Response('', 200), key: null)),
        failsWith(FridgeVisionErrorCode.apiKeyMissing),
      );
    });

    test('uploads an upright, smaller photo', () {
      final sideways = img.Image(width: 2000, height: 1000)
        ..exif.imageIfd.orientation = 6;
      final sent = img.decodeJpg(prepareForUpload(img.encodeJpg(sideways)))!;
      expect((sent.width, sent.height), (640, 1280));
    });
  });

  group('review', () {
    test('adds only ticked ingredients, once', () async {
      final inventory = kitchen();
      final scanner = FridgeScannerCubit(
        inventory: inventory,
        vision: _FakeVision.finds(['tomatoes', 'carrots', 'mystery']),
      );
      await scanner.analyze(photo);
      scanner
        ..toggle(scanner.state.detections[1].id)
        ..confirm();
      expect(scanner.state.addedCount, 1);
      inventory.add(AddIngredientEvent(ingredient('Tomato')));
      await Future<void>.delayed(Duration.zero);
      expect(inventory.state.available.map((item) => item['key']), ['Tomato']);
    });

    test(
      'correcting a row merges the duplicate and spots owned food',
      () async {
        final scanner = FridgeScannerCubit(
          inventory: kitchen(owned: ['Milk']),
          vision: _FakeVision.finds(['mystery', 'carrots']),
        );
        await scanner.analyze(photo);
        final mystery = scanner.state.detections.firstWhere(
          (item) => item.ingredient == null,
        );
        scanner.correct(mystery.id, ingredient('Carrot'));
        expect(scanner.state.detections.single.key, 'Carrot');
        expect(scanner.state.selected, hasLength(1));
        scanner.correct(mystery.id, ingredient('Milk'));
        expect(scanner.state.selected, isEmpty);
      },
    );

    test('adding something already found ticks it instead', () async {
      final scanner = FridgeScannerCubit(
        inventory: kitchen(),
        vision: _FakeVision(
          () async => const [
            RawIngredientDetection(label: 'Eggs', isCertain: false),
          ],
        ),
      );
      await scanner.analyze(photo);
      scanner
        ..addMissing(ingredient('Eggs'))
        ..addMissing(ingredient('Lemon'));
      expect(scanner.state.detections, hasLength(2));
      expect(scanner.state.selected, hasLength(2));
    });

    test('a cancelled scan cannot come back', () async {
      final answer = Completer<List<RawIngredientDetection>>();
      final scanner = FridgeScannerCubit(
        inventory: kitchen(),
        vision: _FakeVision(() => answer.future),
      );
      final scan = scanner.analyze(photo);
      scanner.restart();
      answer.complete(const []);
      await scan;
      expect(scanner.state.status, FridgeScannerStatus.capture);
    });

    test('leaving during a scan is safe', () async {
      final answer = Completer<List<RawIngredientDetection>>();
      final scanner = FridgeScannerCubit(
        inventory: kitchen(),
        vision: _FakeVision(() => answer.future),
      );
      final scan = scanner.analyze(photo);
      await scanner.close();
      answer.complete(const []);
      await scan;
    });

    test('a failure keeps the photo so it can be retried', () async {
      final scanner = FridgeScannerCubit(
        inventory: kitchen(),
        vision: _FakeVision(
          () =>
              throw const FridgeVisionException(FridgeVisionErrorCode.timeout),
        ),
      );
      await scanner.analyze(photo);
      expect(scanner.state.error, FridgeVisionErrorCode.timeout);
      expect(scanner.state.photo, photo);
    });
  });

  test('labels stay on screen and never overlap, even when boxes do', () {
    const area = Size(320, 260);
    final labels = placeLabels(
      anchors: [
        for (var i = 0; i < 8; i++)
          Rect.fromLTWH(120 + i * 3, 100 + i * 2, 60, 40),
      ],
      sizes: List.filled(8, const Size(96, 26)),
      area: area,
    );
    for (final (index, label) in labels.indexed) {
      expect((Offset.zero & area).intersect(label), label);
      for (final other in labels.skip(index + 1)) {
        expect(label.overlaps(other), isFalse);
      }
    }
  });
}

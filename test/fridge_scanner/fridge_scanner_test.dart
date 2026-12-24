import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_cubit.dart';
import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/domain/fridge_scanner/ingredient_normalizer.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> _item(String en) => {
  'key': en,
  'name_en': en,
  'name_fr': en,
  'name_ar': en,
  'type_en': 'Test',
  'imageUrl': '',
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
].map(_item).toList();

class _FakeVision implements FridgeVisionService {
  final Object? error;
  _FakeVision({this.error});

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
    bool isSampleDemo = false,
  }) async {
    if (error != null) throw error!;
    return FridgeScanResult(
      detections: IngredientNormalizer.normalizeAndGroup(
        rawDetections: const [
          RawIngredientDetection(label: 'tomatoes', confidence: 0.9),
        ],
        catalog: catalog,
        existingInventoryKeys: existingInventoryKeys,
      ),
      engineName: 'fake',
      latencyMs: 1,
    );
  }
}

void main() {
  group('IngredientNormalizer', () {
    test('maps aliases, plurals and substrings to catalog', () {
      expect(IngredientNormalizer.matchCatalogItem('tomatoes', catalog)?['key'], 'Tomato');
      expect(IngredientNormalizer.matchCatalogItem('Skim milk jug', catalog)?['key'], 'Milk');
      expect(IngredientNormalizer.matchCatalogItem('capsicum', catalog)?['key'], 'Bell Pepper');
      expect(IngredientNormalizer.matchCatalogItem('cheese wheel', catalog)?['key'], 'Cheddar Cheese');
    });

    test('prefers the most specific match', () {
      expect(IngredientNormalizer.matchCatalogItem('tomato paste', catalog)?['key'], 'Tomato Paste');
    });

    test('returns null for unknown items', () {
      expect(IngredientNormalizer.matchCatalogItem('spaceship', catalog), isNull);
    });

    test('groups duplicates, keeps max confidence, flags owned and uncertain', () {
      final out = IngredientNormalizer.normalizeAndGroup(
        rawDetections: const [
          RawIngredientDetection(label: 'Tomato', confidence: 0.9, box: NormalizedBoundingBox(ymin: 0.1, xmin: 0.1, ymax: 0.3, xmax: 0.3)),
          RawIngredientDetection(label: 'tomatoes', confidence: 0.7, box: NormalizedBoundingBox(ymin: 0.5, xmin: 0.5, ymax: 0.7, xmax: 0.7)),
          RawIngredientDetection(label: 'Eggs', confidence: 0.5),
          RawIngredientDetection(label: 'Milk', confidence: 0.95),
          RawIngredientDetection(label: 'mystery', confidence: 0.9),
        ],
        catalog: catalog,
        existingInventoryKeys: {'Milk'},
      );
      final tomato = out.firstWhere((d) => d.catalogKey == 'Tomato');
      expect(tomato.instanceCount, 2);
      expect(tomato.confidence, 0.9);
      expect(tomato.isSelected, isTrue);
      final eggs = out.firstWhere((d) => d.catalogKey == 'Eggs');
      expect(eggs.isUncertain, isTrue);
      expect(eggs.isSelected, isFalse);
      final milk = out.firstWhere((d) => d.catalogKey == 'Milk');
      expect(milk.isAlreadyInInventory, isTrue);
      expect(milk.isSelected, isFalse);
      final unknown = out.firstWhere((d) => d.rawLabel == 'mystery');
      expect(unknown.isMatched, isFalse);
      expect(unknown.isSelected, isFalse);
    });
  });

  group('Gemini response parsing', () {
    test('parses box_2d and clamps confidence', () {
      final body = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '[{"label":"Egg","confidence":0.8,"box_2d":[100,200,300,400]}]'},
              ],
            },
          },
        ],
      });
      final r = GeminiFridgeVisionService.parseGeminiResponse(body);
      expect(r.single.label, 'Egg');
      expect(r.single.box!.xmin, 0.2);
      expect(r.single.box!.ymax, 0.3);
    });

    test('tolerates markdown fences', () {
      final body = jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': '```json\n[{"label":"Milk"}]\n```'},
              ],
            },
          },
        ],
      });
      expect(GeminiFridgeVisionService.parseGeminiResponse(body).single.label, 'Milk');
    });

    test('throws on garbage', () {
      expect(
        () => GeminiFridgeVisionService.parseGeminiResponse('not json'),
        throwsA(isA<FridgeVisionException>()),
      );
    });

    test('missing API key surfaces typed error', () async {
      final svc = GeminiFridgeVisionService(apiKeyProvider: () async => null);
      expect(
        () => svc.analyzeImage(imageBytes: Uint8List(1), catalog: catalog, existingInventoryKeys: {}),
        throwsA(isA<FridgeVisionException>().having((e) => e.code, 'code', FridgeVisionErrorCode.apiKeyMissing)),
      );
    });
  });

  group('FridgeScannerCubit', () {
    test('analyze -> reviewing, then confirm adds only selected, deduped', () async {
      final cubit = FridgeScannerCubit(visionService: _FakeVision());
      final inv = InventoryBloc();
      await cubit.analyzeImage(imageBytes: Uint8List(1), catalog: catalog, existingInventoryKeys: {});
      expect(cubit.state.status, FridgeScannerStatus.reviewing);
      expect(cubit.state.readyToAddCount, 1);
      final added = cubit.confirmAndAddToInventory(inv);
      expect(added, 1);
      await Future<void>.delayed(Duration.zero);
      expect(inv.state.available.single['key'], 'Tomato');
      // adding again must not duplicate
      inv.add(AddIngredientEvent(_item('Tomato')));
      await Future<void>.delayed(Duration.zero);
      expect(inv.state.available.length, 1);
      await cubit.close();
      await inv.close();
    });

    test('toggle and remove edit the list', () async {
      final cubit = FridgeScannerCubit(visionService: _FakeVision());
      await cubit.analyzeImage(imageBytes: Uint8List(1), catalog: catalog, existingInventoryKeys: {});
      final id = cubit.state.detections.first.id;
      cubit.toggleDetection(id);
      expect(cubit.state.readyToAddCount, 0);
      cubit.removeDetection(id);
      expect(cubit.state.detections, isEmpty);
      await cubit.close();
    });

    test('manual add and remap work', () async {
      final cubit = FridgeScannerCubit(visionService: _FakeVision());
      await cubit.analyzeImage(imageBytes: Uint8List(1), catalog: catalog, existingInventoryKeys: {});
      cubit.addManualDetection(catalogItem: _item('Carrot'), existingInventoryKeys: {});
      expect(cubit.state.readyToAddCount, 2);
      cubit.remapDetection(
        id: cubit.state.detections.last.id,
        newCatalogItem: _item('Milk'),
        existingInventoryKeys: {},
      );
      expect(cubit.state.detections.any((d) => d.catalogKey == 'Milk'), isTrue);
      await cubit.close();
    });

    blocTest<FridgeScannerCubit, FridgeScannerState>(
      'service errors become error state with message',
      build: () => FridgeScannerCubit(
        visionService: _FakeVision(
          error: const FridgeVisionException(FridgeVisionErrorCode.apiKeyMissing, 'no key'),
        ),
      ),
      act: (c) => c.analyzeImage(imageBytes: Uint8List(1), catalog: catalog, existingInventoryKeys: {}),
      verify: (c) {
        expect(c.state.status, FridgeScannerStatus.error);
        expect(c.state.isApiKeyMissingError, isTrue);
      },
    );
  });

  test('demo service returns calibrated detections with uncertain items', () async {
    final r = await DemoFridgeVisionService().analyzeImage(
      imageBytes: Uint8List(1),
      catalog: catalog,
      existingInventoryKeys: {},
    );
    expect(r.isDemoMode, isTrue);
    expect(r.detections.any((d) => d.isUncertain), isTrue);
  });
}

import 'dart:typed_data';

import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Photo in, reviewed ingredients out. Nothing reaches the kitchen until
/// [confirm] is called.
class FridgeScannerCubit extends Cubit<FridgeScannerState> {
  final InventoryBloc inventory;
  final FridgeVisionService vision;
  int _scan = 0;
  int _added = 0;

  FridgeScannerCubit({required this.inventory, FridgeVisionService? vision})
    : vision = vision ?? GeminiFridgeVisionService(),
      super(const FridgeScannerState());

  List<Map<String, String>> get catalog => [
    ...inventory.state.available,
    ...inventory.state.browse,
  ];

  Set<String> get _ownedKeys => {
    for (final item in inventory.state.available) item['key']!,
  };

  Future<void> analyze(Uint8List photo, {bool isSample = false}) async {
    final scan = ++_scan;
    emit(
      FridgeScannerState(status: FridgeScannerStatus.analyzing, photo: photo),
    );
    FridgeScannerState next;
    try {
      final result = await (isSample ? SampleFridgeVisionService() : vision)
          .analyzeImage(
            imageBytes: photo,
            catalog: catalog,
            existingInventoryKeys: _ownedKeys,
          );
      next = FridgeScannerState(
        status: FridgeScannerStatus.reviewing,
        photo: photo,
        detections: result.detections,
        isSample: result.isSample,
      );
    } catch (error) {
      next = FridgeScannerState(
        status: FridgeScannerStatus.error,
        photo: photo,
        error: error is FridgeVisionException
            ? error.code
            : FridgeVisionErrorCode.invalidResponse,
      );
    }
    // The user may have cancelled, retaken the photo or left meanwhile.
    if (!isClosed && scan == _scan) emit(next);
  }

  void restart() {
    _scan++;
    emit(const FridgeScannerState());
  }

  void focus(String id) => emit(state.copyWith(focusedId: id));

  void toggle(String id) => emit(
    state.copyWith(
      focusedId: id,
      detections: [
        for (final item in state.detections)
          item.id == id && item.canToggle
              ? item.copyWith(isSelected: !item.isSelected)
              : item,
      ],
    ),
  );

  /// Corrects what a detection is. Any other row for that ingredient is merged
  /// away so it cannot be listed twice.
  void correct(String id, Map<String, String> ingredient) {
    final isOwned = _ownedKeys.contains(ingredient['key']);
    emit(
      state.copyWith(
        focusedId: id,
        detections: [
          for (final item in state.detections)
            if (item.id == id)
              item.copyWith(
                ingredient: ingredient,
                isCertain: true,
                isOwned: isOwned,
                isSelected: !isOwned,
              )
            else if (item.key != ingredient['key'])
              item,
        ],
      ),
    );
  }

  void addMissing(Map<String, String> ingredient) {
    final key = ingredient['key'];
    for (final item in state.detections) {
      if (item.key != key) continue;
      if (item.canToggle && !item.isSelected) {
        toggle(item.id);
      } else {
        focus(item.id);
      }
      return;
    }
    final isOwned = _ownedKeys.contains(key);
    final id = 'added_${_added++}';
    emit(
      state.copyWith(
        focusedId: id,
        detections: [
          DetectedIngredient(
            id: id,
            rawLabel: ingredient['name_en']!,
            ingredient: ingredient,
            isCertain: true,
            boxes: const [],
            isSelected: !isOwned,
            isOwned: isOwned,
            isAddedByUser: true,
          ),
          ...state.detections,
        ],
      ),
    );
  }

  void confirm() {
    final chosen = state.selected;
    for (final item in chosen) {
      inventory.add(AddIngredientEvent(item.ingredient!));
    }
    emit(
      state.copyWith(
        status: FridgeScannerStatus.confirmed,
        addedCount: chosen.length,
      ),
    );
  }
}

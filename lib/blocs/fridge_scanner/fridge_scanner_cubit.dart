import 'dart:typed_data';

import 'package:chefkit/blocs/fridge_scanner/fridge_scanner_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class FridgeScannerCubit extends Cubit<FridgeScannerState> {
  final FridgeVisionService _visionService;
  int _manualSeq = 0;

  FridgeScannerCubit({FridgeVisionService? visionService})
    : _visionService = visionService ?? GeminiFridgeVisionService(),
      super(const FridgeScannerState());

  void setCheckingPermission() {
    emit(state.copyWith(status: FridgeScannerStatus.checkingPermission));
  }

  void setPermissionDenied({required bool permanentlyDenied}) {
    emit(
      state.copyWith(
        status: FridgeScannerStatus.permissionDenied,
        isPermanentlyDenied: permanentlyDenied,
      ),
    );
  }

  void setCameraReady() {
    emit(
      state.copyWith(
        status: FridgeScannerStatus.cameraReady,
        clearImage: true,
        detections: const [],
        clearSelectedDetection: true,
        clearError: true,
        clearNotice: true,
        isApiKeyMissingError: false,
      ),
    );
  }

  void setCameraUnavailable() {
    emit(
      state.copyWith(
        status: FridgeScannerStatus.cameraUnavailable,
        clearError: true,
      ),
    );
  }

  Future<void> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
    bool isSampleDemo = false,
  }) async {
    emit(
      state.copyWith(
        status: FridgeScannerStatus.analyzing,
        capturedImageBytes: imageBytes,
        detections: const [],
        clearSelectedDetection: true,
        clearError: true,
        clearNotice: true,
        isApiKeyMissingError: false,
      ),
    );

    try {
      final result = await _visionService.analyzeImage(
        imageBytes: imageBytes,
        catalog: catalog,
        existingInventoryKeys: existingInventoryKeys,
        isSampleDemo: isSampleDemo,
      );

      emit(
        state.copyWith(
          status: FridgeScannerStatus.reviewing,
          detections: result.detections,
          engineName: result.engineName,
          latencyMs: result.latencyMs,
          isDemoMode: result.isDemoMode,
          notice: result.notice,
          clearError: true,
          isApiKeyMissingError: false,
        ),
      );
    } on FridgeVisionException catch (e) {
      emit(
        state.copyWith(
          status: FridgeScannerStatus.error,
          errorMessage: e.message,
          isApiKeyMissingError: e.code == FridgeVisionErrorCode.apiKeyMissing,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: FridgeScannerStatus.error,
          errorMessage:
              'Unexpected error while scanning image. Please retry or add ingredients manually.',
          isApiKeyMissingError: false,
        ),
      );
    }
  }

  void selectDetection(String? id) {
    if (id == null || state.selectedDetectionId == id) {
      emit(state.copyWith(clearSelectedDetection: true));
    } else {
      emit(state.copyWith(selectedDetectionId: id));
    }
  }

  void toggleDetection(String id) {
    final updated = state.detections.map((d) {
      if (d.id != id) return d;
      if (d.isAlreadyInInventory || !d.isMatched) return d;
      return d.copyWith(isSelected: !d.isSelected);
    }).toList();
    emit(state.copyWith(detections: updated));
  }

  void remapDetection({
    required String id,
    required Map<String, String> newCatalogItem,
    required Set<String> existingInventoryKeys,
  }) {
    final normalizedExisting = existingInventoryKeys
        .map((k) => k.toLowerCase().trim())
        .toSet();
    final newKey = (newCatalogItem['key'] ?? '').toLowerCase().trim();
    final alreadyOwned = normalizedExisting.contains(newKey);

    final updated = <DetectedIngredient>[];
    for (final d in state.detections) {
      if (d.id == id) {
        updated.add(
          d.copyWith(
            matchedIngredient: newCatalogItem,
            confidence: 1.0,
            isAlreadyInInventory: alreadyOwned,
            isSelected: !alreadyOwned,
          ),
        );
      } else {
        // Avoid duplicate catalog entries in the review list if user remaps onto an existing row
        if ((d.catalogKey ?? '').toLowerCase().trim() == newKey &&
            newKey.isNotEmpty) {
          continue;
        }
        updated.add(d);
      }
    }

    emit(state.copyWith(detections: updated));
  }

  void removeDetection(String id) {
    final updated = state.detections.where((d) => d.id != id).toList();
    emit(
      state.copyWith(
        detections: updated,
        clearSelectedDetection: state.selectedDetectionId == id,
      ),
    );
  }

  void addManualDetection({
    required Map<String, String> catalogItem,
    required Set<String> existingInventoryKeys,
  }) {
    final key = (catalogItem['key'] ?? '').toLowerCase().trim();
    if (key.isEmpty) return;

    // If already present in detections list, simply select it
    final existsIdx = state.detections.indexWhere(
      (d) => (d.catalogKey ?? '').toLowerCase().trim() == key,
    );
    if (existsIdx != -1) {
      final updated = List<DetectedIngredient>.from(state.detections);
      final target = updated[existsIdx];
      if (!target.isAlreadyInInventory) {
        updated[existsIdx] = target.copyWith(isSelected: true);
        emit(state.copyWith(detections: updated));
      }
      return;
    }

    final normalizedExisting = existingInventoryKeys
        .map((k) => k.toLowerCase().trim())
        .toSet();
    final alreadyOwned = normalizedExisting.contains(key);

    final added = DetectedIngredient(
      id: 'manual_${_manualSeq++}',
      rawLabel: catalogItem['name_en'] ?? key,
      matchedIngredient: catalogItem,
      confidence: 1.0,
      boxes: const [],
      isSelected: !alreadyOwned,
      isAlreadyInInventory: alreadyOwned,
      isManuallyAdded: true,
    );

    emit(state.copyWith(detections: [added, ...state.detections]));
  }

  /// Commits all user-confirmed, matched, non-duplicate ingredients into ChefKit's [InventoryBloc].
  int confirmAndAddToInventory(InventoryBloc inventoryBloc) {
    final existingKeys = inventoryBloc.state.available
        .map((e) => (e['key'] ?? '').toLowerCase().trim())
        .toSet();

    int addedCount = 0;
    for (final det in state.readyToAddDetections) {
      final item = det.matchedIngredient;
      if (item == null) continue;
      final key = (item['key'] ?? '').toLowerCase().trim();
      if (key.isEmpty || existingKeys.contains(key)) continue;

      inventoryBloc.add(AddIngredientEvent(item));
      existingKeys.add(key);
      addedCount++;
    }

    emit(
      state.copyWith(
        status: FridgeScannerStatus.confirmed,
        confirmedAddedCount: addedCount,
      ),
    );
    return addedCount;
  }

  void resetToCapture({required bool hasCamera}) {
    emit(
      FridgeScannerState(
        status: hasCamera
            ? FridgeScannerStatus.cameraReady
            : FridgeScannerStatus.cameraUnavailable,
      ),
    );
  }
}

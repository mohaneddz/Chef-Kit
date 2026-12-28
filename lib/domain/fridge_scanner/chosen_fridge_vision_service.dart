import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_scanner_config.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:chefkit/domain/fridge_scanner/local_fridge_vision_service.dart';
import 'package:flutter/foundation.dart';

/// Sends each scan to the model the user picked.
class ChosenFridgeVisionService implements FridgeVisionService {
  final _online = GeminiFridgeVisionService();
  final _local = LocalFridgeVisionService();

  @override
  Future<FridgeScanResult> analyzeImage({
    required Uint8List imageBytes,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) async {
    final FridgeVisionService model = await FridgeScannerConfig.scansOnDevice()
        ? _local
        : _online;
    return model.analyzeImage(
      imageBytes: imageBytes,
      catalog: catalog,
      existingInventoryKeys: existingInventoryKeys,
    );
  }
}

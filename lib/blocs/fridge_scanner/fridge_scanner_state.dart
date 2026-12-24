import 'dart:typed_data';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:chefkit/domain/fridge_scanner/fridge_vision_service.dart';
import 'package:equatable/equatable.dart';

enum FridgeScannerStatus { capture, analyzing, reviewing, confirmed, error }

class FridgeScannerState extends Equatable {
  final FridgeScannerStatus status;
  final Uint8List? photo;
  final List<DetectedIngredient> detections;
  final String? focusedId;
  final bool isSample;
  final FridgeVisionErrorCode? error;
  final int addedCount;

  const FridgeScannerState({
    this.status = FridgeScannerStatus.capture,
    this.photo,
    this.detections = const [],
    this.focusedId,
    this.isSample = false,
    this.error,
    this.addedCount = 0,
  });

  List<DetectedIngredient> get selected => [
    for (final item in detections)
      if (item.isSelected && item.canToggle) item,
  ];

  FridgeScannerState copyWith({
    FridgeScannerStatus? status,
    List<DetectedIngredient>? detections,
    String? focusedId,
    int? addedCount,
  }) => FridgeScannerState(
    status: status ?? this.status,
    photo: photo,
    detections: detections ?? this.detections,
    focusedId: focusedId ?? this.focusedId,
    isSample: isSample,
    addedCount: addedCount ?? this.addedCount,
  );

  @override
  List<Object?> get props => [
    status,
    photo,
    detections,
    focusedId,
    isSample,
    error,
    addedCount,
  ];
}

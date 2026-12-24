import 'dart:typed_data';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';
import 'package:equatable/equatable.dart';

enum FridgeScannerStatus {
  initial,
  checkingPermission,
  permissionDenied,
  cameraReady,
  cameraUnavailable,
  analyzing,
  reviewing,
  confirmed,
  error,
}

class FridgeScannerState extends Equatable {
  final FridgeScannerStatus status;
  final bool isPermanentlyDenied;
  final Uint8List? capturedImageBytes;
  final List<DetectedIngredient> detections;
  final String? selectedDetectionId;
  final String? engineName;
  final int? latencyMs;
  final bool isDemoMode;
  final String? notice;
  final String? errorMessage;
  final bool isApiKeyMissingError;
  final int confirmedAddedCount;

  const FridgeScannerState({
    this.status = FridgeScannerStatus.initial,
    this.isPermanentlyDenied = false,
    this.capturedImageBytes,
    this.detections = const [],
    this.selectedDetectionId,
    this.engineName,
    this.latencyMs,
    this.isDemoMode = false,
    this.notice,
    this.errorMessage,
    this.isApiKeyMissingError = false,
    this.confirmedAddedCount = 0,
  });

  List<DetectedIngredient> get readyToAddDetections => detections
      .where((d) => d.isSelected && d.isMatched && !d.isAlreadyInInventory)
      .toList();

  int get readyToAddCount => readyToAddDetections.length;

  int get uncertainCount =>
      detections.where((d) => d.isUncertain && !d.isAlreadyInInventory).length;

  FridgeScannerState copyWith({
    FridgeScannerStatus? status,
    bool? isPermanentlyDenied,
    Uint8List? capturedImageBytes,
    bool clearImage = false,
    List<DetectedIngredient>? detections,
    String? selectedDetectionId,
    bool clearSelectedDetection = false,
    String? engineName,
    int? latencyMs,
    bool? isDemoMode,
    String? notice,
    bool clearNotice = false,
    String? errorMessage,
    bool clearError = false,
    bool? isApiKeyMissingError,
    int? confirmedAddedCount,
  }) {
    return FridgeScannerState(
      status: status ?? this.status,
      isPermanentlyDenied: isPermanentlyDenied ?? this.isPermanentlyDenied,
      capturedImageBytes: clearImage
          ? null
          : (capturedImageBytes ?? this.capturedImageBytes),
      detections: detections ?? this.detections,
      selectedDetectionId: clearSelectedDetection
          ? null
          : (selectedDetectionId ?? this.selectedDetectionId),
      engineName: engineName ?? this.engineName,
      latencyMs: latencyMs ?? this.latencyMs,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      notice: clearNotice ? null : (notice ?? this.notice),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isApiKeyMissingError: isApiKeyMissingError ?? this.isApiKeyMissingError,
      confirmedAddedCount: confirmedAddedCount ?? this.confirmedAddedCount,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isPermanentlyDenied,
    capturedImageBytes,
    detections,
    selectedDetectionId,
    engineName,
    latencyMs,
    isDemoMode,
    notice,
    errorMessage,
    isApiKeyMissingError,
    confirmedAddedCount,
  ];
}

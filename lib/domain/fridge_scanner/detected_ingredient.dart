import 'package:equatable/equatable.dart';

/// Normalized 2D bounding box in [0.0, 1.0] image coordinates.
class NormalizedBoundingBox extends Equatable {
  final double ymin;
  final double xmin;
  final double ymax;
  final double xmax;

  const NormalizedBoundingBox({
    required this.ymin,
    required this.xmin,
    required this.ymax,
    required this.xmax,
  });

  /// Constructs a clamped normalized box from Gemini's 0..1000 `[ymin, xmin, ymax, xmax]`.
  factory NormalizedBoundingBox.fromGeminiBox2d(List<num> box2d) {
    if (box2d.length != 4) {
      return const NormalizedBoundingBox(
        ymin: 0.1,
        xmin: 0.1,
        ymax: 0.3,
        xmax: 0.3,
      );
    }
    final y1 = (box2d[0].toDouble() / 1000.0).clamp(0.0, 1.0);
    final x1 = (box2d[1].toDouble() / 1000.0).clamp(0.0, 1.0);
    final y2 = (box2d[2].toDouble() / 1000.0).clamp(0.0, 1.0);
    final x2 = (box2d[3].toDouble() / 1000.0).clamp(0.0, 1.0);
    return NormalizedBoundingBox(
      ymin: y1 < y2 ? y1 : y2,
      xmin: x1 < x2 ? x1 : x2,
      ymax: y2 > y1 ? y2 : y1,
      xmax: x2 > x1 ? x2 : x1,
    );
  }

  double get width => (xmax - xmin).clamp(0.0, 1.0);
  double get height => (ymax - ymin).clamp(0.0, 1.0);
  bool get isValid => width > 0.01 && height > 0.01;

  @override
  List<Object?> get props => [ymin, xmin, ymax, xmax];
}

/// Raw detection emitted by a vision backend before ChefKit catalog normalization.
class RawIngredientDetection extends Equatable {
  final String label;
  final double confidence;
  final NormalizedBoundingBox? box;

  const RawIngredientDetection({
    required this.label,
    required this.confidence,
    this.box,
  });

  @override
  List<Object?> get props => [label, confidence, box];
}

/// Normalized, user-reviewable ingredient detection linked to ChefKit's catalog.
class DetectedIngredient extends Equatable {
  static const double uncertaintyThreshold = 0.65;

  final String id;
  final String rawLabel;

  /// Canonical ChefKit inventory map (`key`, `name_en`, `name_fr`, `name_ar`, `type_*`, `imageUrl`).
  /// Null if the raw label could not be matched to any ChefKit catalog entry yet.
  final Map<String, String>? matchedIngredient;

  final double confidence;
  final List<NormalizedBoundingBox> boxes;
  final bool isSelected;
  final bool isAlreadyInInventory;
  final bool isManuallyAdded;

  const DetectedIngredient({
    required this.id,
    required this.rawLabel,
    required this.matchedIngredient,
    required this.confidence,
    required this.boxes,
    required this.isSelected,
    required this.isAlreadyInInventory,
    this.isManuallyAdded = false,
  });

  bool get isUncertain =>
      !isManuallyAdded &&
      (confidence < uncertaintyThreshold || matchedIngredient == null);

  bool get isMatched => matchedIngredient != null;

  int get instanceCount => boxes.isEmpty ? 1 : boxes.length;

  String? get catalogKey => matchedIngredient?['key'];

  String displayName(String langCode) {
    if (matchedIngredient == null) return rawLabel;
    return matchedIngredient!['name_$langCode'] ??
        matchedIngredient!['name_en'] ??
        rawLabel;
  }

  String displayType(String langCode) {
    if (matchedIngredient == null) return '';
    return matchedIngredient!['type_$langCode'] ??
        matchedIngredient!['type_en'] ??
        '';
  }

  String? get imageUrl => matchedIngredient?['imageUrl'];

  DetectedIngredient copyWith({
    String? id,
    String? rawLabel,
    Map<String, String>? matchedIngredient,
    bool clearMatchedIngredient = false,
    double? confidence,
    List<NormalizedBoundingBox>? boxes,
    bool? isSelected,
    bool? isAlreadyInInventory,
    bool? isManuallyAdded,
  }) {
    return DetectedIngredient(
      id: id ?? this.id,
      rawLabel: rawLabel ?? this.rawLabel,
      matchedIngredient: clearMatchedIngredient
          ? null
          : (matchedIngredient ?? this.matchedIngredient),
      confidence: confidence ?? this.confidence,
      boxes: boxes ?? this.boxes,
      isSelected: isSelected ?? this.isSelected,
      isAlreadyInInventory: isAlreadyInInventory ?? this.isAlreadyInInventory,
      isManuallyAdded: isManuallyAdded ?? this.isManuallyAdded,
    );
  }

  @override
  List<Object?> get props => [
    id,
    rawLabel,
    matchedIngredient,
    confidence,
    boxes,
    isSelected,
    isAlreadyInInventory,
    isManuallyAdded,
  ];
}

/// Complete output of a single fridge scan invocation.
class FridgeScanResult extends Equatable {
  final List<DetectedIngredient> detections;
  final String engineName;
  final int latencyMs;
  final bool isDemoMode;
  final String? notice;

  const FridgeScanResult({
    required this.detections,
    required this.engineName,
    required this.latencyMs,
    this.isDemoMode = false,
    this.notice,
  });

  @override
  List<Object?> get props => [
    detections,
    engineName,
    latencyMs,
    isDemoMode,
    notice,
  ];
}

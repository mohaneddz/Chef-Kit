import 'dart:math';

import 'package:equatable/equatable.dart';

/// A box in 0 to 1 image coordinates.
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

  /// Reads Gemini's `[ymin, xmin, ymax, xmax]`, which runs from 0 to 1000.
  factory NormalizedBoundingBox.fromGemini(List<num> raw) {
    final [y1, x1, y2, x2] = [
      for (final value in raw) (value / 1000).clamp(0.0, 1.0),
    ];
    return NormalizedBoundingBox(
      ymin: min(y1, y2),
      xmin: min(x1, x2),
      ymax: max(y1, y2),
      xmax: max(x1, x2),
    );
  }

  bool get isValid => xmax - xmin > 0.01 && ymax - ymin > 0.01;

  @override
  List<Object?> get props => [ymin, xmin, ymax, xmax];
}

/// What the vision model reported, before matching it to ChefKit's list.
class RawIngredientDetection extends Equatable {
  final String label;
  final bool isCertain;
  final NormalizedBoundingBox? box;

  const RawIngredientDetection({
    required this.label,
    required this.isCertain,
    this.box,
  });

  @override
  List<Object?> get props => [label, isCertain, box];
}

/// One reviewable row. [ingredient] is null while the label matches nothing in
/// ChefKit's list.
class DetectedIngredient extends Equatable {
  final String id;
  final String rawLabel;
  final Map<String, String>? ingredient;
  final bool isCertain;
  final List<NormalizedBoundingBox> boxes;
  final bool isSelected;
  final bool isOwned;
  final bool isAddedByUser;

  const DetectedIngredient({
    required this.id,
    required this.rawLabel,
    required this.ingredient,
    required this.isCertain,
    required this.boxes,
    required this.isSelected,
    required this.isOwned,
    this.isAddedByUser = false,
  });

  String? get key => ingredient?['key'];

  bool get needsCheck => !isOwned && (!isCertain || ingredient == null);

  bool get canToggle => ingredient != null && !isOwned;

  String nameIn(String lang) =>
      ingredient?['name_$lang'] ?? ingredient?['name_en'] ?? rawLabel;

  DetectedIngredient copyWith({
    Map<String, String>? ingredient,
    bool? isCertain,
    bool? isSelected,
    bool? isOwned,
  }) => DetectedIngredient(
    id: id,
    rawLabel: rawLabel,
    ingredient: ingredient ?? this.ingredient,
    isCertain: isCertain ?? this.isCertain,
    boxes: boxes,
    isSelected: isSelected ?? this.isSelected,
    isOwned: isOwned ?? this.isOwned,
    isAddedByUser: isAddedByUser,
  );

  @override
  List<Object?> get props => [
    id,
    rawLabel,
    ingredient,
    isCertain,
    boxes,
    isSelected,
    isOwned,
    isAddedByUser,
  ];
}

class FridgeScanResult {
  final List<DetectedIngredient> detections;
  final bool isSample;

  const FridgeScanResult({required this.detections, this.isSample = false});
}

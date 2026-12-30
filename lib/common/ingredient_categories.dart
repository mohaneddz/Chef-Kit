import 'package:chefkit/common/constants.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

/// The mark shared by a category's filter chip and its ingredient tiles.
class IngredientCategory {
  final IconData icon;
  final Color _colour;

  const IngredientCategory._(this.icon, this._colour);

  static const _green = Color(0xFF4E7D1E);
  static const _red = Color(0xFFC0392B);
  static const _amber = Color(0xFFA9660A);
  static const _brown = Color(0xFF8A5236);
  static const _blue = Color(0xFF2F6F9F);
  static const _plum = Color(0xFF8E4A78);

  static const _byType = {
    'Acids': IngredientCategory._(LucideIcons.citrus, _amber),
    'Dairy': IngredientCategory._(LucideIcons.milk, _blue),
    'Eggs': IngredientCategory._(LucideIcons.egg, _amber),
    'Extracts': IngredientCategory._(LucideIcons.flaskConical, _plum),
    'Fats': IngredientCategory._(LucideIcons.droplet, _amber),
    'Fruits': IngredientCategory._(LucideIcons.apple, _red),
    'Grains': IngredientCategory._(LucideIcons.wheat, _amber),
    'Leavening Agents': IngredientCategory._(LucideIcons.wind, _blue),
    'Liquids': IngredientCategory._(LucideIcons.glassWater, _blue),
    'Nuts & Seeds': IngredientCategory._(LucideIcons.nut, _brown),
    'Pantry Staples': IngredientCategory._(LucideIcons.archive, _brown),
    'Protein': IngredientCategory._(LucideIcons.drumstick, _red),
    'Spices': IngredientCategory._(LucideIcons.flower, _red),
    'Sugars': IngredientCategory._(LucideIcons.candy, _plum),
    'Vegetables': IngredientCategory._(LucideIcons.leaf, _green),
  };

  static const _other = IngredientCategory._(LucideIcons.utensils, _brown);

  /// [type] is the English category name, whatever language is showing.
  static IngredientCategory of(String type) => _byType[type] ?? _other;

  Color colourIn(BuildContext context) =>
      context.isDarkTheme ? Color.lerp(_colour, Colors.white, 0.45)! : _colour;
}

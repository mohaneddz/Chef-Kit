import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/views/screens/recipe/recipe_loading_page.dart';
import 'package:chefkit/views/widgets/recipe_generation_modal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens "What can I cook?" for whatever is in the user's kitchen.
void showCookSheet(
  BuildContext context, {
  required VoidCallback onChooseIngredients,
}) {
  final inventory = context.read<InventoryBloc>().state;
  final lang = inventory.currentLang;
  // Display name to the English name the backend expects.
  final names = {
    for (final item in inventory.available)
      item['name_$lang'] ?? item['name_en']!: item['key']!,
  };
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => RecipeGenerationModal(
      availableIngredients: names.keys.toList(),
      englishNames: names,
      onChooseIngredients: onChooseIngredients,
      onProceed: (maxMinutes, selected) => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RecipeLoadingPage(
            selectedIngredients: [for (final name in selected) names[name]!],
            displayIngredients: selected,
            maxMinutes: maxMinutes,
            language: Localizations.localeOf(context).languageCode,
          ),
        ),
      ),
    ),
  );
}

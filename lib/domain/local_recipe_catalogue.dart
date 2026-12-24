import 'dart:convert';

import 'package:chefkit/domain/models/recipe.dart';
import 'package:flutter/services.dart';

/// Recipes bundled with the app, shown when the server cannot be reached.
class LocalRecipeCatalogue {
  const LocalRecipeCatalogue();

  static Future<List<Recipe>>? _recipes;

  Future<List<Recipe>> load() => _recipes ??= _read();

  Future<List<Recipe>> _read() async {
    final source = await rootBundle.loadString('assets/data/recipes.json');
    return [
      for (final entry in json.decode(source) as List)
        Recipe.fromJson(entry as Map<String, dynamic>),
    ];
  }
}

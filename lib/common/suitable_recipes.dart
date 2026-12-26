import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/domain/food_avoidance.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

extension SuitableRecipes on BuildContext {
  /// Call in a page's build so it redraws when the avoided foods change.
  void watchAvoidedFoods() => watch<ComfortCubit?>();

  /// [recipes] without the foods the user chose to avoid.
  List<Recipe> suitable(List<Recipe> recipes) {
    final avoided = read<ComfortCubit?>()?.state.avoided ?? const {};
    return [
      for (final recipe in recipes)
        if (suits(recipe, avoided)) recipe,
    ];
  }
}

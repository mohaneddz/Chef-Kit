import '../../domain/models/chef.dart';
import '../../domain/models/recipe.dart';
import '../../domain/recipe_category.dart';

class DiscoveryState {
  final bool loading;
  final List<Chef> chefs;
  final List<Recipe> hotRecipes;
  final List<Recipe> seasonalRecipes;
  final Map<RecipeCategory, List<Recipe>> shelves;
  final String? error;

  /// Non-blocking error for like sync failures - shows snackbar, doesn't revert UI
  final String? syncError;

  /// True while the recipes shown come from the copy bundled with the app.
  final bool isOffline;

  DiscoveryState({
    this.isOffline = false,
    this.loading = false,
    this.chefs = const [],
    this.hotRecipes = const [],
    this.seasonalRecipes = const [],
    this.shelves = const {},
    this.error,
    this.syncError,
  });

  Set<String> get shownIds => {
    for (final recipe in [
      ...hotRecipes.take(4),
      ...seasonalRecipes.take(4),
      for (final shelf in shelves.values) ...shelf,
    ])
      recipe.id,
  };

  DiscoveryState copyWith({
    bool? loading,
    List<Chef>? chefs,
    List<Recipe>? hotRecipes,
    List<Recipe>? seasonalRecipes,
    Map<RecipeCategory, List<Recipe>>? shelves,
    String? error,
    String? syncError,
    bool? isOffline,
  }) => DiscoveryState(
    isOffline: isOffline ?? this.isOffline,
    loading: loading ?? this.loading,
    chefs: chefs ?? this.chefs,
    hotRecipes: hotRecipes ?? this.hotRecipes,
    seasonalRecipes: seasonalRecipes ?? this.seasonalRecipes,
    shelves: shelves ?? this.shelves,
    error: error,
    syncError: syncError,
  );
}

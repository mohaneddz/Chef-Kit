import '../../domain/models/recipe.dart';

class HotRecipesState {
  final bool loading;
  final List<Recipe> allRecipes;
  final List<Recipe> filteredRecipes;
  final Set<String> availableTags;
  final String selectedTag;
  final String? error;

  /// Non-blocking error for like sync failures - shows snackbar, doesn't revert UI
  final String? syncError;

  /// True while the recipes shown come from the copy bundled with the app.
  final bool isOffline;

  const HotRecipesState({
    this.loading = false,
    this.allRecipes = const [],
    this.filteredRecipes = const [],
    this.availableTags = const {},
    this.selectedTag = 'All',
    this.error,
    this.syncError,
    this.isOffline = false,
  });

  /// Helper getters for stats
  int get totalCount => allRecipes.length;
  int get trendingCount => allRecipes.where((r) => r.isTrending).length;
  int get favoritesCount => allRecipes.where((r) => r.isFavorite).length;

  HotRecipesState copyWith({
    bool? loading,
    List<Recipe>? allRecipes,
    List<Recipe>? filteredRecipes,
    Set<String>? availableTags,
    String? selectedTag,
    String? error,
    String? syncError,
    bool? isOffline,
  }) {
    return HotRecipesState(
      loading: loading ?? this.loading,
      allRecipes: allRecipes ?? this.allRecipes,
      filteredRecipes: filteredRecipes ?? this.filteredRecipes,
      availableTags: availableTags ?? this.availableTags,
      selectedTag: selectedTag ?? this.selectedTag,
      error: error,
      syncError: syncError,
      isOffline: isOffline ?? this.isOffline,
    );
  }
}

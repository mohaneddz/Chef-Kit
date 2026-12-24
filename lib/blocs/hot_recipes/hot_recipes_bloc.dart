import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/favorites_cache_service.dart';
import '../../domain/local_recipe_catalogue.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../../domain/models/recipe.dart';
import 'hot_recipes_events.dart';
import 'hot_recipes_state.dart';

class HotRecipesBloc extends Bloc<HotRecipesEvent, HotRecipesState> {
  final RecipeRepository recipeRepository;
  final FavoritesCacheService _cacheService = FavoritesCacheService();

  final LocalRecipeCatalogue catalogue;

  HotRecipesBloc({
    required this.recipeRepository,
    this.catalogue = const LocalRecipeCatalogue(),
  }) : super(const HotRecipesState()) {
    on<LoadHotRecipes>(_onLoad);
    on<FilterByTag>(_onFilterByTag);
    on<ToggleHotRecipeFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoad(
    LoadHotRecipes event,
    Emitter<HotRecipesState> emit,
  ) async {
    emit(state.copyWith(loading: true, error: null));
    try {
      var isOffline = false;
      List<Recipe> recipes;
      try {
        recipes = await recipeRepository.fetchHotRecipes();
      } catch (_) {
        recipes = await catalogue.load();
        isOffline = true;
      }

      // Extract unique tags from all recipes
      final tags = <String>{};
      for (final recipe in recipes) {
        tags.addAll(recipe.tags);
      }

      emit(
        state.copyWith(
          loading: false,
          isOffline: isOffline,
          allRecipes: recipes,
          filteredRecipes: recipes,
          availableTags: tags,
          selectedTag: 'All',
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void _onFilterByTag(FilterByTag event, Emitter<HotRecipesState> emit) {
    final tag = event.tag;
    List<Recipe> filtered;

    if (tag == 'All') {
      filtered = state.allRecipes;
    } else if (tag == 'Trending') {
      filtered = state.allRecipes.where((r) => r.isTrending).toList();
    } else {
      // Filter by specific tag
      filtered = state.allRecipes.where((r) => r.tags.contains(tag)).toList();
    }

    emit(state.copyWith(selectedTag: tag, filteredRecipes: filtered));
  }

  Future<void> _onToggleFavorite(
    ToggleHotRecipeFavorite event,
    Emitter<HotRecipesState> emit,
  ) async {
    // Optimistic update
    final updatedAllOptimistic = state.allRecipes.map((r) {
      if (r.id == event.recipeId) {
        return r.copyWith(isFavorite: !r.isFavorite);
      }
      return r;
    }).toList();
    final updatedFilteredOptimistic = state.filteredRecipes.map((r) {
      if (r.id == event.recipeId) {
        return r.copyWith(isFavorite: !r.isFavorite);
      }
      return r;
    }).toList();

    emit(
      state.copyWith(
        allRecipes: updatedAllOptimistic,
        filteredRecipes: updatedFilteredOptimistic,
      ),
    );

    try {
      await _cacheService.toggleFavorite(event.recipeId);
    } catch (_) {
      // The local copy is optional; the server result decides what is shown.
    }

    try {
      final updated = await recipeRepository.toggleFavorite(event.recipeId);
      Recipe replace(Recipe r) => r.id == updated.id ? updated : r;
      emit(
        state.copyWith(
          allRecipes: state.allRecipes.map(replace).toList(),
          filteredRecipes: state.filteredRecipes.map(replace).toList(),
        ),
      );
    } catch (_) {
      Recipe flip(Recipe r) =>
          r.id == event.recipeId ? r.copyWith(isFavorite: !r.isFavorite) : r;
      emit(
        state.copyWith(
          allRecipes: state.allRecipes.map(flip).toList(),
          filteredRecipes: state.filteredRecipes.map(flip).toList(),
          syncError: 'favoriteSyncFailed',
        ),
      );
    }
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/favorites_cache_service.dart';
import '../../domain/local_recipe_catalogue.dart';
import '../../domain/models/recipe.dart';
import '../../domain/recipe_category.dart';
import '../../domain/repositories/chef_repository.dart';
import '../../domain/repositories/recipe_repository.dart';
import 'discovery_events.dart';
import 'discovery_state.dart';

class DiscoveryBloc extends Bloc<DiscoveryEvent, DiscoveryState> {
  static const _shelfSize = 10;

  final ChefRepository chefRepository;
  final RecipeRepository recipeRepository;
  final LocalRecipeCatalogue catalogue;
  final FavoritesCacheService _cacheService = FavoritesCacheService();

  DiscoveryBloc({
    required this.chefRepository,
    required this.recipeRepository,
    this.catalogue = const LocalRecipeCatalogue(),
  }) : super(DiscoveryState()) {
    on<LoadDiscovery>(_onLoad);
    on<RefreshDiscovery>(_onRefresh);
    on<ToggleDiscoveryRecipeFavorite>(_onToggleFavorite);
  }

  Future<void> _onLoad(
    LoadDiscovery event,
    Emitter<DiscoveryState> emit,
  ) async {
    final hasServerData =
        state.hotRecipes.isNotEmpty && !state.isOffline && state.error == null;
    if (state.loading || hasServerData) return;

    emit(state.copyWith(loading: true));
    await _fetch(emit);
  }

  /// Keeps the current content on screen while asking the server again.
  Future<void> _onRefresh(
    RefreshDiscovery event,
    Emitter<DiscoveryState> emit,
  ) => _fetch(emit);

  Future<void> _fetch(Emitter<DiscoveryState> emit) async {
    Future<List<T>?> attempt<T>(Future<List<T>> Function() request) async {
      try {
        return await request();
      } catch (_) {
        return null;
      }
    }

    final (chefs, hot, seasonal) = await (
      attempt(chefRepository.fetchRecommendedChefs),
      attempt(recipeRepository.fetchHotRecipes),
      attempt(recipeRepository.fetchSeasonalRecipes),
    ).wait;

    if (hot != null) {
      emit(
        state.copyWith(
          loading: false,
          isOffline: false,
          chefs: chefs ?? state.chefs,
          hotRecipes: hot,
          seasonalRecipes: seasonal ?? state.seasonalRecipes,
        ),
      );
      await Future.wait([
        for (final category in RecipeCategory.shelves)
          attempt(
            () => recipeRepository.fetchRecipePage(
              category: category,
              limit: _shelfSize,
            ),
          ).then((recipes) {
            if (recipes == null) return;
            emit(
              state.copyWith(shelves: {...state.shelves, category: recipes}),
            );
          }),
      ]);
      return;
    }

    if (state.hotRecipes.isNotEmpty) {
      emit(state.copyWith(loading: false));
      return;
    }

    try {
      final saved = await catalogue.load();
      emit(
        state.copyWith(
          loading: false,
          isOffline: true,
          chefs: chefs ?? const [],
          hotRecipes: saved,
          seasonalRecipes: const [],
          shelves: {
            for (final category in RecipeCategory.shelves)
              category: saved.where(category.matches).take(_shelfSize).toList(),
          },
        ),
      );
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> _onToggleFavorite(
    ToggleDiscoveryRecipeFavorite event,
    Emitter<DiscoveryState> emit,
  ) async {
    void apply(Recipe Function(Recipe) change, {String? syncError}) {
      List<Recipe> mapped(List<Recipe> recipes) => [
        for (final recipe in recipes)
          recipe.id == event.recipeId ? change(recipe) : recipe,
      ];
      emit(
        state.copyWith(
          hotRecipes: mapped(state.hotRecipes),
          seasonalRecipes: mapped(state.seasonalRecipes),
          shelves: {
            for (final MapEntry(:key, :value) in state.shelves.entries)
              key: mapped(value),
          },
          syncError: syncError,
        ),
      );
    }

    Recipe flip(Recipe recipe) =>
        recipe.copyWith(isFavorite: !recipe.isFavorite);

    apply(flip);
    try {
      await _cacheService.toggleFavorite(event.recipeId);
    } catch (_) {
      // The local copy is optional; the server result decides what is shown.
    }
    try {
      final updated = await recipeRepository.toggleFavorite(event.recipeId);
      apply((_) => updated);
    } catch (_) {
      apply(flip, syncError: 'favoriteSyncFailed');
    }
  }
}

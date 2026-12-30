import 'package:chefkit/blocs/recipe_feed/recipe_feed_state.dart';
import 'package:chefkit/domain/local_recipe_catalogue.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_category.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Recipes loaded a page at a time as the user scrolls.
class RecipeFeedCubit extends Cubit<RecipeFeedState> {
  static const pageSize = 20;

  final RecipeRepository repository;
  final LocalRecipeCatalogue catalogue;

  /// Every recipe when null.
  final RecipeCategory? category;

  // Tells a page asked for before a restart from one asked for after it.
  int _run = 0;

  RecipeFeedCubit({
    required this.repository,
    this.category,
    this.catalogue = const LocalRecipeCatalogue(),
  }) : super(const RecipeFeedState());

  Future<void> loadMore() async {
    if (state.loading || state.ended) return;
    final run = _run;
    final offset = state.recipes.length;
    emit(state.copyWith(loading: true, failed: false));

    var ended = false;
    List<Recipe>? page;
    try {
      page = await repository.fetchRecipePage(
        category: category,
        offset: offset,
        limit: pageSize,
      );
      ended = page.length < pageSize;
    } catch (_) {
      if (offset == 0) {
        page = await _savedRecipes();
        ended = page != null;
      }
    }
    if (isClosed || run != _run) return;

    emit(
      page == null
          ? state.copyWith(loading: false, failed: true)
          : state.copyWith(
              loading: false,
              ended: ended,
              recipes: [...state.recipes, ...page],
            ),
    );
  }

  Future<List<Recipe>?> _savedRecipes() async {
    try {
      return [
        for (final recipe in await catalogue.load())
          if (category?.matches(recipe) ?? true) recipe,
      ];
    } catch (_) {
      return null;
    }
  }

  void restart() {
    _run++;
    emit(const RecipeFeedState());
  }

  Future<void> toggleFavorite(String recipeId) async {
    void flip({bool failed = false}) => emit(
      state.copyWith(
        favoriteFailures: state.favoriteFailures + (failed ? 1 : 0),
        recipes: [
          for (final recipe in state.recipes)
            recipe.id == recipeId
                ? recipe.copyWith(isFavorite: !recipe.isFavorite)
                : recipe,
        ],
      ),
    );

    flip();
    try {
      await repository.toggleFavorite(recipeId);
    } catch (_) {
      if (!isClosed) flip(failed: true);
    }
  }
}

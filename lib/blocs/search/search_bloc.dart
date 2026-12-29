import 'package:flutter_bloc/flutter_bloc.dart';
import '../../common/recipe_text.dart';
import '../../domain/local_recipe_catalogue.dart';
import '../../domain/models/chef.dart';
import '../../domain/models/recipe.dart';
import '../../domain/repositories/chef_repository.dart';
import '../../domain/repositories/recipe_repository.dart';
import 'search_events.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final ChefRepository chefRepository;
  final RecipeRepository recipeRepository;
  final LocalRecipeCatalogue catalogue;

  Future<List<Chef>>? _chefs;
  Future<List<Recipe>>? _recipes;
  String _recipesQuery = '';

  SearchBloc({
    required this.chefRepository,
    required this.recipeRepository,
    this.catalogue = const LocalRecipeCatalogue(),
  }) : super(const SearchState()) {
    on<SearchQueryChanged>(_onQueryChanged);
    on<SearchTimeLimitChanged>(_onTimeLimitChanged);
    on<ClearSearch>(_onClear);
  }

  Future<List<Chef>> _loadChefs() async {
    try {
      return await chefRepository.fetchAllChefs();
    } catch (_) {
      return const [];
    }
  }

  Future<List<Recipe>> _loadRecipes(String query) async {
    try {
      return await recipeRepository.fetchAllRecipes(query: query);
    } catch (_) {
      return catalogue.load();
    }
  }

  Future<void> _onQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.copyWith(query: event.query.trim()));
    await _search(emit, debounce: true);
  }

  Future<void> _onTimeLimitChanged(
    SearchTimeLimitChanged event,
    Emitter<SearchState> emit,
  ) async {
    emit(state.withTimeLimit(event.minutes));
    await _search(emit);
  }

  Future<void> _search(
    Emitter<SearchState> emit, {
    bool debounce = false,
  }) async {
    final query = state.query;
    final limit = state.maxMinutes;
    if (!state.isActive) {
      emit(state.copyWith(loading: false, chefs: [], recipes: []));
      return;
    }

    emit(state.copyWith(loading: true));
    if (debounce) await Future.delayed(const Duration(milliseconds: 300));
    bool isStale() => query != state.query || limit != state.maxMinutes;
    if (isStale()) return;

    try {
      if (query != _recipesQuery) {
        _recipes = null;
        _recipesQuery = query;
      }
      final recipes = await (_recipes ??= _loadRecipes(query));
      final chefs = await (_chefs ??= _loadChefs());
      if (isStale()) return;
      final needle = query.toLowerCase();
      emit(
        state.copyWith(
          loading: false,
          chefs: [
            if (query.isNotEmpty)
              for (final chef in chefs)
                if (chef.name.toLowerCase().contains(needle)) chef,
          ],
          recipes: [
            for (final recipe in recipes)
              if (recipe.matchesQuery(query) &&
                  (limit == null ||
                      (recipe.totalMinutes > 0 &&
                          recipe.totalMinutes <= limit)))
                recipe,
          ],
        ),
      );
    } catch (e) {
      _recipes = null;
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  void _onClear(ClearSearch event, Emitter<SearchState> emit) {
    emit(const SearchState());
  }
}

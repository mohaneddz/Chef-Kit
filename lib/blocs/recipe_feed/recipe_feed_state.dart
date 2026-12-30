import 'package:chefkit/domain/models/recipe.dart';

class RecipeFeedState {
  final List<Recipe> recipes;
  final bool loading;

  /// The last page has been shown.
  final bool ended;
  final bool failed;

  /// Changes each time saving a favourite fails.
  final int favoriteFailures;

  const RecipeFeedState({
    this.recipes = const [],
    this.loading = false,
    this.ended = false,
    this.failed = false,
    this.favoriteFailures = 0,
  });

  bool get canLoad => !loading && !ended && !failed;

  RecipeFeedState copyWith({
    List<Recipe>? recipes,
    bool? loading,
    bool? ended,
    bool? failed,
    int? favoriteFailures,
  }) => RecipeFeedState(
    recipes: recipes ?? this.recipes,
    loading: loading ?? this.loading,
    ended: ended ?? this.ended,
    failed: failed ?? this.failed,
    favoriteFailures: favoriteFailures ?? this.favoriteFailures,
  );
}

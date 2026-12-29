import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/recipe_results/recipe_results_bloc.dart';
import 'package:chefkit/blocs/recipe_results/recipe_results_events.dart';
import 'package:chefkit/blocs/recipe_results/recipe_results_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/offline_notice.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeResultsPage extends StatelessWidget {
  final List<String> selectedIngredients;
  final List<String>? displayIngredients;
  final List<Recipe> initialRecipes;
  final int? maxMinutes;
  final bool isOffline;

  const RecipeResultsPage({
    super.key,
    required this.selectedIngredients,
    required this.initialRecipes,
    this.displayIngredients,
    this.maxMinutes,
    this.isOffline = false,
  });

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final l10n = AppLocalizations.of(context)!;
    final names = displayIngredients ?? selectedIngredients;
    final pantry = [
      for (final item in context.watch<InventoryBloc>().state.available)
        item['key']!,
    ];

    return BlocProvider(
      create: (context) =>
          RecipeResultsBloc(recipeRepository: context.read<RecipeRepository>())
            ..add(SetRecipeResults(initialRecipes)),
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.recipeResultsTitle)),
        body: BlocConsumer<RecipeResultsBloc, RecipeResultsState>(
          listenWhen: (previous, current) =>
              current.syncError != null &&
              previous.syncError != current.syncError,
          listener: (context, state) => showFavoriteSyncError(context),
          builder: (context, state) {
            final matched = context.suitable(state.matchedRecipes);
            if (matched.isEmpty) {
              return StateMessage(
                art: StateArt.nothingFound,
                title: l10n.noMatchesTitle,
                message: l10n.noMatchesMessage,
                actionLabel: l10n.changeSearch,
                onAction: () => Navigator.pop(context),
              );
            }
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  sliver: SliverList.list(
                    children: [
                      if (isOffline) const OfflineNotice(),
                      Text(
                        [
                          l10n.recipesFound(matched.length),
                          l10n.bestMatchesFirst,
                        ].join(' · '),
                        style: TextStyle(color: context.mutedText),
                      ),
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        shape: const Border(),
                        collapsedShape: const Border(),
                        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                        title: Text(
                          [
                            l10n.ingredientsUsed(names.length),
                            if (maxMinutes != null)
                              l10n.withinTime(
                                formatDuration(l10n, maxMinutes!),
                              ),
                          ].join(' · '),
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        children: [Text(names.join(', '))],
                      ),
                    ],
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverGrid.builder(
                    gridDelegate: recipeGridDelegate(context, showsMatch: true),
                    itemCount: matched.length,
                    itemBuilder: (context, index) {
                      final recipe = matched[index];
                      final match = matchIngredients(recipe, pantry);
                      return RecipeCardWidget(
                        recipe: recipe,
                        matchLabel: match.total == 0
                            ? null
                            : l10n.ownedOfTotal(
                                match.owned.length,
                                match.total,
                              ),
                        onFavoritePressed: () {
                          if (context.read<AuthCubit>().state.userId == null) {
                            showLoginRequiredModal(
                              context,
                              customMessage: l10n.loginRequiredFavorites,
                            );
                            return;
                          }
                          context.read<RecipeResultsBloc>().add(
                            ToggleRecipeResultFavorite(recipe.id),
                          );
                        },
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => RecipeDetailsPage(recipe: recipe),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

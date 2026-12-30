import 'dart:math';

import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/recipe_feed/recipe_feed_cubit.dart';
import 'package:chefkit/blocs/recipe_feed/recipe_feed_state.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A recipe grid that asks for its next page when its end comes near.
class RecipeFeedSliver extends StatelessWidget {
  final RecipeFeedCubit feed;

  /// Recipes already shown elsewhere on the page.
  final Set<String> hiddenIds;

  /// Builds what goes between runs of cards, so a long list has places to
  /// rest. Without it the grid is unbroken.
  final Widget Function(int index)? breakBuilder;

  static const _cardsBetweenBreaks = 8;

  const RecipeFeedSliver({
    super.key,
    required this.feed,
    this.hiddenIds = const {},
    this.breakBuilder,
  });

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<RecipeFeedCubit, RecipeFeedState>(
      bloc: feed,
      listenWhen: (previous, current) =>
          current.favoriteFailures > previous.favoriteFailures,
      listener: (context, state) => showFavoriteSyncError(context),
      builder: (context, state) {
        final recipes = [
          for (final recipe in context.suitable(state.recipes))
            if (!hiddenIds.contains(recipe.id)) recipe,
        ];
        final run = breakBuilder == null ? recipes.length : _cardsBetweenBreaks;
        return SliverMainAxisGroup(
          slivers: [
            for (var start = 0; start < recipes.length; start += run) ...[
              if (start > 0)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  sliver: SliverToBoxAdapter(
                    child: breakBuilder!(start ~/ run - 1),
                  ),
                ),
              SliverGrid.builder(
                gridDelegate: recipeGridDelegate(context),
                itemCount: min(run, recipes.length - start),
                itemBuilder: (context, index) {
                  final recipe = recipes[start + index];
                  return RecipeCardWidget(
                    recipe: recipe,
                    onFavoritePressed: () {
                      if (context.read<AuthCubit>().state.userId == null) {
                        showLoginRequiredModal(
                          context,
                          customMessage: l10n.loginRequiredFavorites,
                        );
                        return;
                      }
                      feed.toggleFavorite(recipe.id);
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
            ],
            SliverLayoutBuilder(
              builder: (context, constraints) {
                // Some cache extent is left only when the end is close.
                if (constraints.remainingCacheExtent > 0 && state.canLoad) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (context.mounted && feed.state.canLoad) feed.loadMore();
                  });
                }
                return SliverToBoxAdapter(child: _footer(l10n, state, recipes));
              },
            ),
          ],
        );
      },
    );
  }

  Widget _footer(
    AppLocalizations l10n,
    RecipeFeedState state,
    List<Recipe> shown,
  ) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 24),
    child: Center(
      child: state.failed
          ? OutlinedButton(onPressed: feed.loadMore, child: Text(l10n.retry))
          : state.ended
          ? Text(shown.isEmpty ? l10n.noRecipesFound : l10n.endOfRecipes)
          : const CircularProgressIndicator(),
    ),
  );
}

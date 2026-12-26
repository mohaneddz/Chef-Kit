import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/hot_recipes/hot_recipes_bloc.dart';
import 'package:chefkit/blocs/hot_recipes/hot_recipes_events.dart';
import 'package:chefkit/blocs/hot_recipes/hot_recipes_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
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

class AllHotRecipesPage extends StatelessWidget {
  const AllHotRecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HotRecipesBloc(recipeRepository: context.read<RecipeRepository>())
            ..add(LoadHotRecipes()),
      child: const _AllHotRecipesView(),
    );
  }
}

class _AllHotRecipesView extends StatefulWidget {
  const _AllHotRecipesView();

  @override
  State<_AllHotRecipesView> createState() => _AllHotRecipesViewState();
}

class _AllHotRecipesViewState extends State<_AllHotRecipesView> {
  static const _timeLimits = [null, 15, 30, 60];
  static const _tagCount = 10;

  int? _maxMinutes;

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final l10n = AppLocalizations.of(context)!;

    return BlocConsumer<HotRecipesBloc, HotRecipesState>(
      listenWhen: (previous, current) =>
          current.syncError != null && previous.syncError != current.syncError,
      listener: (context, state) => showFavoriteSyncError(context),
      builder: (context, state) => Scaffold(
        appBar: AppBar(
          title: Text(state.isOffline ? l10n.allRecipes : l10n.hotRecipes),
        ),
        body: _body(l10n, state),
      ),
    );
  }

  Widget _body(AppLocalizations l10n, HotRecipesState state) {
    if (state.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: l10n.connectionIssue,
        message: l10n.connectionIssueMessage,
        actionLabel: l10n.retry,
        onAction: () => context.read<HotRecipesBloc>().add(LoadHotRecipes()),
      );
    }

    final limit = _maxMinutes;
    final shown = [
      for (final recipe in context.suitable(state.filteredRecipes))
        if (limit == null ||
            (recipe.totalMinutes > 0 && recipe.totalMinutes <= limit))
          recipe,
    ];

    // A short list of the most used tags keeps the choice manageable.
    final counts = <String, int>{};
    for (final recipe in state.allRecipes) {
      for (final tag in recipe.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final tags = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: SliverList.list(
            children: [
              if (state.isOffline)
                OfflineNotice(
                  onRetry: () =>
                      context.read<HotRecipesBloc>().add(LoadHotRecipes()),
                ),
              _chipRow([
                for (final minutes in _timeLimits)
                  ChoiceChip(
                    label: Text(
                      minutes == null
                          ? l10n.anyTime
                          : l10n.withinTime(formatDuration(l10n, minutes)),
                    ),
                    selected: _maxMinutes == minutes,
                    selectedColor: context.brandTint,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) => setState(() => _maxMinutes = minutes),
                  ),
              ]),
              _chipRow([
                _tagChip('All', l10n.filterAll, state.selectedTag),
                if (state.trendingCount > 0)
                  _tagChip('Trending', l10n.filterTrending, state.selectedTag),
                for (final tag in tags.take(_tagCount))
                  _tagChip(tag, tag, state.selectedTag),
              ]),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  l10n.recipesFound(shown.length),
                  style: TextStyle(color: context.mutedText),
                ),
              ),
            ],
          ),
        ),
        if (shown.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: StateMessage(
              icon: Icons.restaurant_menu,
              title: l10n.noRecipesFound,
              actionLabel: l10n.clearFilters,
              onAction: () {
                setState(() => _maxMinutes = null);
                context.read<HotRecipesBloc>().add(FilterByTag('All'));
              },
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            sliver: SliverGrid.builder(
              gridDelegate: recipeGridDelegate(context),
              itemCount: shown.length,
              itemBuilder: (context, index) {
                final recipe = shown[index];
                return RecipeCardWidget(
                  recipe: recipe,
                  heroTag: 'recipe_${recipe.id}',
                  onFavoritePressed: () {
                    if (context.read<AuthCubit>().state.userId == null) {
                      showLoginRequiredModal(
                        context,
                        customMessage: l10n.loginRequiredFavorites,
                      );
                      return;
                    }
                    context.read<HotRecipesBloc>().add(
                      ToggleHotRecipeFavorite(recipe.id),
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
  }

  Widget _chipRow(List<Widget> chips) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: 8, children: chips),
  );

  Widget _tagChip(String tag, String label, String selected) => ChoiceChip(
    label: Text(label),
    selected: selected == tag,
    selectedColor: context.brandTint,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    onSelected: (_) => context.read<HotRecipesBloc>().add(FilterByTag(tag)),
  );
}

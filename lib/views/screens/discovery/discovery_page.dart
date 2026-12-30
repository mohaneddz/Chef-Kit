import 'dart:math';

import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/views/widgets/cook_sheet.dart';
import 'package:chefkit/views/widgets/discovery_blocks.dart';
import 'package:chefkit/views/widgets/discovery_hero.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:chefkit/blocs/discovery/discovery_bloc.dart';
import 'package:chefkit/blocs/discovery/discovery_events.dart';
import 'package:chefkit/blocs/discovery/discovery_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_category.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/blocs/recipe_feed/recipe_feed_cubit.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/discovery/all_chefs_page.dart';
import 'package:chefkit/views/screens/discovery/all_hot_recipes_page.dart';
import 'package:chefkit/views/screens/discovery/category_page.dart';
import 'package:chefkit/views/screens/discovery/search_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/offline_notice.dart';
import 'package:chefkit/views/widgets/profile/chef_row.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:chefkit/views/widgets/recipe/recipe_feed_sliver.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/section_header_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/top_navbar.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeDiscoveryScreen extends StatefulWidget {
  /// Shows the inventory tab, so the navigation bar stays.
  final VoidCallback onChooseIngredients;

  const RecipeDiscoveryScreen({super.key, required this.onChooseIngredients});

  @override
  State<RecipeDiscoveryScreen> createState() => _RecipeDiscoveryScreenState();
}

class _RecipeDiscoveryScreenState extends State<RecipeDiscoveryScreen> {
  static const _shelfCardWidth = 172.0;

  late final RecipeFeedCubit _feed;

  @override
  void initState() {
    super.initState();
    _feed = RecipeFeedCubit(repository: context.read<RecipeRepository>());
    context.read<DiscoveryBloc>().add(LoadDiscovery());
  }

  @override
  void dispose() {
    _feed.close();
    super.dispose();
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _refresh() {
    _feed.restart();
    final bloc = context.read<DiscoveryBloc>()..add(RefreshDiscovery());
    return bloc.stream
        .firstWhere((state) => !state.loading)
        .timeout(const Duration(seconds: 15), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: TopNavBar(
        title: l10n.discoverRecipes,
        subtitle: l10n.findYourNextFavoriteMeal,
        art: HeaderArt.skillet,
      ),
      body: BlocConsumer<DiscoveryBloc, DiscoveryState>(
        listenWhen: (previous, current) =>
            current.syncError != null &&
            previous.syncError != current.syncError,
        listener: (context, state) => showFavoriteSyncError(context),
        builder: (context, state) {
          if (state.loading && state.hotRecipes.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.error != null) {
            return StateMessage(
              art: StateArt.offline,
              title: l10n.connectionIssue,
              message: l10n.connectionIssueMessage,
              actionLabel: l10n.retry,
              onAction: () =>
                  context.read<DiscoveryBloc>().add(LoadDiscovery()),
            );
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            color: context.brandText,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  sliver: SliverList.list(children: _sections(l10n, state)),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: RecipeFeedSliver(
                    feed: _feed,
                    // Offline, the feed is the full list of saved recipes.
                    hiddenIds: state.isOffline ? const {} : state.shownIds,
                    breakBuilder: (index) => _break(state, index),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _sections(AppLocalizations l10n, DiscoveryState state) => [
    if (state.chefs.isNotEmpty) ...[
      SectionHeaderWidget(
        title: l10n.recommendedChefs,
        emoji: '👨‍🍳',
        onSeeAllPressed: () => _open(const AllChefsPage()),
      ),
      const SizedBox(height: 8),
      ChefRow(chefs: state.chefs.take(12).toList()),
      const SizedBox(height: 16),
    ],
    SearchBarWidget(
      hintText: l10n.searchRecipesOrChefs,
      onTap: () => _open(const SearchPage()),
    ),
    const SizedBox(height: 16),
    if (!(context.watch<ComfortCubit?>()?.state.hasSimpleLayout ?? false)) ...[
      DiscoveryHero(
        onCook: () => showCookSheet(
          context,
          onChooseIngredients: widget.onChooseIngredients,
        ),
      ),
    ],
    _categories(l10n),
    const SizedBox(height: 8),
    if (state.isOffline) OfflineNotice(onRetry: _refresh),
    SectionHeaderWidget(
      title: state.isOffline ? l10n.allRecipes : l10n.hotRecipes,
      emoji: '🔥',
      onSeeAllPressed: () => _open(const AllHotRecipesPage()),
    ),
    const SizedBox(height: 8),
    _grid(context.suitable(state.hotRecipes), heroPrefix: 'recipe'),
    ..._todaysPick(state),
    ..._shelf(l10n, state, RecipeCategory.shelves.first),
    const SizedBox(height: 24),
    CookingTipCard(date: DateTime.now()),
    if (state.seasonalRecipes.isNotEmpty) ...[
      const SizedBox(height: 24),
      SectionHeaderWidget(title: l10n.seasonalDelights, emoji: '🍂'),
      const SizedBox(height: 8),
      _grid(context.suitable(state.seasonalRecipes)),
    ],
    for (final (index, category) in RecipeCategory.shelves.indexed.skip(1)) ...[
      ..._shelf(l10n, state, category),
      if (index == 2) ...[
        const SizedBox(height: 24),
        SurpriseCard(onTap: () => _surprise(state)),
      ],
    ],
    const SizedBox(height: 24),
    SectionHeaderWidget(title: l10n.moreRecipes, emoji: '🍽️'),
    const SizedBox(height: 8),
  ];

  /// The endless list takes turns between a tip, the categories and a
  /// random pick.
  Widget _break(DiscoveryState state, int index) => switch (index % 3) {
    0 => CookingTipCard(
      date: DateTime.now().add(Duration(days: 1 + index ~/ 3)),
    ),
    1 => CategoryTiles(
      onSelected: (category) => _open(CategoryPage(category: category)),
    ),
    _ => SurpriseCard(onTap: () => _surprise(state)),
  };

  /// A recipe the grids above do not already show, a different one each day.
  List<Widget> _todaysPick(DiscoveryState state) {
    final unseen = context.suitable([
      ...state.seasonalRecipes.skip(4),
      ...state.hotRecipes.skip(4),
    ]);
    if (unseen.isEmpty) return const [];
    final day = DateTime.now().difference(DateTime(2026)).inDays;
    final recipe = unseen[day % unseen.length];
    return [
      const SizedBox(height: 24),
      TodaysPickCard(
        recipe: recipe,
        onTap: () => _open(RecipeDetailsPage(recipe: recipe)),
      ),
    ];
  }

  void _surprise(DiscoveryState state) {
    final recipes = context.suitable([
      ...state.hotRecipes,
      ...state.seasonalRecipes,
      for (final shelf in state.shelves.values) ...shelf,
    ]);
    if (recipes.isEmpty) return;
    _open(RecipeDetailsPage(recipe: recipes[Random().nextInt(recipes.length)]));
  }

  Widget _categories(AppLocalizations l10n) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      spacing: 8,
      children: [
        for (final category in RecipeCategory.values)
          ActionChip(
            avatar: ExcludeSemantics(child: Text(category.emoji)),
            label: Text(category.label(l10n)),
            materialTapTargetSize: MaterialTapTargetSize.padded,
            onPressed: () => _open(CategoryPage(category: category)),
          ),
      ],
    ),
  );

  List<Widget> _shelf(
    AppLocalizations l10n,
    DiscoveryState state,
    RecipeCategory category,
  ) {
    final recipes = context.suitable(state.shelves[category] ?? const []);
    if (recipes.isEmpty) return const [];
    return [
      const SizedBox(height: 24),
      SectionHeaderWidget(
        title: category.label(l10n),
        emoji: category.emoji,
        onSeeAllPressed: () => _open(CategoryPage(category: category)),
      ),
      const SizedBox(height: 8),
      SizedBox(
        height: recipeCardHeight(context),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          itemCount: recipes.length,
          separatorBuilder: (_, _) => const SizedBox(width: 16),
          itemBuilder: (context, index) =>
              SizedBox(width: _shelfCardWidth, child: _card(recipes[index])),
        ),
      ),
    ];
  }

  Widget _grid(List<Recipe> recipes, {String? heroPrefix}) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: recipeGridDelegate(context),
      itemCount: recipes.length.clamp(0, 4),
      itemBuilder: (context, index) => Rise(
        order: index,
        child: _card(recipes[index], heroPrefix: heroPrefix),
      ),
    );
  }

  Widget _card(Recipe recipe, {String? heroPrefix}) => RecipeCardWidget(
    recipe: recipe,
    heroTag: heroPrefix == null ? null : '${heroPrefix}_${recipe.id}',
    onFavoritePressed: () {
      if (context.read<AuthCubit>().state.userId == null) {
        showLoginRequiredModal(
          context,
          customMessage: AppLocalizations.of(context)!.loginRequiredFavorites,
        );
        return;
      }
      context.read<DiscoveryBloc>().add(
        ToggleDiscoveryRecipeFavorite(recipe.id),
      );
    },
    onTap: () => _open(RecipeDetailsPage(recipe: recipe)),
  );
}

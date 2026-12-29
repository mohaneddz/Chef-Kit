import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/views/widgets/cook_sheet.dart';
import 'package:chefkit/views/widgets/discovery_hero.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:chefkit/blocs/discovery/discovery_bloc.dart';
import 'package:chefkit/blocs/discovery/discovery_events.dart';
import 'package:chefkit/blocs/discovery/discovery_state.dart';
import 'package:chefkit/blocs/notifications/notifications_bloc.dart';
import 'package:chefkit/blocs/notifications/notifications_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/discovery/all_chefs_page.dart';
import 'package:chefkit/views/screens/discovery/all_hot_recipes_page.dart';
import 'package:chefkit/views/screens/discovery/search_page.dart';
import 'package:chefkit/views/screens/notifications_page.dart';
import 'package:chefkit/views/screens/profile/chef_profile_public_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/offline_notice.dart';
import 'package:chefkit/views/widgets/profile/chef_card_widget.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/section_header_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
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
  static const _quickLimit = 30;

  @override
  void initState() {
    super.initState();
    context.read<DiscoveryBloc>().add(LoadDiscovery());
  }

  void _open(Widget page) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => page));

  Future<void> _refresh() {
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
      appBar: AppBar(
        toolbarHeight: 40 + MediaQuery.textScalerOf(context).scale(44),
        flexibleSpace: const HeaderBackdrop(),
        scrolledUnderElevation: 0,
        titleSpacing: 20,
        centerTitle: false,
        title: HeaderTitle(
          art: HeaderArt.skillet,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AccentTitle(l10n.discoverRecipes, size: 24),
              Text(
                l10n.findYourNextFavoriteMeal,
                style: TextStyle(color: context.mutedText, fontSize: 14),
              ),
            ],
          ),
        ),
        actions: [
          BlocBuilder<NotificationsBloc, NotificationsState>(
            builder: (context, state) => IconButton(
              tooltip: l10n.notificationsTitle,
              onPressed: () => _open(NotificationsPage()),
              icon: Badge(
                isLabelVisible:
                    state is NotificationsLoaded && state.unreadCount > 0,
                smallSize: 10,
                backgroundColor: AppColors.red600,
                child: const Icon(Icons.notifications_outlined),
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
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

          final quick = [
            for (final recipe in context.suitable(state.hotRecipes))
              if (recipe.totalMinutes > 0 && recipe.totalMinutes <= _quickLimit)
                recipe,
          ];

          return RefreshIndicator(
            onRefresh: _refresh,
            color: context.brandText,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                SearchBarWidget(
                  hintText: l10n.searchRecipesOrChefs,
                  onTap: () => _open(const SearchPage()),
                ),
                const SizedBox(height: 16),
                if (!(context.watch<ComfortCubit?>()?.state.hasSimpleLayout ??
                    false)) ...[
                  DiscoveryHero(
                    onCook: () => showCookSheet(
                      context,
                      onChooseIngredients: widget.onChooseIngredients,
                    ),
                  ),
                ],
                if (state.isOffline)
                  OfflineNotice(
                    onRetry: () =>
                        context.read<DiscoveryBloc>().add(RefreshDiscovery()),
                  ),
                SectionHeaderWidget(
                  title: state.isOffline ? l10n.allRecipes : l10n.hotRecipes,
                  emoji: '🔥',
                  onSeeAllPressed: () => _open(const AllHotRecipesPage()),
                ),
                const SizedBox(height: 8),
                _grid(context.suitable(state.hotRecipes), heroPrefix: 'recipe'),
                if (state.isOffline && quick.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeaderWidget(title: l10n.quickRecipes, emoji: '⏱️'),
                  const SizedBox(height: 8),
                  _grid(quick),
                ],
                if (state.seasonalRecipes.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeaderWidget(
                    title: l10n.seasonalDelights,
                    emoji: '🍲',
                  ),
                  const SizedBox(height: 8),
                  _grid(context.suitable(state.seasonalRecipes)),
                ],
                if (state.chefsOnFire.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  SectionHeaderWidget(
                    title: l10n.chefs,
                    emoji: '👨‍🍳',
                    onSeeAllPressed: () => _open(const AllChefsPage()),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    clipBehavior: Clip.none,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 16,
                      children: [
                        for (final chef in state.chefsOnFire)
                          ChefCardWidget(
                            name: chef.name,
                            imageUrl: chef.imageUrl,
                            isOnFire: chef.isOnFire,
                            onTap: () =>
                                _open(ChefProfilePublicPage(chefId: chef.id)),
                          ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _grid(List<Recipe> recipes, {String? heroPrefix}) {
    return GridView.builder(
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: recipeGridDelegate(context),
      itemCount: recipes.length.clamp(0, 4),
      itemBuilder: (context, index) {
        final recipe = recipes[index];
        return Rise(
          order: index,
          child: RecipeCardWidget(
            recipe: recipe,
            heroTag: heroPrefix == null ? null : '${heroPrefix}_${recipe.id}',
            onFavoritePressed: () {
              if (context.read<AuthCubit>().state.userId == null) {
                showLoginRequiredModal(
                  context,
                  customMessage: AppLocalizations.of(
                    context,
                  )!.loginRequiredFavorites,
                );
                return;
              }
              context.read<DiscoveryBloc>().add(
                ToggleDiscoveryRecipeFavorite(recipe.id),
              );
            },
            onTap: () => _open(RecipeDetailsPage(recipe: recipe)),
          ),
        );
      },
    );
  }
}

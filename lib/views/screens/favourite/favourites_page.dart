import 'package:chefkit/common/constants.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/favourites/recipes_grid.dart';
import 'package:chefkit/blocs/favourites/favourites_bloc.dart';
import 'package:chefkit/blocs/favourites/favourites_events.dart';
import 'package:chefkit/blocs/favourites/favourites_state.dart';
import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/top_navbar.dart';
import 'package:chefkit/views/screens/authentication/singup_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chefkit/l10n/app_localizations.dart';

class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  Locale? _currentLocale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newLocale = Localizations.localeOf(context);
    if (_currentLocale != newLocale) {
      _currentLocale = newLocale;
      _load();
    }
  }

  void _load() {
    final l10n = AppLocalizations.of(context)!;
    context.read<FavouritesBloc>().add(
      LoadFavourites(
        allSavedText: l10n.allSaved,
        recipeText: l10n.recipeSingular,
        recipesText: l10n.recipePlural,
        locale: Localizations.localeOf(context).languageCode,
        otherText: l10n.otherCategory,
      ),
    );
  }

  Future<void> _refresh() async {
    final l10n = AppLocalizations.of(context)!;
    context.read<FavouritesBloc>().add(
      RefreshFavourites(
        allSavedText: l10n.allSaved,
        recipeText: l10n.recipeSingular,
        recipesText: l10n.recipePlural,
        locale: Localizations.localeOf(context).languageCode,
        otherText: l10n.otherCategory,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final userId = context.watch<AuthCubit>().state.userId;
    if (userId == null) {
      return _buildGuestFavouritesView(context, theme);
    }

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: TopNavBar(
        title: AppLocalizations.of(context)!.favouritesTitle,
        subtitle: AppLocalizations.of(context)!.favouritesSubtitle,
        art: HeaderArt.recipeBook,
      ),
      body: BlocListener<FavouritesBloc, FavouritesState>(
        listenWhen: (prev, curr) =>
            curr.syncError != null && prev.syncError != curr.syncError,
        listener: (context, state) => showFavoriteSyncError(context),
        child: BlocBuilder<FavouritesBloc, FavouritesState>(
          builder: (context, state) {
            if (state.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            final l10n = AppLocalizations.of(context)!;
            if (state.error != null) {
              return StateMessage(
                art: StateArt.offline,
                title: l10n.favouritesLoadFailed,
                message: l10n.connectionIssueMessage,
                actionLabel: l10n.retry,
                onAction: _load,
              );
            }
            final hasFavourites =
                state.categories.isNotEmpty &&
                (state.categories.first['recipes'] as List).isNotEmpty;
            if (!hasFavourites) {
              return RefreshIndicator(
                onRefresh: _refresh,
                color: context.brandText,
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: StateMessage(
                        art: StateArt.noFavourites,
                        title: l10n.noFavouritesYet,
                        message: l10n.noFavouritesMessage,
                      ),
                    ),
                  ],
                ),
              );
            }
            return RefreshIndicator(
              onRefresh: _refresh,
              color: context.brandText,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                children: [
                  SearchBarWidget(
                    hintText: l10n.searchYourRecipes,
                    onChanged: (query) => context.read<FavouritesBloc>().add(
                      SearchFavourites(query),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _categories(state),
                  const SizedBox(height: 16),
                  if (state.displayRecipes.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: state.searchQuery.isEmpty
                          ? StateMessage(
                              art: StateArt.noFavourites,
                              title: l10n.noSavedItems,
                              message: l10n.startSavingRecipes,
                            )
                          : StateMessage(
                              art: StateArt.nothingFound,
                              title: l10n.noMatchingRecipes,
                              message: l10n.tryDifferentSearch,
                            ),
                    )
                  else
                    RecipesGrid(
                      recipes: state.displayRecipes,
                      onFavoriteToggle: (recipe) => context
                          .read<FavouritesBloc>()
                          .add(ToggleFavoriteRecipe(recipe.id)),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _categories(FavouritesState state) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 8,
        children: [
          for (final (index, category) in state.categories.indexed)
            ChoiceChip(
              label: Text(
                '${category['title']} (${(category['recipes'] as List).length})',
              ),
              selected: index == state.selectedCategoryIndex,
              selectedColor: context.brandTint,
              labelStyle: index == state.selectedCategoryIndex
                  ? TextStyle(color: context.brandText)
                  : null,
              checkmarkColor: context.brandText,
              onSelected: (_) =>
                  context.read<FavouritesBloc>().add(SelectCategory(index)),
            ),
        ],
      ),
    );
  }

  Widget _buildGuestFavouritesView(BuildContext context, ThemeData theme) {
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: TopNavBar(
        title: loc.favouritesTitle,
        subtitle: loc.favouritesSubtitle,
        art: HeaderArt.recipeBook,
      ),
      body: StateMessage(
        art: StateArt.signIn,
        title: loc.loginRequiredTitle,
        message: loc.loginRequiredFavorites,
        actionLabel: loc.signUp,
        onAction: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SingupPage()),
        ),
      ),
    );
  }
}

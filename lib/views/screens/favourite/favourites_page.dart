import 'package:chefkit/common/constants.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/favourites/categories_carousel.dart';
import 'package:chefkit/views/widgets/favourites/recipes_grid.dart';
import 'package:chefkit/blocs/favourites/favourites_bloc.dart';
import 'package:chefkit/blocs/favourites/favourites_events.dart';
import 'package:chefkit/blocs/favourites/favourites_state.dart';
import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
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
  PageController? _pageController;
  Locale? _currentLocale;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newLocale = Localizations.localeOf(context);
    if (_currentLocale != newLocale) {
      _currentLocale = newLocale;
      context.read<FavouritesBloc>().add(
        LoadFavourites(
          allSavedText: AppLocalizations.of(context)!.allSaved,
          recipeText: AppLocalizations.of(context)!.recipeSingular,
          recipesText: AppLocalizations.of(context)!.recipePlural,
          locale: newLocale.languageCode,
          otherText: AppLocalizations.of(context)!.otherCategory,
        ),
      );
    }
  }

  @override
  void dispose() {
    _pageController?.dispose();
    super.dispose();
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
            if (state.error != null) {
              final l10n = AppLocalizations.of(context)!;
              return StateMessage(
                icon: Icons.wifi_off_rounded,
                title: l10n.favouritesLoadFailed,
                message: l10n.connectionIssueMessage,
                actionLabel: l10n.retry,
                onAction: () => context.read<FavouritesBloc>().add(
                  LoadFavourites(
                    allSavedText: l10n.allSaved,
                    recipeText: l10n.recipeSingular,
                    recipesText: l10n.recipePlural,
                    locale: Localizations.localeOf(context).languageCode,
                    otherText: l10n.otherCategory,
                  ),
                ),
              );
            }

            if (state.categories.isEmpty) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<FavouritesBloc>().add(
                    RefreshFavourites(
                      allSavedText: AppLocalizations.of(context)!.allSaved,
                      recipeText: AppLocalizations.of(context)!.recipeSingular,
                      recipesText: AppLocalizations.of(context)!.recipePlural,
                      locale: Localizations.localeOf(context).languageCode,
                      otherText: AppLocalizations.of(context)!.otherCategory,
                    ),
                  );
                  await Future.delayed(const Duration(milliseconds: 500));
                },
                color: context.brandText,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height:
                        MediaQuery.of(context).size.height -
                        kToolbarHeight -
                        kBottomNavigationBarHeight,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.favorite_border,
                            size: 100,
                            color: theme.textTheme.bodySmall?.color,
                          ),
                          const SizedBox(height: 20),
                          Text(
                            AppLocalizations.of(context)!.noFavouritesYet,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.titleLarge?.color,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            AppLocalizations.of(context)!.noFavouritesMessage,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              color: theme.textTheme.bodySmall?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }

            if (_pageController == null && state.categories.isNotEmpty) {
              final initialPage =
                  1000 * state.categories.length + state.selectedCategoryIndex;
              _pageController = PageController(
                viewportFraction: 0.55,
                initialPage: initialPage,
              );
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<FavouritesBloc>().add(
                  RefreshFavourites(
                    allSavedText: AppLocalizations.of(context)!.allSaved,
                    recipeText: AppLocalizations.of(context)!.recipeSingular,
                    recipesText: AppLocalizations.of(context)!.recipePlural,
                    locale: Localizations.localeOf(context).languageCode,
                    otherText: AppLocalizations.of(context)!.otherCategory,
                  ),
                );
                await Future.delayed(const Duration(milliseconds: 500));
              },
              color: context.brandText,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 20.0,
                    horizontal: 25,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 15),
                      SearchBarWidget(
                        hintText: AppLocalizations.of(
                          context,
                        )!.searchYourRecipes,
                        onChanged: (query) {
                          context.read<FavouritesBloc>().add(
                            SearchFavourites(query),
                          );
                        },
                      ),
                      const SizedBox(height: 25),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context)!.categoriesTitle,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.titleLarge?.color,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              context.read<FavouritesBloc>().add(
                                SelectCategory(0),
                              );
                              if (_pageController != null &&
                                  state.categories.isNotEmpty) {
                                final targetPage =
                                    1000 * state.categories.length;
                                _pageController!.animateToPage(
                                  targetPage,
                                  duration: const Duration(milliseconds: 300),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                            child: Text(
                              AppLocalizations.of(context)!.seeAll,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: context.brandText,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_pageController != null)
                        CategoriesCarousel(
                          categories: state.categories,
                          selectedIndex: state.selectedCategoryIndex,
                          pageController: _pageController!,
                          onCategoryTap: (index) {
                            context.read<FavouritesBloc>().add(
                              SelectCategory(index),
                            );
                          },
                        ),
                      const SizedBox(height: 30),
                      Divider(
                        color: Colors.grey,
                        thickness: 0.6,
                        indent: 20,
                        endIndent: 20,
                      ),
                      const SizedBox(height: 16),
                      // Show empty state if no results
                      if (state.displayRecipes.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Column(
                              children: [
                                Icon(
                                  state.searchQuery.isNotEmpty
                                      ? Icons.search_off
                                      : Icons.bookmark_border,
                                  size: 64,
                                  color: theme.textTheme.bodySmall?.color,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  state.searchQuery.isNotEmpty
                                      ? AppLocalizations.of(
                                          context,
                                        )!.noMatchingRecipes
                                      : AppLocalizations.of(
                                          context,
                                        )!.noSavedItems,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: theme.textTheme.titleLarge?.color,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  state.searchQuery.isNotEmpty
                                      ? AppLocalizations.of(
                                          context,
                                        )!.tryDifferentSearch
                                      : AppLocalizations.of(
                                          context,
                                        )!.startSavingRecipes,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: theme.textTheme.bodySmall?.color,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        RecipesGrid(
                          recipes: state.displayRecipes,
                          onFavoriteToggle: (recipe) {
                            context.read<FavouritesBloc>().add(
                              ToggleFavoriteRecipe(recipe.id),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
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
      ),
      body: StateMessage(
        icon: Icons.favorite_rounded,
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

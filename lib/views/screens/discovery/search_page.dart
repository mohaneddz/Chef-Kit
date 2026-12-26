import 'package:chefkit/blocs/discovery/discovery_bloc.dart';
import 'package:chefkit/blocs/search/search_bloc.dart';
import 'package:chefkit/blocs/search/search_events.dart';
import 'package:chefkit/blocs/search/search_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/repositories/chef_repository.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/profile/chef_profile_public_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/profile/chef_card_widget.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchBloc(
        chefRepository: context.read<ChefRepository>(),
        recipeRepository: context.read<RecipeRepository>(),
      ),
      child: const _SearchPageContent(),
    );
  }
}

class _SearchPageContent extends StatefulWidget {
  const _SearchPageContent();

  @override
  State<_SearchPageContent> createState() => _SearchPageContentState();
}

class _SearchPageContentState extends State<_SearchPageContent> {
  static const _timeLimits = [null, 15, 30, 60];

  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _search(String query) {
    context.read<SearchBloc>().add(SearchQueryChanged(query));
    setState(() {});
  }

  void _clearEverything() {
    _controller.clear();
    context.read<SearchBloc>().add(ClearSearch());
    setState(() {});
  }

  /// The tags used most often by the recipes already on screen.
  List<String> _suggestions(String languageCode) {
    final counts = <String, int>{};
    for (final recipe in context.read<DiscoveryBloc>().state.hotRecipes) {
      for (final tag in recipe.tagsFor(languageCode)) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final tags = counts.keys.toList()
      ..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return tags.take(8).toList();
  }

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: _search,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: l10n.searchRecipesOrChefs,
            hintStyle: TextStyle(color: context.mutedText),
            filled: false,
            border: InputBorder.none,
          ),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              tooltip: l10n.clearSearch,
              icon: const Icon(Icons.close),
              onPressed: () {
                _controller.clear();
                _search('');
              },
            ),
        ],
      ),
      body: BlocBuilder<SearchBloc, SearchState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _timeFilter(l10n, state.maxMinutes),
            Expanded(child: _body(l10n, state)),
          ],
        ),
      ),
    );
  }

  Widget _timeFilter(AppLocalizations l10n, int? selected) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        spacing: 8,
        children: [
          Text(
            l10n.cookingTimeFilter,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          for (final minutes in _timeLimits)
            ChoiceChip(
              label: Text(
                minutes == null
                    ? l10n.anyTime
                    : l10n.withinTime(formatDuration(l10n, minutes)),
              ),
              selected: selected == minutes,
              selectedColor: context.brandTint,
              materialTapTargetSize: MaterialTapTargetSize.padded,
              onSelected: (_) => context.read<SearchBloc>().add(
                SearchTimeLimitChanged(minutes),
              ),
            ),
        ],
      ),
    );
  }

  Widget _body(AppLocalizations l10n, SearchState state) {
    if (!state.isActive) return _suggestionList(l10n);
    if (state.loading && !state.hasResults) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.error != null) {
      return StateMessage(
        icon: Icons.wifi_off_rounded,
        title: l10n.connectionIssue,
        message: l10n.connectionIssueMessage,
        actionLabel: l10n.retry,
        onAction: () => _search(_controller.text),
      );
    }
    if (state.isEmpty) {
      return StateMessage(
        icon: Icons.search_off,
        title: state.query.isEmpty
            ? l10n.noRecipesFound
            : l10n.noResultsFor(state.query),
        actionLabel: l10n.clearFilters,
        onAction: _clearEverything,
      );
    }
    return _results(l10n, state);
  }

  Widget _suggestionList(AppLocalizations l10n) {
    final suggestions = _suggestions(
      Localizations.localeOf(context).languageCode,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (suggestions.isNotEmpty) ...[
          Text(
            l10n.trySearching,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final suggestion in suggestions)
                ActionChip(
                  label: Text(suggestion),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: () {
                    _controller.text = suggestion;
                    _search(suggestion);
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _results(AppLocalizations l10n, SearchState state) {
    final recipes = context.suitable(state.recipes);
    const heading = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (state.chefs.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            sliver: SliverList.list(
              children: [
                Text(l10n.chefs, style: heading),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 16,
                    children: [
                      for (final chef in state.chefs)
                        ChefCardWidget(
                          name: chef.name,
                          imageUrl: chef.imageUrl,
                          isOnFire: chef.isOnFire,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ChefProfilePublicPage(chefId: chef.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        if (recipes.isNotEmpty) ...[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            sliver: SliverToBoxAdapter(
              child: Text(
                '${l10n.recipesSection} (${recipes.length})',
                style: heading,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverGrid.builder(
              gridDelegate: recipeGridDelegate(context),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCardWidget(
                  recipe: recipe,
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
      ],
    );
  }
}

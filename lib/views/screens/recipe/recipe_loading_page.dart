import 'dart:async';

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/local_recipe_catalogue.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/recipe_results_page.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/shopping/use_soon_cubit.dart';
import 'package:chefkit/views/widgets/inventory/kitchen_bowl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeLoadingPage extends StatefulWidget {
  /// English names, as the backend expects them.
  final List<String> selectedIngredients;
  final List<String>? displayIngredients;
  final int? maxMinutes;
  final String language;

  const RecipeLoadingPage({
    super.key,
    required this.selectedIngredients,
    required this.language,
    this.displayIngredients,
    this.maxMinutes,
  });

  @override
  State<RecipeLoadingPage> createState() => _RecipeLoadingPageState();
}

class _RecipeLoadingPageState extends State<RecipeLoadingPage> {
  bool _isSlow = false;
  late final Timer _slowTimer;

  @override
  void initState() {
    super.initState();
    _slowTimer = Timer(
      const Duration(seconds: 4),
      () => setState(() => _isSlow = true),
    );
    _search();
  }

  @override
  void dispose() {
    _slowTimer.cancel();
    super.dispose();
  }

  Future<void> _search() async {
    // Long enough to see the search, even when it answers at once.
    final shownFor = Future<void>.delayed(const Duration(milliseconds: 1200));
    final repository = context.read<RecipeRepository>();
    List<Recipe> recipes;
    var isOffline = false;
    try {
      recipes = await repository.generateRecipes(
        lang: widget.language,
        maxTime: '${widget.maxMinutes ?? 1000}:00',
        ingredients: widget.selectedIngredients,
      );
      // The server ranks everything, so enforce the time limit and drop
      // recipes that use none of the selected ingredients.
      final limit = widget.maxMinutes;
      recipes = [
        for (final recipe in recipes)
          if ((limit == null || recipe.totalMinutes <= limit) &&
              _usesSelection(recipe))
            recipe,
      ];
    } catch (_) {
      isOffline = true;
      recipes = rankByPantry(
        await const LocalRecipeCatalogue().load(),
        widget.selectedIngredients,
        maxMinutes: widget.maxMinutes,
      ).take(10).toList();
    }

    await shownFor;
    if (!mounted) return;
    recipes = useSoonFirst(
      recipes,
      context.read<UseSoonCubit?>()?.state ?? const {},
    );
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeResultsPage(
          selectedIngredients: widget.selectedIngredients,
          displayIngredients: widget.displayIngredients,
          maxMinutes: widget.maxMinutes,
          initialRecipes: recipes,
          isOffline: isOffline,
        ),
      ),
    );
  }

  bool _usesSelection(Recipe recipe) {
    final match = matchIngredients(recipe, widget.selectedIngredients);
    return match.total == 0 || match.owned.isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final selected = widget.selectedIngredients.toSet();
    final pictures = [
      for (final item
          in context.read<InventoryBloc?>()?.state.available ??
              const <Map<String, String>>[])
        if (selected.contains(item['key'])) item['imageUrl']!,
    ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32),
            child: Semantics(
              liveRegion: true,
              child: Column(
                children: [
                  KitchenBowl(pictures: pictures),
                  const SizedBox(height: 32),
                  Text(
                    l10n.findingRecipes,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _isSlow
                        ? l10n.stillSearching
                        : l10n.comparingRecipes(
                            widget.selectedIngredients.length,
                          ),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: context.mutedText),
                  ),
                  const SizedBox(height: 32),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(160, 48),
                      foregroundColor: context.brandText,
                    ),
                    child: Text(l10n.cancel),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

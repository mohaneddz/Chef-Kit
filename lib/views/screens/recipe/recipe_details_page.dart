import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/favourites/favourites_bloc.dart';
import 'package:chefkit/blocs/favourites/favourites_events.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/recipe_details/recipe_details_cubit.dart';
import 'package:chefkit/blocs/recipe_details/recipe_details_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_matcher.dart';
import 'package:chefkit/domain/repositories/ingredients/ingredients_repository.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/favorite_sync_error.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/recipe/favorite_button.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:chefkit/views/widgets/wave_edge.dart';
import 'package:chefkit/views/screens/recipe/companion_page.dart';
import 'package:chefkit/views/screens/recipe/cooking_mode_page.dart';
import 'package:chefkit/blocs/shopping/shopping_cubit.dart';
import 'package:chefkit/domain/cooking/swaps.dart';
import 'package:chefkit/views/screens/inventory/shopping_list_page.dart';
import 'package:chefkit/domain/recipe_level.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RecipeDetailsPage extends StatelessWidget {
  final Recipe recipe;

  const RecipeDetailsPage({super.key, required this.recipe});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          RecipeDetailsCubit(
            recipeId: recipe.id,
            recipeRepository: RecipeRepository(),
            initialFavorite: recipe.isFavorite,
            initialServings: recipe.servingsCount,
          )..loadIngredientTranslations(
            recipe.ingredientLines,
            Localizations.localeOf(context).languageCode,
          ),
      child: BlocListener<RecipeDetailsCubit, RecipeDetailsState>(
        listenWhen: (previous, current) =>
            current.syncError != null &&
            previous.syncError != current.syncError,
        listener: (context, state) => showFavoriteSyncError(context),
        child: _RecipeDetailsContent(recipe: recipe),
      ),
    );
  }
}

class _RecipeDetailsContent extends StatefulWidget {
  final Recipe recipe;

  const _RecipeDetailsContent({required this.recipe});

  @override
  State<_RecipeDetailsContent> createState() => _RecipeDetailsContentState();
}

class _RecipeDetailsContentState extends State<_RecipeDetailsContent> {
  final Set<int> _doneSteps = {};

  Recipe get recipe => widget.recipe;

  Future<void> _toggleFavorite() async {
    final l10n = AppLocalizations.of(context)!;
    if (context.read<AuthCubit>().state.userId == null) {
      showLoginRequiredModal(
        context,
        customMessage: l10n.loginRequiredFavorites,
      );
      return;
    }
    final favourites = context.read<FavouritesBloc>();
    final locale = Localizations.localeOf(context).languageCode;
    await context.read<RecipeDetailsCubit>().toggleFavorite();
    favourites.add(
      RefreshFavourites(
        allSavedText: l10n.allSaved,
        recipeText: l10n.recipeSingular,
        recipesText: l10n.recipePlural,
        locale: locale,
        otherText: l10n.otherCategory,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;
    final title = recipe.titleFor(locale);
    final instructions = recipe.instructionsFor(locale);
    final isSimple =
        context.watch<ComfortCubit?>()?.state.hasSimpleLayout ?? false;
    final tags = isSimple ? const <String>[] : recipe.tagsFor(locale);
    final pantry = [
      for (final item in context.watch<InventoryBloc>().state.available)
        item['key']!,
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          _appBar(context, l10n, title),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
            sliver: SliverList.list(
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 28,
                      height: 1.2,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                // Descriptions only exist in English.
                if (locale == 'en' && recipe.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    recipe.description,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: context.mutedText,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                _facts(l10n, isSimple),
                if (tags.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final tag in tags) _Tag(tag)],
                  ),
                ],
                const _SectionRule(),
                _ingredients(l10n, pantry),
                const _SectionRule(),
                ..._steps(l10n, instructions, title),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _appBar(BuildContext context, AppLocalizations l10n, String title) {
    final cover = RecipeCover(recipe: recipe);
    return SliverAppBar(
      expandedHeight: 260,
      pinned: true,
      leading: IconButton(
        tooltip: l10n.back,
        onPressed: () => Navigator.pop(context),
        icon: CircleAvatar(
          backgroundColor: context.cardSurface,
          foregroundColor: Theme.of(context).iconTheme.color,
          child: const BackButtonIcon(),
        ),
      ),
      actions: [
        BlocBuilder<RecipeDetailsCubit, RecipeDetailsState>(
          builder: (context, state) => FavoriteButton(
            recipeName: title,
            isFavorite: state.isFavorite,
            onPressed: _toggleFavorite,
          ),
        ),
        const SizedBox(width: 8),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Hero(tag: 'recipe_${recipe.id}', child: cover),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: WaveEdge(
                color: Theme.of(context).scaffoldBackgroundColor,
                height: 32,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _facts(AppLocalizations l10n, bool isSimple) {
    return _FactPanel([
      if (recipe.totalMinutes > 0)
        _Fact(
          Icons.timer_outlined,
          l10n.total,
          formatDuration(l10n, recipe.totalMinutes),
        ),
      if (!isSimple && recipe.prepTime > 0)
        _Fact(
          Icons.content_cut,
          l10n.prepTimeLabel,
          formatDuration(l10n, recipe.prepTime),
        ),
      if (!isSimple && recipe.cookTime > 0)
        _Fact(
          Icons.local_fire_department_outlined,
          l10n.cookTimeLabel,
          formatDuration(l10n, recipe.cookTime),
        ),
      _Fact(
        Icons.signal_cellular_alt,
        l10n.levelLabel,
        levelName(l10n, levelOf(recipe)),
      ),
      _Fact(
        Icons.people_outline,
        l10n.servingsLabel,
        '${recipe.servingsCount}',
      ),
      if (!isSimple && recipe.calories > 0)
        _Fact(Icons.bolt_outlined, l10n.caloriesLabel, '${recipe.calories}'),
    ]);
  }

  Widget _ingredients(AppLocalizations l10n, List<String> pantry) {
    final lines = recipe.ingredientLines;
    final owned = matchIngredients(recipe, pantry).owned.toSet();
    return BlocBuilder<RecipeDetailsCubit, RecipeDetailsState>(
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionTitle(
            l10n.ingredients,
            pantry.isEmpty
                ? l10n.itemsCount(lines.length)
                : l10n.ownedOfTotal(owned.length, lines.length),
          ),
          for (final (index, line) in lines.indexed) ...[
            if (index > 0)
              Divider(
                height: 1,
                indent: 34,
                color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
              ),
            _IngredientRow(
              _translated(line, state.ingredientTranslations),
              isOwned: pantry.isEmpty ? null : owned.contains(line),
              swap: owned.contains(line)
                  ? null
                  : swapFor(line, Localizations.localeOf(context).languageCode),
            ),
          ],
          if (pantry.isNotEmpty && owned.length < lines.length)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: () => _addToShopping([
                  for (final line in lines)
                    if (!owned.contains(line))
                      _translated(line, state.ingredientTranslations),
                ]),
                icon: const Icon(Icons.add_shopping_cart),
                label: Text(l10n.addToShopping(lines.length - owned.length)),
              ),
            ),
        ],
      ),
    );
  }

  void _addToShopping(List<String> items) {
    final l10n = AppLocalizations.of(context)!;
    context.read<ShoppingCubit>().addAll(items);
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.addedToShopping),
          persist: false,
          action: SnackBarAction(
            label: l10n.viewList,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ShoppingListPage()),
            ),
          ),
        ),
      );
  }

  String _translated(
    String line,
    Map<String, IngredientTranslation> translations,
  ) {
    final translation = translations[line];
    if (translation == null) return line;
    return line.replaceAll(
      RegExp(
        RegExp.escape(translation.matchedEnglishName),
        caseSensitive: false,
      ),
      translation.translatedName,
    );
  }

  List<Widget> _steps(
    AppLocalizations l10n,
    List<String> instructions,
    String title,
  ) {
    return [
      _SectionTitle(
        l10n.instructions,
        l10n.stepsDone(_doneSteps.length, instructions.length),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(
          l10n.stepTapHint,
          style: TextStyle(fontSize: 13, color: context.mutedText),
        ),
      ),
      if (instructions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CookingModePage(
                  title: title,
                  steps: instructions,
                  ingredients: recipe.ingredientLines,
                  // The untranslated list comes back when there is no other.
                  stepsLanguage: identical(instructions, recipe.instructions)
                      ? 'en'
                      : null,
                ),
              ),
            ),
            icon: const Icon(Icons.record_voice_over_outlined),
            label: Text(l10n.startCooking),
          ),
        ),
      if (instructions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CompanionPage(
                  dish: CompanionDish(
                    title: title,
                    ingredients: recipe.ingredientLines,
                    steps: instructions,
                  ),
                ),
              ),
            ),
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(l10n.askChefKit),
          ),
        ),
      for (final (index, step) in instructions.indexed)
        _StepRow(
          number: index + 1,
          text: step,
          isDone: _doneSteps.contains(index),
          onTap: () => setState(() {
            if (!_doneSteps.remove(index)) _doneSteps.add(index);
          }),
        ),
    ];
  }
}

class _SectionRule extends StatelessWidget {
  const _SectionRule();

  @override
  Widget build(BuildContext context) => Divider(
    height: 40,
    color: Theme.of(context).dividerColor.withValues(alpha: 0.7),
  );
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String detail;

  const _SectionTitle(this.title, this.detail);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          Text(
            detail,
            style: TextStyle(fontSize: 14, color: context.mutedText),
          ),
        ],
      ),
    );
  }
}

/// The facts in equal columns, parted by faint lines. A short last row
/// shares the full width.
class _FactPanel extends StatelessWidget {
  final List<_Fact> facts;

  const _FactPanel(this.facts);

  @override
  Widget build(BuildContext context) {
    final line = Theme.of(context).dividerColor.withValues(alpha: 0.7);
    return LayoutBuilder(
      builder: (context, constraints) {
        final columnWidth = MediaQuery.textScalerOf(context).scale(100);
        final columns = (constraints.maxWidth / columnWidth).floor().clamp(
          1,
          3,
        );
        return DecoratedBox(
          decoration: BoxDecoration(
            color: context.cardSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: line),
          ),
          child: Column(
            children: [
              for (var row = 0; row < facts.length; row += columns) ...[
                if (row > 0)
                  Divider(height: 1, color: line, indent: 16, endIndent: 16),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      for (final (index, fact)
                          in facts.skip(row).take(columns).indexed) ...[
                        if (index > 0)
                          VerticalDivider(
                            width: 1,
                            color: line,
                            indent: 12,
                            endIndent: 12,
                          ),
                        Expanded(child: fact),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _Fact(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: [
            Icon(icon, size: 20, color: context.brandText),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: context.mutedText),
            ),
            Text(
              value,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;

  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: context.brandTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 13, color: context.brandText),
      ),
    );
  }
}

class _IngredientRow extends StatelessWidget {
  final String text;

  /// Null when the pantry is empty, so nothing is marked as missing.
  final bool? isOwned;

  final String? swap;

  const _IngredientRow(this.text, {required this.isOwned, this.swap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return MergeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              switch (isOwned) {
                true => Icons.check_circle,
                false => Icons.radio_button_unchecked,
                null => Icons.circle,
              },
              size: isOwned == null ? 10 : 22,
              color: isOwned == true ? context.brandText : context.mutedText,
              semanticLabel: switch (isOwned) {
                true => l10n.inYourKitchen,
                false => l10n.notInYourKitchen,
                null => null,
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(text, style: const TextStyle(fontSize: 16, height: 1.4)),
                  if (swap != null)
                    Text(
                      l10n.orUse(swap!),
                      style: TextStyle(fontSize: 13, color: context.mutedText),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int number;
  final String text;
  final bool isDone;
  final VoidCallback onTap;

  const _StepRow({
    required this.number,
    required this.text,
    required this.isDone,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: isDone,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: isDone ? context.brandText : AppColors.red600,
                    shape: BoxShape.circle,
                  ),
                  child: isDone
                      ? Icon(Icons.check, size: 18, color: context.cardSurface)
                      : Text(
                          '$number',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      color: isDone ? context.mutedText : null,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

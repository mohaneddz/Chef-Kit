import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_bloc.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_events.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_state.dart';
import 'package:chefkit/common/config.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/repositories/my_recipes_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/authentication/login_page.dart';
import 'package:chefkit/views/screens/recipe/add_edit_recipe_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/recipe/recipe_cover.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MyRecipesPage extends StatelessWidget {
  const MyRecipesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accessToken = context.watch<AuthCubit>().state.accessToken;
    if (accessToken == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.myRecipes), centerTitle: true),
        body: StateMessage(
          icon: Icons.menu_book_outlined,
          title: l10n.myRecipesSignIn,
          actionLabel: l10n.signIn,
          onAction: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
          ),
        ),
      );
    }
    return BlocProvider(
      create: (_) => MyRecipesBloc(
        repository: MyRecipesRepository(
          baseUrl: AppConfig.baseUrl,
          accessToken: accessToken,
        ),
      )..add(const LoadMyRecipesEvent()),
      child: const _MyRecipesContent(),
    );
  }
}

class _MyRecipesContent extends StatelessWidget {
  const _MyRecipesContent();

  Future<void> _edit(BuildContext context, {Recipe? recipe}) async {
    final bloc = context.read<MyRecipesBloc>();
    final isSaved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: AddEditRecipePage(recipe: recipe),
        ),
      ),
    );
    if (isSaved == true) bloc.add(const LoadMyRecipesEvent());
  }

  Future<void> _delete(BuildContext context, Recipe recipe) async {
    final l10n = AppLocalizations.of(context)!;
    final bloc = context.read<MyRecipesBloc>();
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(l10n.deleteRecipeTitle(recipe.name)),
        content: Text(l10n.deleteRecipeMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(l10n.deleteIngredient),
          ),
        ],
      ),
    );
    if (isConfirmed == true) bloc.add(DeleteRecipeEvent(recipe.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocConsumer<MyRecipesBloc, MyRecipesState>(
      // Loading failures have their own screen, and the editor reports its own.
      listenWhen: (previous, current) =>
          previous.isDeleting && current.error != null,
      listener: (context, state) => ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.recipeActionFailed))),
      builder: (context, state) => Scaffold(
        appBar: AppBar(title: Text(l10n.myRecipes), centerTitle: true),
        body: switch (state) {
          MyRecipesState(loading: true) => const Center(
            child: CircularProgressIndicator(),
          ),
          MyRecipesState(recipes: [], error: _?) => StateMessage(
            icon: Icons.wifi_off,
            title: l10n.connectionIssue,
            message: l10n.connectionIssueMessage,
            actionLabel: l10n.retry,
            onAction: () =>
                context.read<MyRecipesBloc>().add(const LoadMyRecipesEvent()),
          ),
          MyRecipesState(recipes: []) => StateMessage(
            icon: Icons.menu_book_outlined,
            title: l10n.noOwnRecipesTitle,
            message: l10n.noOwnRecipesMessage,
            actionLabel: l10n.addRecipe,
            onAction: () => _edit(context),
          ),
          _ => ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            itemCount: state.recipes.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (_, index) {
              final recipe = state.recipes[index];
              return _OwnRecipe(
                recipe: recipe,
                isBusy: state.isDeleting || state.isUpdating,
                onEdit: () => _edit(context, recipe: recipe),
                onDelete: () => _delete(context, recipe),
              );
            },
          ),
        },
        floatingActionButton: state.loading || state.recipes.isEmpty
            ? null
            : FloatingActionButton.extended(
                onPressed: () => _edit(context),
                backgroundColor: AppColors.brandDeep,
                foregroundColor: Colors.white,
                icon: const Icon(Icons.add),
                label: Text(l10n.addRecipe),
              ),
      ),
    );
  }
}

class _OwnRecipe extends StatelessWidget {
  final Recipe recipe;
  final bool isBusy;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _OwnRecipe({
    required this.recipe,
    required this.isBusy,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Material(
      color: context.cardSurface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => RecipeDetailsPage(recipe: recipe),
                ),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 96,
                    height: 104,
                    child: RecipeCover(recipe: recipe),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatDuration(l10n, recipe.totalMinutes),
                          style: TextStyle(
                            fontSize: 13,
                            color: context.mutedText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.editRecipeNamed(recipe.name),
            onPressed: isBusy ? null : onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: l10n.deleteRecipeNamed(recipe.name),
            onPressed: isBusy ? null : onDelete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
    );
  }
}

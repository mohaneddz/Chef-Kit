import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/chef_profile/chef_profile_bloc.dart';
import 'package:chefkit/blocs/chef_profile/chef_profile_events.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/chef.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:chefkit/views/widgets/login_required_modal.dart';
import 'package:chefkit/views/widgets/profile/profile_stats.dart';
import 'package:chefkit/views/widgets/profile/user_avatar.dart';
import 'package:chefkit/views/widgets/recipe/recipe_card_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/common/suitable_recipes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChefProfilePublicPage extends StatefulWidget {
  final String chefId;

  const ChefProfilePublicPage({super.key, required this.chefId});

  @override
  State<ChefProfilePublicPage> createState() => _ChefProfilePublicPageState();
}

class _ChefProfilePublicPageState extends State<ChefProfilePublicPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => context.read<ChefProfileBloc>().add(
    LoadChefProfileEvent(
      widget.chefId,
      accessToken: context.read<AuthCubit>().state.accessToken,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<ChefProfileBloc>().state;
    final chef = state.chef;

    if (state.loading || chef == null) {
      return Scaffold(
        appBar: AppBar(),
        body: state.loading
            ? const Center(child: CircularProgressIndicator())
            : state.error == null
            ? StateMessage(art: StateArt.nothingFound, title: l10n.chefNotFound)
            : StateMessage(
                art: StateArt.offline,
                title: l10n.connectionIssue,
                message: l10n.connectionIssueMessage,
                actionLabel: l10n.retry,
                onAction: _load,
              ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (_, _) => [
            const SliverAppBar(pinned: true),
            SliverToBoxAdapter(
              child: _ChefHeader(chef: chef, recipeCount: state.recipes.length),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _PinnedTabs(
                TabBar(
                  labelColor: context.brandText,
                  unselectedLabelColor: context.mutedText,
                  indicatorColor: context.brandText,
                  dividerColor: Theme.of(context).dividerColor,
                  labelStyle: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                  tabs: [
                    Tab(text: l10n.recipesSection),
                    Tab(text: l10n.aboutTab),
                  ],
                ),
                Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ],
          body: TabBarView(
            children: [_ChefRecipes(state.recipes), _ChefAbout(chef)],
          ),
        ),
      ),
    );
  }
}

class _ChefHeader extends StatelessWidget {
  final Chef chef;
  final int recipeCount;

  const _ChefHeader({required this.chef, required this.recipeCount});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final auth = context.watch<AuthCubit>().state;
    final isOwnProfile = auth.userId == chef.id;

    void toggleFollow() {
      if (auth.userId == null) {
        showLoginRequiredModal(
          context,
          customMessage: l10n.loginRequiredFollow,
        );
        return;
      }
      context.read<ChefProfileBloc>().add(
        ToggleChefFollowEvent(chef.id, accessToken: auth.accessToken),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
      child: Column(
        children: [
          Stack(
            alignment: AlignmentDirectional.bottomEnd,
            children: [
              UserAvatar(url: chef.imageUrl, radius: 58),
              if (chef.isOnFire)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.red600,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      width: 3,
                    ),
                  ),
                  child: Icon(
                    Icons.local_fire_department,
                    color: Colors.white,
                    size: 20,
                    semanticLabel: l10n.filterTrending,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            chef.name,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
          if (chef.specialties.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              chef.specialties.join(' • '),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: context.mutedText),
            ),
          ],
          const SizedBox(height: 20),
          ProfileStats({
            l10n.recipesCount: recipeCount,
            l10n.followersCount: chef.followersCount,
          }),
          const SizedBox(height: 20),
          if (isOwnProfile)
            Text(l10n.yourProfile, style: TextStyle(color: context.mutedText))
          else
            SizedBox(
              width: double.infinity,
              child: chef.isFollowed
                  ? OutlinedButton.icon(
                      onPressed: toggleFollow,
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      icon: const Icon(Icons.check),
                      label: Text(l10n.followingChef),
                    )
                  : ElevatedButton(
                      onPressed: toggleFollow,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                      ),
                      child: Text(l10n.followChef),
                    ),
            ),
        ],
      ),
    );
  }
}

class _ChefRecipes extends StatelessWidget {
  final List<Recipe> recipes;

  const _ChefRecipes(this.recipes);

  @override
  Widget build(BuildContext context) {
    context.watchAvoidedFoods();
    final shown = context.suitable(recipes);
    if (shown.isEmpty) {
      return StateMessage(
        art: StateArt.noRecipes,
        title: AppLocalizations.of(context)!.chefHasNoRecipes,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
      gridDelegate: recipeGridDelegate(context),
      itemCount: shown.length,
      itemBuilder: (context, index) => RecipeCardWidget(
        recipe: shown[index],
        onFavoritePressed: () => context.read<ChefProfileBloc>().add(
          ToggleChefRecipeFavoriteEvent(shown[index].id),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeDetailsPage(recipe: shown[index]),
          ),
        ),
      ),
    );
  }
}

class _ChefAbout extends StatelessWidget {
  final Chef chef;

  const _ChefAbout(this.chef);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final bio = chef.bio ?? '';
    final story = chef.story ?? '';
    if (bio.isEmpty && story.isEmpty && chef.specialties.isEmpty) {
      return StateMessage(art: StateArt.noRecipes, title: l10n.chefHasNoStory);
    }

    Widget heading(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (bio.isNotEmpty) ...[
          heading(l10n.bioLabel),
          const SizedBox(height: 8),
          Text(bio, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 24),
        ],
        if (story.isNotEmpty) ...[
          heading(l10n.storyLabel),
          const SizedBox(height: 8),
          Text(story, style: const TextStyle(fontSize: 15, height: 1.6)),
          const SizedBox(height: 24),
        ],
        if (chef.specialties.isNotEmpty) ...[
          heading(l10n.specialtiesLabel),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final specialty in chef.specialties)
                Chip(label: Text(specialty)),
            ],
          ),
        ],
      ],
    );
  }
}

class _PinnedTabs extends SliverPersistentHeaderDelegate {
  final TabBar tabs;
  final Color background;

  _PinnedTabs(this.tabs, this.background);

  @override
  double get minExtent => tabs.preferredSize.height;

  @override
  double get maxExtent => tabs.preferredSize.height;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      Material(color: background, child: tabs);

  @override
  bool shouldRebuild(_PinnedTabs oldDelegate) =>
      oldDelegate.background != background || oldDelegate.tabs != tabs;
}

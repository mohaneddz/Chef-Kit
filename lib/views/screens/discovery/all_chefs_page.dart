import 'package:chefkit/blocs/chefs/chefs_bloc.dart';
import 'package:chefkit/blocs/chefs/chefs_events.dart';
import 'package:chefkit/blocs/chefs/chefs_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/chef.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/profile/chef_profile_public_page.dart';
import 'package:chefkit/views/widgets/profile/chef_card_widget.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AllChefsPage extends StatefulWidget {
  const AllChefsPage({super.key});

  @override
  State<AllChefsPage> createState() => _AllChefsPageState();
}

class _AllChefsPageState extends State<AllChefsPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<ChefsBloc>().state;
    final found = [
      for (final chef in state.allChefs)
        if (chef.matches(_query)) chef,
    ];
    void load() => context.read<ChefsBloc>().add(LoadChefs());

    return Scaffold(
      appBar: AppBar(title: Text(l10n.allChefs), centerTitle: true),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.allChefs.isEmpty && state.error == null
          ? StateMessage(art: StateArt.nothingFound, title: l10n.noChefsYet)
          : state.allChefs.isEmpty
          ? StateMessage(
              art: StateArt.offline,
              title: l10n.connectionIssue,
              message: l10n.connectionIssueMessage,
              actionLabel: l10n.retry,
              onAction: load,
            )
          : RefreshIndicator(
              onRefresh: () async => load(),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  SearchBarWidget(
                    hintText: l10n.searchChefs,
                    onChanged: (value) => setState(() => _query = value.trim()),
                  ),
                  const SizedBox(height: 20),
                  if (_query.isNotEmpty && found.isEmpty)
                    StateMessage(
                      art: StateArt.nothingFound,
                      title: l10n.noResultsFor(_query),
                    )
                  else if (_query.isNotEmpty)
                    _ChefGrid(found)
                  else ...[
                    if (state.superHotChefs.isNotEmpty) ...[
                      _Heading(l10n.superHotChefs, l10n.trendingChefsSubtitle),
                      _ChefGrid(state.superHotChefs),
                      const SizedBox(height: 24),
                    ],
                    _Heading(
                      l10n.allChefs,
                      l10n.paginationInfo(
                        state.currentPage,
                        state.totalPages,
                        state.displayedChefs.length,
                      ),
                    ),
                    _ChefGrid(state.displayedChefs),
                    if (state.totalPages > 1) _Pages(state),
                  ],
                ],
              ),
            ),
    );
  }
}

class _Heading extends StatelessWidget {
  final String title;
  final String subtitle;

  const _Heading(this.title, this.subtitle);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Theme.of(context).textTheme.titleLarge?.color,
            ),
          ),
        ),
        Text(subtitle, style: TextStyle(color: context.mutedText)),
      ],
    ),
  );
}

class _ChefGrid extends StatelessWidget {
  final List<Chef> chefs;

  const _ChefGrid(this.chefs);

  @override
  Widget build(BuildContext context) => GridView.builder(
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    padding: EdgeInsets.zero,
    gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 130,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      mainAxisExtent: 90 + MediaQuery.textScalerOf(context).scale(36),
    ),
    itemCount: chefs.length,
    itemBuilder: (context, index) => ChefCardWidget(
      name: chefs[index].name,
      imageUrl: chefs[index].imageUrl,
      isOnFire: chefs[index].isOnFire,
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChefProfilePublicPage(chefId: chefs[index].id),
        ),
      ),
    ),
  );
}

class _Pages extends StatelessWidget {
  final ChefsState state;

  const _Pages(this.state);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final page = state.currentPage;
    void open(int target) =>
        context.read<ChefsBloc>().add(GoToChefsPage(target));

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: l10n.previousPage,
          onPressed: page > 1 ? () => open(page - 1) : null,
          icon: const Icon(Icons.chevron_left),
        ),
        Text(
          '$page / ${state.totalPages}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        IconButton(
          tooltip: l10n.nextPage,
          onPressed: page < state.totalPages ? () => open(page + 1) : null,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

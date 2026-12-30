import 'package:chefkit/blocs/recipe_feed/recipe_feed_cubit.dart';
import 'package:chefkit/domain/recipe_category.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe/recipe_feed_sliver.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CategoryPage extends StatefulWidget {
  final RecipeCategory category;

  const CategoryPage({super.key, required this.category});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  late final _feed = RecipeFeedCubit(
    repository: context.read<RecipeRepository>(),
    category: widget.category,
  );

  @override
  void dispose() {
    _feed.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.category.label(AppLocalizations.of(context)!)),
    ),
    body: CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: RecipeFeedSliver(feed: _feed),
        ),
      ],
    ),
  );
}

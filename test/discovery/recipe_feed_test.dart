import 'dart:async';

import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/recipe_feed/recipe_feed_cubit.dart';
import 'package:chefkit/domain/local_recipe_catalogue.dart';
import 'package:chefkit/domain/models/chef.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe/recipe_feed_sliver.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers/mocks.dart';

class _Auth extends MockCubit<AuthState> implements AuthCubit {}

class _Saved extends LocalRecipeCatalogue {
  const _Saved();

  @override
  Future<List<Recipe>> load() async => [createTestRecipe(id: 'saved')];
}

void main() {
  late MockRecipeRepository repository;
  late RecipeFeedCubit feed;

  /// Serves [total] recipes in pages.
  void serve(int total) {
    when(
      () => repository.fetchRecipePage(
        category: any(named: 'category'),
        offset: any(named: 'offset'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((call) async {
      final offset = call.namedArguments[#offset] as int;
      final limit = call.namedArguments[#limit] as int;
      return [
        for (var i = offset; i < total && i < offset + limit; i++)
          createTestRecipe(id: '$i', name: 'Dish $i'),
      ];
    });
  }

  void fail() => when(
    () => repository.fetchRecipePage(
      category: any(named: 'category'),
      offset: any(named: 'offset'),
      limit: any(named: 'limit'),
    ),
  ).thenThrow(Exception('offline'));

  setUp(() {
    repository = MockRecipeRepository();
    feed = RecipeFeedCubit(repository: repository, catalogue: const _Saved());
  });
  tearDown(() => feed.close());

  test('adds pages in order until the last one', () async {
    serve(45);
    await feed.loadMore();
    expect(feed.state.recipes.length, 20);
    await feed.loadMore();
    await feed.loadMore();
    expect(
      [for (final recipe in feed.state.recipes) recipe.id],
      [for (var i = 0; i < 45; i++) '$i'],
    );
    expect(feed.state.ended, true);
  });

  test('keeps what is shown when a later page fails, then retries', () async {
    serve(45);
    await feed.loadMore();
    fail();
    await feed.loadMore();
    expect(feed.state.failed, true);
    expect(feed.state.recipes.length, 20);
    serve(45);
    await feed.loadMore();
    expect(feed.state.failed, false);
    expect(feed.state.recipes.length, 40);
  });

  test('shows the bundled recipes when the server is unreachable', () async {
    fail();
    await feed.loadMore();
    expect(feed.state.recipes.single.id, 'saved');
    expect(feed.state.ended, true);
  });

  test('drops a page that arrives after a restart', () async {
    final slow = Completer<List<Recipe>>();
    when(
      () => repository.fetchRecipePage(
        category: any(named: 'category'),
        offset: any(named: 'offset'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => slow.future);
    final loading = feed.loadMore();
    feed.restart();
    slow.complete([createTestRecipe()]);
    await loading;
    expect(feed.state.recipes, isEmpty);
    expect(feed.state.canLoad, true);
  });

  testWidgets('scrolling to the end loads the next page', (tester) async {
    serve(200);
    final auth = _Auth();
    when(() => auth.state).thenReturn(AuthState());
    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: auth,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: CustomScrollView(slivers: [RecipeFeedSliver(feed: feed)]),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    expect(feed.state.recipes.length, 20);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -9000));
    await tester.pump();
    await tester.pump();
    expect(feed.state.recipes.length, 40);

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 11));
  });

  test('chefs are found by name, bio or speciality', () {
    final chef = Chef(
      id: '1',
      name: 'Amel Benyahia',
      imageUrl: '',
      bio: 'Friday couscous',
      specialties: const ['Pastry'],
    );
    for (final query in ['amel', ' COUSCOUS ', 'pastry']) {
      expect(chef.matches(query), true, reason: query);
    }
    expect(chef.matches('sushi'), false);
  });
}

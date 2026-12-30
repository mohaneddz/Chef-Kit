import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:chefkit/views/screens/recipe/companion_page.dart';
import 'package:chefkit/blocs/shopping/use_soon_cubit.dart';
import 'package:chefkit/blocs/shopping/shopping_cubit.dart';
import 'package:chefkit/views/screens/inventory/shopping_list_page.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/views/screens/profile/comfort_page.dart';
import 'package:chefkit/domain/cooking/cook_voice.dart';
import 'package:chefkit/domain/cooking/cooking_companion.dart';
import 'package:chefkit/views/screens/recipe/cooking_mode_page.dart';
import 'package:chefkit/common/recipe_text.dart';
import 'package:chefkit/domain/local_recipe_catalogue.dart';
import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/chef_profile/chef_profile_bloc.dart';
import 'package:chefkit/blocs/chef_profile/chef_profile_events.dart';
import 'package:chefkit/blocs/chef_profile/chef_profile_state.dart';
import 'package:chefkit/blocs/chefs/chefs_bloc.dart';
import 'package:chefkit/blocs/chefs/chefs_events.dart';
import 'package:chefkit/blocs/chefs/chefs_state.dart';
import 'package:chefkit/blocs/discovery/discovery_bloc.dart';
import 'package:chefkit/blocs/discovery/discovery_events.dart';
import 'package:chefkit/blocs/discovery/discovery_state.dart';
import 'package:chefkit/blocs/favourites/favourites_bloc.dart';
import 'package:chefkit/blocs/favourites/favourites_events.dart';
import 'package:chefkit/blocs/favourites/favourites_state.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/blocs/inventory/inventory_state.dart';
import 'package:chefkit/blocs/locale/locale_cubit.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_bloc.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_events.dart';
import 'package:chefkit/blocs/my_recipes/my_recipes_state.dart';
import 'package:chefkit/blocs/notifications/notifications_bloc.dart';
import 'package:chefkit/blocs/notifications/notifications_event.dart';
import 'package:chefkit/blocs/notifications/notifications_state.dart';
import 'package:chefkit/blocs/profile/profile_bloc.dart';
import 'package:chefkit/blocs/profile/profile_events.dart';
import 'package:chefkit/blocs/profile/profile_state.dart';
import 'package:chefkit/blocs/theme/theme_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/domain/recipe_category.dart';
import 'package:chefkit/domain/repositories/recipe_repository.dart';
import 'package:chefkit/domain/models/user_profile.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/authentication/login_page.dart';
import 'package:chefkit/views/screens/authentication/otp_verify_page.dart';
import 'package:chefkit/views/screens/authentication/singup_page.dart';
import 'package:chefkit/views/screens/discovery/all_chefs_page.dart';
import 'package:chefkit/views/screens/discovery/discovery_page.dart';
import 'package:chefkit/views/screens/favourite/favourites_page.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:chefkit/views/screens/inventory/inventory_page.dart';
import 'package:chefkit/views/screens/notifications_page.dart';
import 'package:chefkit/views/screens/onboarding/onboarding_screen.dart';
import 'package:chefkit/views/screens/profile/chef_profile_public_page.dart';
import 'package:chefkit/views/screens/profile/personal_info_page.dart';
import 'package:chefkit/views/screens/profile/profile_page.dart';
import 'package:chefkit/views/screens/profile/security_page.dart';
import 'package:chefkit/views/screens/recipe/add_edit_recipe_page.dart';
import 'package:chefkit/views/screens/recipe/my_recipes_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_details_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'mocks.dart';

class _Auth extends MockCubit<AuthState> implements AuthCubit {
  @override
  String get baseUrl => 'http://localhost:5000';
}

class _Locale extends MockCubit<Locale> implements LocaleCubit {}

class _Theme extends MockCubit<ThemeMode> implements ThemeCubit {}

class _Discovery extends MockBloc<DiscoveryEvent, DiscoveryState>
    implements DiscoveryBloc {}

class _Chefs extends MockBloc<ChefsEvent, ChefsState> implements ChefsBloc {}

class _ChefProfile extends MockBloc<ChefProfileEvents, ChefProfileState>
    implements ChefProfileBloc {}

class _Favourites extends MockBloc<FavouritesEvent, FavouritesState>
    implements FavouritesBloc {}

class _Notifications extends MockBloc<NotificationsEvent, NotificationsState>
    implements NotificationsBloc {}

class _Inventory extends MockBloc<InventoryEvent, InventoryState>
    implements InventoryBloc {}

class _Profile extends MockBloc<ProfileEvent, ProfileState>
    implements ProfileBloc {}

class _MyRecipes extends MockBloc<MyRecipesEvent, MyRecipesState>
    implements MyRecipesBloc {}

/// Answers every request without a network: any photo is a bundled one, and
/// the account calls get made-up data.
class _OfflineNetwork extends HttpOverrides {
  final Map<String, Object> replies;
  final List<int> picture;

  _OfflineNetwork(this.replies, this.picture);

  @override
  HttpClient createHttpClient(SecurityContext? context) => _Client(this);
}

class _Client extends Fake implements HttpClient {
  final _OfflineNetwork network;

  _Client(this.network);

  @override
  set autoUncompress(bool value) {}

  @override
  Future<HttpClientRequest> getUrl(Uri url) => openUrl('GET', url);

  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) async {
    final reply = network.replies[url.path];
    return _Request(
      reply == null ? network.picture : utf8.encode(jsonEncode(reply)),
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Headers extends Fake implements HttpHeaders {
  @override
  void set(String name, Object value, {bool preserveHeaderCase = false}) {}

  @override
  void forEach(void Function(String name, List<String> values) action) {}
}

class _Request extends Fake implements HttpClientRequest {
  final List<int> body;

  _Request(this.body);

  @override
  final HttpHeaders headers = _Headers();

  @override
  bool followRedirects = true;

  @override
  int maxRedirects = 5;

  @override
  int contentLength = 0;

  @override
  bool persistentConnection = true;

  @override
  Future<void> addStream(Stream<List<int>> stream) => stream.drain();

  @override
  Future<HttpClientResponse> close() async => _Response(body);
}

class _Response extends Stream<List<int>>
    with Fake
    implements HttpClientResponse {
  final List<int> body;

  _Response(this.body);

  @override
  int get statusCode => 200;

  @override
  int get contentLength => body.length;

  @override
  HttpHeaders get headers => _Headers();

  @override
  bool get isRedirect => false;

  @override
  List<RedirectInfo> get redirects => const [];

  @override
  bool get persistentConnection => true;

  @override
  String get reasonPhrase => 'OK';

  @override
  HttpClientResponseCompressionState get compressionState =>
      HttpClientResponseCompressionState.notCompressed;

  @override
  StreamSubscription<List<int>> listen(
    void Function(List<int> event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) => Stream.value(body).listen(
    onData,
    onError: onError,
    onDone: onDone,
    cancelOnError: cancelOnError,
  );
}

const _pantry = [
  (
    'Tomato',
    'Tomate',
    'طماطم',
    'Vegetables',
    'assets/images/ingredients/tomato.webp',
  ),
  (
    'Lemon',
    'Citron',
    'ليمون',
    'Fruits',
    'assets/images/ingredients/lemon.webp',
  ),
  (
    'Carrot',
    'Carotte',
    'جزر',
    'Vegetables',
    'assets/images/ingredients/carrot.webp',
  ),
  (
    'Cheddar Cheese',
    'Cheddar',
    'جبن شيدر',
    'Dairy',
    'assets/images/ingredients/cheddar.webp',
  ),
  ('Eggs', 'Œufs', 'بيض', 'Protein', 'assets/images/ingredients/eggs.webp'),
  ('Milk', 'Lait', 'حليب', 'Dairy', 'assets/images/ingredients/milk.webp'),
];

const _types = {
  'Vegetables': ('Légumes', 'خضروات'),
  'Fruits': ('Fruits', 'فواكه'),
  'Dairy': ('Produits laitiers', 'ألبان'),
  'Protein': ('Protéines', 'بروتين'),
};

final _photo = File('assets/images/recipes/couscous.png').readAsBytesSync();

final List<Recipe> _recipes = [
  for (final json
      in (jsonDecode(File('assets/data/recipes.json').readAsStringSync())
              as List)
          .where((recipe) => recipe['recipe_image_url'] != '')
          .take(6))
    Recipe.fromJson(json as Map<String, dynamic>),
];

final _chef = createTestChef(name: 'Amina Belkacem', imageUrl: 'http://a/b.jpg')
    .copyWith(
      story: 'I cook the dishes my grandmother taught me in Tlemcen.',
      specialties: ['Couscous', 'Tajine'],
      followersCount: 1280,
    );

UserProfile get _user => createTestUserProfile(
  name: 'Amina Belkacem',
  email: 'amina@example.com',
  isChef: true,
  bio: 'Home cooking from Tlemcen',
  story: 'I started with my grandmother.',
);

const _account = {
  'user_id': 'user-1',
  'user_full_name': 'Amina Belkacem',
  'user_email': 'amina@example.com',
  'user_avatar': 'http://a/b.jpg',
  'user_recipes_count': 12,
  'user_following_count': 5,
  'user_followers_count': 1280,
  'user_is_chef': true,
};

List<Map<String, dynamic>> get _notifications => [
  for (final (index, type) in ['like', 'follow', 'new_recipe'].indexed)
    {
      'notification_id': '$index',
      'notification_type': type,
      'notification_title': 'Recipe liked',
      'notification_message': 'Yacine liked your Chorba recipe.',
      'notification_is_read': index > 0,
      'notification_created_at': DateTime.now()
          .subtract(Duration(minutes: 5 + index * 1000))
          .toIso8601String(),
    },
];

/// Every screen that can be opened on its own, by name.
final Map<String, Widget Function()> appScreens = {
  'onboarding': () => const OnboardingScreen(),
  'login': () => const LoginPage(),
  'signUp': () => const SingupPage(),
  'verifyEmail': () => const OtpVerifyPage(email: 'amina@example.com'),
  'discovery': () => RecipeDiscoveryScreen(onChooseIngredients: () {}),
  'allChefs': () => const AllChefsPage(),
  'chefProfile': () => const ChefProfilePublicPage(chefId: 'chef-1'),
  'cooking': () => CookingModePage(
    title: _recipes.first.name,
    steps: _recipes.first.instructions,
    // The sample recipe's steps are not translated.
    stepsLanguage: 'en',
    ingredients: _recipes.first.ingredientLines,
    voice: _SilentVoice(),
  ),
  'comfort': () => const ComfortPage(),
  'shopping': () => const ShoppingListPage(),
  'companion': () => CompanionPage(
    dish: CompanionDish(
      title: _recipes.first.name,
      ingredients: _recipes.first.ingredientLines,
      steps: _recipes.first.instructions,
    ),
  ),
  'recipeDetails': () => RecipeDetailsPage(recipe: _recipes.first),
  'inventory': () => const InventoryPage(),
  'scanner': () => const FridgeScannerPage(),
  'favourites': () => const FavouritesPage(),
  'notifications': () => const NotificationsPage(),
  'profile': () => const ProfilePage(),
  'personalInfo': () => const PersonalInfoPage(),
  'security': () => const SecurityPage(),
  'myRecipes': () => const MyRecipesPage(),
  'editRecipe': () => const AddEditRecipePage(),
};

/// Screens with nothing behind them, so no back button.
const _firstScreens = {
  'onboarding',
  'login',
  'signUp',
  'discovery',
  'inventory',
  'favourites',
  'profile',
};

const guestScreens = {'profile', 'notifications', 'myRecipes'};

/// A phone draws Arabic and emoji with its own fonts, which tests lack.
const _systemFonts = {
  'SystemArabic': 'C:/Windows/Fonts/segoeui.ttf',
  'SystemEmoji': 'C:/Windows/Fonts/seguiemj.ttf',
};

/// Tajawal first, as the app's own theme has it.
final _fallbacks = ['Tajawal', ..._systemFonts.keys];

ThemeData _withSystemFonts(ThemeData theme) => theme.copyWith(
  textTheme: theme.textTheme.apply(fontFamilyFallback: _fallbacks),
  appBarTheme: theme.appBarTheme.copyWith(
    titleTextStyle: theme.appBarTheme.titleTextStyle!.copyWith(
      fontFamilyFallback: _fallbacks,
    ),
  ),
);

Future<void> loadAppFonts() async {
  for (final MapEntry(key: family, value: path) in _systemFonts.entries) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = ByteData.sublistView(file.readAsBytesSync());
    await (FontLoader(family)..addFont(Future.value(bytes))).load();
  }
  final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json'));
  for (final family in manifest as List) {
    final loader = FontLoader(family['family'] as String);
    for (final font in family['fonts'] as List) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}

class _SilentVoice implements CookVoice {
  @override
  Future<void> speak(String text, String language) async {}

  @override
  Future<void> hush() async {}

  @override
  Future<bool> listen(String language, void Function(String) onHeard) async =>
      true;

  @override
  Future<void> stopListening() async {}
}

Future<void> openScreen(
  WidgetTester tester,
  String name, {
  Locale locale = const Locale('en'),
  bool isDark = false,
  bool isGuest = false,
  double textScale = 1,
  Key? key,
}) async {
  SharedPreferences.setMockInitialValues({});
  dotenv.testLoad(fileInput: 'BASE_URL=http://localhost:5000');
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 2.75;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final previousOverrides = HttpOverrides.current;
  HttpOverrides.global = _OfflineNetwork({
    '/api/users/user-1': _account,
    '/api/user/recipes': [
      for (final recipe in _recipes.take(2))
        {
          'recipe_id': recipe.id,
          'recipe_name': recipe.name,
          'recipe_description': recipe.description,
          'recipe_image_url': recipe.imageUrl,
          'recipe_prep_time': recipe.prepTime,
          'recipe_cook_time': recipe.cookTime,
          'recipe_ingredients': recipe.ingredients,
          'recipe_instructions': recipe.instructions,
        },
    ],
  }, _photo);
  addTearDown(() => HttpOverrides.global = previousOverrides);

  T stub<T extends BlocBase<Object?>>(T bloc, Object? state) {
    when(() => bloc.state).thenReturn(state);
    return bloc;
  }

  final lang = locale.languageCode;
  final items = [
    for (final (en, fr, ar, type, picture) in _pantry)
      {
        'key': en,
        'name_en': en,
        'name_fr': fr,
        'name_ar': ar,
        'type_en': type,
        'type_fr': _types[type]!.$1,
        'type_ar': _types[type]!.$2,
        'imageUrl': picture,
      },
  ];
  final inventory = stub(
    _Inventory(),
    InventoryState(
      available: items.sublist(1),
      browse: items.sublist(0, 1),
      currentLang: lang,
    ),
  );
  databaseFactory = databaseFactoryFfi;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    const MethodChannel('plugins.flutter.io/path_provider'),
    (_) async => Directory('build/screenCache').absolute.path,
  );
  // The bowl counts recipes, which load in real time.
  await tester.runAsync(() => const LocalRecipeCatalogue().load());
  final navigator = GlobalKey<NavigatorState>();

  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: MultiBlocProvider(
        providers: [
          RepositoryProvider(create: (_) => RecipeRepository()),
          BlocProvider<AuthCubit>.value(
            value: stub(
              _Auth(),
              isGuest
                  ? AuthState()
                  : AuthState(userId: 'user-1', accessToken: 'test'),
            ),
          ),
          BlocProvider<ComfortCubit>(create: (_) => ComfortCubit()),
          BlocProvider<UseSoonCubit>(create: (_) => UseSoonCubit({'Milk'})),
          BlocProvider<ShoppingCubit>(
            create: (_) => ShoppingCubit(['2 eggs', '1 cup milk']),
          ),
          BlocProvider<LocaleCubit>.value(value: stub(_Locale(), locale)),
          BlocProvider<ThemeCubit>.value(
            value: stub(_Theme(), isDark ? ThemeMode.dark : ThemeMode.light),
          ),
          BlocProvider<DiscoveryBloc>.value(
            value: stub(
              _Discovery(),
              DiscoveryState(
                chefs: [_chef],
                shelves: {RecipeCategory.quick: _recipes},
                hotRecipes: _recipes,
                seasonalRecipes: _recipes,
              ),
            ),
          ),
          BlocProvider<ChefsBloc>.value(
            value: stub(
              _Chefs(),
              ChefsState(
                superHotChefs: [_chef],
                allChefs: [
                  _chef,
                  for (var i = 0; i < 12; i++)
                    _chef.copyWith(id: '$i', isOnFire: false),
                ],
              ),
            ),
          ),
          BlocProvider<ChefProfileBloc>.value(
            value: stub(
              _ChefProfile(),
              ChefProfileState(chef: _chef, recipes: _recipes),
            ),
          ),
          BlocProvider<FavouritesBloc>.value(
            value: stub(
              _Favourites(),
              FavouritesState(
                displayRecipes: _recipes.take(3).toList(),
                categories: [
                  {'title': 'All Saved', 'recipes': _recipes.take(3).toList()},
                  {'title': 'Dessert', 'recipes': _recipes.take(2).toList()},
                  {'title': 'Easy', 'recipes': _recipes.take(1).toList()},
                ],
              ),
            ),
          ),
          BlocProvider<NotificationsBloc>.value(
            value: stub(
              _Notifications(),
              NotificationsLoaded(_notifications, 1),
            ),
          ),
          BlocProvider<ProfileBloc>.value(
            value: stub(_Profile(), ProfileState(profile: _user)),
          ),
          BlocProvider<MyRecipesBloc>.value(
            value: stub(_MyRecipes(), const MyRecipesState()),
          ),
          BlocProvider<InventoryBloc>.value(value: inventory),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: _withSystemFonts(lightTheme),
          darkTheme: _withSystemFonts(darkTheme),
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorKey: navigator,
          home: _firstScreens.contains(name)
              ? appScreens[name]!()
              : const Scaffold(),
        ),
      ),
    ),
  );
  if (!_firstScreens.contains(name)) {
    unawaited(
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => appScreens[name]!()),
      ),
    );
  }
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Removes the screen and lets the picture cache finish its clean up timer.
Future<void> closeScreen(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 11));
}

/// Lets pictures decode, which needs real time, so they show in a capture.
Future<void> loadPictures(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

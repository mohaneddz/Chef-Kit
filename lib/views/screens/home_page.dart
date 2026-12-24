import 'package:chefkit/views/screens/favourite/favourites_page.dart';
import 'package:chefkit/views/screens/recipe/recipe_loading_page.dart';
import 'package:chefkit/views/screens/inventory/inventory_page.dart';
import 'package:chefkit/views/screens/profile/profile_page.dart';
import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'discovery/discovery_page.dart';
import 'package:chefkit/views/layout/custom_bottom_navbar.dart';
import 'package:flutter/material.dart';
import 'package:chefkit/blocs/favourites/favourites_bloc.dart';
import 'package:chefkit/blocs/favourites/favourites_events.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/recipe_generation_modal.dart';

class HomePage extends StatefulWidget {
  final int initialIndex;

  const HomePage({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  final List<Widget> _screens = [
    RecipeDiscoveryScreen(),
    InventoryPage(),
    const SizedBox.shrink(), // The Cook action opens a sheet, not a tab.
    FavouritesPage(),
    ProfilePage(),
  ];

  void _selectTab(int index) {
    if (index == 2) {
      _openCookSheet();
      return;
    }
    if (index == 3) {
      final l10n = AppLocalizations.of(context)!;
      context.read<FavouritesBloc>().add(
        RefreshFavourites(
          allSavedText: l10n.allSaved,
          recipeText: l10n.recipeSingular,
          recipesText: l10n.recipePlural,
          locale: Localizations.localeOf(context).languageCode,
          otherText: l10n.otherCategory,
        ),
      );
    }
    ScaffoldMessenger.of(context).clearSnackBars();
    setState(() => _selectedIndex = index);
  }

  void _openCookSheet() {
    final inventory = context.read<InventoryBloc>().state;
    final lang = inventory.currentLang;
    // Display name to the English name the backend expects.
    final names = {
      for (final item in inventory.available)
        item['name_$lang'] ?? item['name_en']!: item['key']!,
    };
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => RecipeGenerationModal(
        availableIngredients: names.keys.toList(),
        onChooseIngredients: () => _selectTab(1),
        onProceed: (maxMinutes, selected) => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RecipeLoadingPage(
              selectedIngredients: [for (final name in selected) names[name]!],
              displayIngredients: selected,
              maxMinutes: maxMinutes,
              language: Localizations.localeOf(context).languageCode,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Android back returns to the first tab before leaving the app.
    return PopScope(
      canPop: _selectedIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _selectTab(0);
      },
      child: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: _screens),
        // Hidden while typing so it does not float over the keyboard.
        floatingActionButton: MediaQuery.viewInsetsOf(context).bottom > 0
            ? null
            : CookButton(onPressed: () => _selectTab(2)),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButtonAnimator: FloatingActionButtonAnimator.noAnimation,
        bottomNavigationBar: CustomBottomNavigationBar(
          selectedIndex: _selectedIndex,
          onItemTapped: _selectTab,
        ),
      ),
    );
  }
}

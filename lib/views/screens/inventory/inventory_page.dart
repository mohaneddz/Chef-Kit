import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/blocs/inventory/inventory_state.dart';
import 'package:chefkit/blocs/locale/locale_cubit.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/ingredient_categories.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/screens/inventory/shopping_list_page.dart';
import 'package:chefkit/views/widgets/inventory/voice_add_button.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/top_navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons/lucide_icons.dart';

typedef Ingredient = Map<String, String>;

class InventoryPage extends StatefulWidget {
  const InventoryPage({super.key});

  @override
  State<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends State<InventoryPage> {
  bool _pantryOnly = false;
  String? _type;
  int _searchReset = 0;

  @override
  void initState() {
    super.initState();
    final lang = context.read<LocaleCubit>().state.languageCode;
    context.read<InventoryBloc>().add(LoadInventoryEvent(lang));
  }

  void _search(String value) =>
      context.read<InventoryBloc>().add(SearchInventoryEvent(value));

  void _toggle(Ingredient item, {required bool isOwned}) => context
      .read<InventoryBloc>()
      .add(isOwned ? RemoveIngredientEvent(item) : AddIngredientEvent(item));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<LocaleCubit, Locale>(
      listener: (context, locale) {
        setState(() => _type = null);
        context.read<InventoryBloc>().add(
          LoadInventoryEvent(locale.languageCode),
        );
      },
      child: BlocBuilder<InventoryBloc, InventoryState>(
        builder: (context, state) {
          final lang = state.currentLang;
          String nameOf(Ingredient i) => i['name_$lang'] ?? i['name_en'] ?? '';
          String typeOf(Ingredient i) => i['type_en'] ?? '';
          String typeLabel(Ingredient i) => i['type_$lang'] ?? typeOf(i);

          final ownedKeys = {for (final i in state.available) i['key']};
          final everything = [...state.available, ...state.browse]
            ..sort((a, b) => nameOf(a).compareTo(nameOf(b)));
          final inTab = _pantryOnly
              ? everything.where((i) => ownedKeys.contains(i['key'])).toList()
              : everything;
          final types = <String, String>{
            for (final i in inTab) typeOf(i): typeLabel(i),
          };
          final isSimple =
              context.watch<ComfortCubit?>()?.state.hasSimpleLayout ?? false;
          // Both tabs keep the pills, so switching does not move the grid.
          final showTypes = !isSimple && types.isNotEmpty;
          final type = showTypes && types.containsKey(_type) ? _type : null;
          final query = state.searchTerm.toLowerCase();
          final shown = [
            for (final i in inTab)
              if ((type == null || typeOf(i) == type) &&
                  nameOf(i).toLowerCase().contains(query))
                i,
          ];

          return Scaffold(
            appBar: TopNavBar(
              title: l10n.inventoryTitle,
              subtitle: l10n.inventorySubtitle,
              art: HeaderArt.kitchenShelf,
            ),
            floatingActionButton: ElevatedButton.icon(
              key: const Key('openFridgeScanner'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 56),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                elevation: 4,
              ),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const FridgeScannerPage()),
              ),
              icon: const Icon(Icons.document_scanner_outlined),
              label: Text(l10n.scanFridge),
            ),
            body: CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverList.list(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Column(
                        children: [
                          Row(
                            spacing: 8,
                            children: [
                              Expanded(
                                child: SearchBarWidget(
                                  key: ValueKey(_searchReset),
                                  hintText: l10n.searchIngredient,
                                  onChanged: _search,
                                ),
                              ),
                              VoiceAddButton(
                                language: lang,
                                missing: [
                                  for (final i in everything)
                                    if (!ownedKeys.contains(i['key'])) i,
                                ],
                                onAdd: (item) => context
                                    .read<InventoryBloc>()
                                    .add(AddIngredientEvent(item)),
                              ),
                              IconButton.outlined(
                                tooltip: l10n.shoppingList,
                                color: context.brandText,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const ShoppingListPage(),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.shopping_basket_outlined,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Material(
                            color: context.cardSurface,
                            elevation: context.isDarkTheme ? 0 : 3,
                            shadowColor: AppColors.warmShadow,
                            shape: const StadiumBorder(),
                            child: SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<bool>(
                                showSelectedIcon: false,
                                style: SegmentedButton.styleFrom(
                                  selectedBackgroundColor: context.brandTint,
                                  selectedForegroundColor: context.brandText,
                                  visualDensity: const VisualDensity(
                                    vertical: 2,
                                  ),
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                                segments: [
                                  ButtonSegment(
                                    value: false,
                                    label: Text(
                                      l10n.allIngredientsTab(everything.length),
                                    ),
                                  ),
                                  ButtonSegment(
                                    value: true,
                                    label: Text(
                                      l10n.pantryTab(ownedKeys.length),
                                    ),
                                  ),
                                ],
                                selected: {_pantryOnly},
                                onSelectionChanged: (value) =>
                                    setState(() => _pantryOnly = value.first),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showTypes)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        child: Row(
                          spacing: 8,
                          children: [
                            for (final entry in [
                              MapEntry<String?, String>(
                                null,
                                l10n.ingredientTypeAll,
                              ),
                              ...types.entries,
                            ])
                              ChoiceChip(
                                avatar: Icon(
                                  entry.key == null
                                      ? LucideIcons.layoutGrid
                                      : IngredientCategory.of(entry.key!).icon,
                                  size: 16,
                                  color: entry.key == null
                                      ? context.brandText
                                      : IngredientCategory.of(
                                          entry.key!,
                                        ).colourIn(context),
                                ),
                                showCheckmark: false,
                                label: Text(entry.value),
                                selected: type == entry.key,
                                selectedColor: context.brandTint,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.padded,
                                onSelected: (_) =>
                                    setState(() => _type = entry.key),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
                if (shown.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _emptyState(l10n, state.searchTerm),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      showTypes ? 8 : 20,
                      20,
                      96,
                    ),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent:
                            MediaQuery.textScalerOf(context).scale(140) *
                            (isSimple ? 1.35 : 1),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent:
                            (isSimple ? 164 : 122) +
                            MediaQuery.textScalerOf(context).scale(36),
                      ),
                      itemCount: shown.length,
                      itemBuilder: (context, index) {
                        final item = shown[index];
                        final isOwned = ownedKeys.contains(item['key']);
                        return IngredientCard(
                          key: ValueKey(item['key']),
                          imageUrl: item['imageUrl']!,
                          ingredientName: nameOf(item),
                          ingredientType: typeOf(item),
                          isOwned: isOwned,
                          onPressed: () => _toggle(item, isOwned: isOwned),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _emptyState(AppLocalizations l10n, String query) {
    if (query.isNotEmpty) {
      return StateMessage(
        art: StateArt.nothingFound,
        title: l10n.noResultsFor(query),
        message: l10n.ingredientNotFoundHint,
        actionLabel: l10n.showAll,
        onAction: () {
          setState(() {
            _type = null;
            _pantryOnly = false;
            _searchReset++;
          });
          _search('');
        },
      );
    }
    return StateMessage(
      art: StateArt.emptyKitchen,
      title: l10n.pantryEmptyTitle,
      message: l10n.pantryEmptyMessage,
      actionLabel: l10n.chooseIngredients,
      onAction: () => setState(() => _pantryOnly = false),
    );
  }
}

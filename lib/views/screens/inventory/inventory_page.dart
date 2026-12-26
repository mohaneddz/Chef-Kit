import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/blocs/inventory/inventory_event.dart';
import 'package:chefkit/blocs/inventory/inventory_state.dart';
import 'package:chefkit/blocs/locale/locale_cubit.dart';
import 'package:chefkit/blocs/comfort/comfort_cubit.dart';
import 'package:chefkit/blocs/shopping/use_soon_cubit.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/inventory/fridge_scanner_page.dart';
import 'package:chefkit/views/widgets/cook_sheet.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/inventory/kitchen_bowl.dart';
import 'package:chefkit/views/screens/inventory/shopping_list_page.dart';
import 'package:chefkit/views/widgets/inventory/voice_add_button.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:chefkit/views/widgets/top_navbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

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

  void _toggle(Ingredient item, String name, {required bool isOwned}) {
    final bloc = context.read<InventoryBloc>();
    if (!isOwned) {
      bloc.add(AddIngredientEvent(item));
      return;
    }
    bloc.add(RemoveIngredientEvent(item));
    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.ingredientRemoved(name)),
          persist: false,
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () => bloc.add(AddIngredientEvent(item)),
          ),
        ),
      );
  }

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
          final type = types.containsKey(_type) ? _type : null;
          final query = state.searchTerm.toLowerCase();
          final shown = [
            for (final i in inTab)
              if ((type == null || typeOf(i) == type) &&
                  nameOf(i).toLowerCase().contains(query))
                i,
          ];

          final isSimple =
              context.watch<ComfortCubit?>()?.state.hasSimpleLayout ?? false;
          final useSoon = context.watch<UseSoonCubit?>()?.state;

          return Scaffold(
            appBar: TopNavBar(
              title: l10n.inventoryTitle,
              subtitle: l10n.inventorySubtitle,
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
                            spacing: 10,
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
                              ElevatedButton.icon(
                                key: const Key('openFridgeScanner'),
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(0, 52),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                ),
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const FridgeScannerPage(),
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.document_scanner_outlined,
                                ),
                                label: Text(l10n.scanFridge),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: SegmentedButton<bool>(
                              showSelectedIcon: false,
                              style: SegmentedButton.styleFrom(
                                selectedBackgroundColor: context.brandTint,
                                selectedForegroundColor: context.brandText,
                                minimumSize: const Size(0, 48),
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
                                  label: Text(l10n.pantryTab(ownedKeys.length)),
                                ),
                              ],
                              selected: {_pantryOnly},
                              onSelectionChanged: (value) =>
                                  setState(() => _pantryOnly = value.first),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (types.length > 1 && !isSimple)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 4,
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
                    if (state.available.isNotEmpty &&
                        query.isEmpty &&
                        !isSimple)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Center(
                          child: KitchenBowl(
                            items: state.available,
                            onTap: () => showCookSheet(
                              context,
                              onChooseIngredients: () =>
                                  setState(() => _pantryOnly = false),
                            ),
                          ),
                        ),
                      ),
                    if (useSoon != null &&
                        state.available.isNotEmpty &&
                        query.isEmpty &&
                        !isSimple)
                      _UseSoon(
                        items: state.available,
                        chosen: useSoon,
                        nameOf: nameOf,
                      ),
                    Center(
                      child: TextButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const ShoppingListPage(),
                          ),
                        ),
                        icon: const Icon(Icons.shopping_basket_outlined),
                        label: Text(l10n.shoppingList),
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
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent:
                            MediaQuery.textScalerOf(context).scale(140) *
                            (isSimple ? 1.35 : 1),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        mainAxisExtent:
                            (isSimple ? 150 : 108) +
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
                          ingredientType: typeLabel(item),
                          isOwned: isOwned,
                          onPressed: () =>
                              _toggle(item, nameOf(item), isOwned: isOwned),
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
        icon: Icons.search_off,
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
      icon: Icons.kitchen_outlined,
      title: l10n.pantryEmptyTitle,
      message: l10n.pantryEmptyMessage,
      actionLabel: l10n.chooseIngredients,
      onAction: () => setState(() => _pantryOnly = false),
    );
  }
}

class _UseSoon extends StatelessWidget {
  final List<Ingredient> items;
  final Set<String> chosen;
  final String Function(Ingredient) nameOf;

  const _UseSoon({
    required this.items,
    required this.chosen,
    required this.nameOf,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Column(
        children: [
          Text(
            l10n.useSoonTitle,
            style: TextStyle(fontSize: 13, color: context.mutedText),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 8,
              children: [
                for (final item in items)
                  FilterChip(
                    avatar: chosen.contains(item['key'])
                        ? null
                        : const Icon(Icons.schedule, size: 18),
                    label: Text(nameOf(item)),
                    selected: chosen.contains(item['key']),
                    selectedColor: context.brandTint,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) =>
                        context.read<UseSoonCubit>().toggle(item['key']!),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

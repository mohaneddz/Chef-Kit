import 'package:chefkit/blocs/inventory/inventory_bloc.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/inventory/ingredient_card.dart';
import 'package:chefkit/views/widgets/search_bar_widget.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Searchable list of ChefKit's ingredients. Resolves to null when dismissed.
Future<Map<String, String>?> pickIngredient(
  BuildContext context,
  List<Map<String, String>> catalog,
) {
  final lang = context.read<InventoryBloc>().state.currentLang;
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _IngredientPicker(catalog: catalog, lang: lang),
  );
}

class _IngredientPicker extends StatefulWidget {
  final List<Map<String, String>> catalog;
  final String lang;

  const _IngredientPicker({required this.catalog, required this.lang});

  @override
  State<_IngredientPicker> createState() => _IngredientPickerState();
}

class _IngredientPickerState extends State<_IngredientPicker> {
  String _query = '';

  String _name(Map<String, String> item) =>
      item['name_${widget.lang}'] ?? item['name_en']!;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = _query.trim().toLowerCase();
    final shown = [
      for (final item in widget.catalog)
        if (_name(item).toLowerCase().contains(query) ||
            item['name_en']!.toLowerCase().contains(query))
          item,
    ]..sort((a, b) => _name(a).compareTo(_name(b)));

    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.scannerPickTitle,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            SearchBarWidget(
              hintText: l10n.searchIngredient,
              onChanged: (value) => setState(() => _query = value),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: shown.isEmpty
                  ? StateMessage(
                      art: StateArt.nothingFound,
                      title: l10n.noResultsFor(_query),
                    )
                  : ListView.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, index) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: SizedBox.square(
                          dimension: 40,
                          child: IngredientPicture(shown[index]['imageUrl']!),
                        ),
                        title: Text(_name(shown[index])),
                        onTap: () => Navigator.pop(context, shown[index]),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:chefkit/blocs/shopping/shopping_cubit.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ShoppingListPage extends StatelessWidget {
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cubit = context.read<ShoppingCubit>();
    final items = context.watch<ShoppingCubit>().state;

    void bought(String item) {
      final before = cubit.state;
      cubit.remove(item);
      ScaffoldMessenger.of(context)
        ..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.ingredientRemoved(item)),
            persist: false,
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => cubit.restore(before),
            ),
          ),
        );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.shoppingList), centerTitle: true),
      body: items.isEmpty
          ? StateMessage(
              icon: Icons.shopping_basket_outlined,
              title: l10n.shoppingEmptyTitle,
              message: l10n.shoppingEmptyMessage,
            )
          : ListView(
              children: [
                for (final item in items)
                  CheckboxListTile(
                    value: false,
                    title: Text(item),
                    controlAffinity: ListTileControlAffinity.leading,
                    onChanged: (_) => bought(item),
                  ),
              ],
            ),
    );
  }
}

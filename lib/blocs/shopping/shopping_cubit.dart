import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Things to buy, kept on the device.
class ShoppingCubit extends Cubit<List<String>> {
  ShoppingCubit([super.saved = const []]);

  static const _key = 'shoppingList';

  static Future<List<String>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key) ?? [];
  }

  void addAll(Iterable<String> items) =>
      _change([...state, ...items.toSet().difference(state.toSet())]);

  void remove(String item) => _change([...state]..remove(item));

  void restore(List<String> items) => _change(items);

  void _change(List<String> items) {
    emit(items);
    unawaited(
      SharedPreferences.getInstance().then(
        (preferences) => preferences.setStringList(_key, items),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pantry ingredients to cook before they spoil, by English name.
class UseSoonCubit extends Cubit<Set<String>> {
  UseSoonCubit([super.saved = const {}]);

  static const _key = 'useSoon';

  static Future<Set<String>> load() async {
    final preferences = await SharedPreferences.getInstance();
    return {...?preferences.getStringList(_key)};
  }

  void toggle(String name) {
    final next = state.contains(name)
        ? state.difference({name})
        : {...state, name};
    emit(next);
    unawaited(
      SharedPreferences.getInstance().then(
        (preferences) => preferences.setStringList(_key, [...next]),
      ),
    );
  }
}

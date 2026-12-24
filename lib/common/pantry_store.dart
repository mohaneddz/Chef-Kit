import 'package:shared_preferences/shared_preferences.dart';

/// Remembers which ingredients the user owns between launches.
class PantryStore {
  const PantryStore();

  static const _key = 'pantry_ingredient_keys';

  Future<List<String>> read() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_key) ?? const [];
  }

  Future<void> write(Iterable<String> ingredientKeys) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setStringList(_key, ingredientKeys.toList());
  }
}

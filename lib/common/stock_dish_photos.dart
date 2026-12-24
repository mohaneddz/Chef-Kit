import 'package:chefkit/domain/models/recipe.dart';

/// Stock photos for recipes that have none, matched by dish type. The same set
/// as the ChefKit website; they illustrate the category, not the exact dish.
const _byKeyword = <List<String>, String>{
  ['pizza', 'flatbread']: '1565299624946-b28f40a0ae38',
  ['salmon', 'fish', 'shrimp', 'seafood', 'tuna']: '1467003909585-2f8a72700288',
  ['cookie', 'biscotti', 'brownie', 'macaron']: '1499636136210-6f4ee915583e',
  ['cake', 'pie', 'tart', 'muffin', 'cupcake', 'cobbler', 'pudding', 'dessert']:
      '1578985545062-69928b1d9587',
  ['chicken', 'turkey', 'poultry', 'wing']: '1598103442097-8b74394b95c6',
  ['beef', 'steak', 'burger', 'meatball', 'taco', 'chili', 'lamb']:
      '1544025162-d76694265947',
  ['pasta', 'spaghetti', 'lasagna', 'noodle', 'risotto']:
      '1621996346565-e3dbc646d9a9',
  ['soup', 'stew', 'bean', 'broth', 'curry', 'lentil']:
      '1547592166-23ac45744acd',
  ['salad', 'bowl', 'veggie', 'vegetable', 'avocado', 'spinach']:
      '1512621776951-a57141f2eefd',
  ['bread', 'toast', 'sandwich', 'pancake', 'waffle', 'egg', 'omelet']:
      '1525351484163-7529414344d8',
};

const _others = [
  '1504674900247-0877df9cc836',
  '1540189549336-e6e99c3679fe',
  '1555939594-58d7cb561ad1',
  '1476224203421-9ac39bcb3327',
];

String stockPhotoFor(Recipe recipe) {
  // The name says what the dish is; tags only decide when the name does not.
  final id =
      _match(recipe.name) ??
      _match(recipe.tags.join(' ')) ??
      _others[recipe.name.codeUnits.fold(0, (sum, unit) => sum + unit) %
          _others.length];
  return 'https://images.unsplash.com/photo-$id?w=800&auto=format&fit=crop&q=80';
}

String? _match(String text) {
  for (final entry in _byKeyword.entries) {
    final words = RegExp(
      '\\b(${entry.key.join('|')})(s|es)?\\b',
      caseSensitive: false,
    );
    if (words.hasMatch(text)) return entry.value;
  }
  return null;
}

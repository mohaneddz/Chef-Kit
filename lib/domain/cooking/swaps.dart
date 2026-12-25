import 'package:chefkit/domain/recipe_matcher.dart';

/// Kitchen stand-ins, written as (English, French, Arabic). Longer names come
/// first so that "tomato paste" is not read as "tomato".
const _swaps = {
  'sour cream': ('plain yogurt', 'du yaourt nature', 'زبادي طبيعي'),
  'heavy cream': (
    'milk with melted butter',
    'du lait avec du beurre fondu',
    'حليب مع زبدة ذائبة',
  ),
  'buttermilk': (
    'milk with a little lemon',
    'du lait avec un peu de citron',
    'حليب مع قليل من الليمون',
  ),
  'tomato paste': (
    'tomatoes, cooked down',
    'des tomates bien réduites',
    'طماطم مطبوخة حتى تثخن',
  ),
  'brown sugar': (
    'white sugar with a little honey',
    'du sucre blanc avec un peu de miel',
    'سكر أبيض مع قليل من العسل',
  ),
  'lemon juice': ('a little vinegar', 'un peu de vinaigre', 'قليل من الخل'),
  'baking powder': (
    'baking soda with a little lemon',
    'du bicarbonate avec un peu de citron',
    'بيكربونات مع قليل من الليمون',
  ),
  'vegetable oil': (
    'olive oil or melted butter',
    'de l’huile d’olive ou du beurre fondu',
    'زيت زيتون أو زبدة ذائبة',
  ),
  'butter': ('oil', 'de l’huile', 'زيت'),
  'milk': (
    'water with a spoon of yogurt',
    'de l’eau avec une cuillère de yaourt',
    'ماء مع ملعقة زبادي',
  ),
  'yogurt': (
    'milk with a little lemon',
    'du lait avec un peu de citron',
    'حليب مع قليل من الليمون',
  ),
  'lemon': ('a little vinegar', 'un peu de vinaigre', 'قليل من الخل'),
  'chicken': (
    'turkey, cooked the same way',
    'de la dinde, cuite de la même façon',
    'ديك رومي بنفس طريقة الطهي',
  ),
  'garlic': (
    'a pinch of garlic powder',
    'une pincée d’ail en poudre',
    'رشة ثوم مجفف',
  ),
  'onion': ('a shallot or leek', 'une échalote ou un poireau', 'كراث'),
  'honey': ('sugar', 'du sucre', 'سكر'),
};

/// What could replace the ingredient a recipe line asks for.
String? swapFor(String line, String language) {
  for (final MapEntry(key: name, value: (en, fr, ar)) in _swaps.entries) {
    if (lineUsesIngredient(line, name)) {
      return switch (language) {
        'fr' => fr,
        'ar' => ar,
        _ => en,
      };
    }
  }
  return null;
}

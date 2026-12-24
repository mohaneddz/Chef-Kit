import 'dart:math';

import 'package:chefkit/domain/fridge_scanner/detected_ingredient.dart';

/// Normalizes free-form vision model labels onto ChefKit's canonical ingredient catalog,
/// groups multiple spatial instances of the same ingredient, and flags inventory duplicates.
class IngredientNormalizer {
  /// Curated mapping from common real-world fridge/grocery terms to ChefKit's `name_en` keys.
  static const Map<String, String> _aliases = {
    // Produce
    'tomatoes': 'Tomato',
    'cherry tomato': 'Tomato',
    'cherry tomatoes': 'Tomato',
    'roma tomato': 'Tomato',
    'vine tomato': 'Tomato',
    'vine tomatoes': 'Tomato',
    'potatoes': 'Potato',
    'onions': 'Onion',
    'red onion': 'Onion',
    'yellow onion': 'Onion',
    'white onion': 'Onion',
    'green onion': 'Onion',
    'spring onion': 'Onion',
    'garlic bulb': 'Garlic',
    'garlic cloves': 'Garlic',
    'carrots': 'Carrot',
    'baby carrots': 'Carrot',
    'broccoli florets': 'Broccoli',
    'baby spinach': 'Spinach',
    'spinach bag': 'Spinach',
    'bell peppers': 'Bell Pepper',
    'red pepper': 'Bell Pepper',
    'green pepper': 'Bell Pepper',
    'yellow pepper': 'Bell Pepper',
    'capsicum': 'Bell Pepper',
    'sweet pepper': 'Bell Pepper',
    'lemons': 'Lemon',
    'avocados': 'Avocado',
    'aubergine': 'Eggplant',
    'courgette': 'Zucchini',
    'cilantro': 'Coriander',
    'champignon': 'Mushrooms',
    'mushroom': 'Mushrooms',
    'chili pepper': 'Green Chili',
    'white cabbage': 'Cabbage',
    'date': 'Dates',
    'prawns': 'Shrimp',

    // Dairy & Eggs
    'egg': 'Eggs',
    'egg carton': 'Eggs',
    'eggs carton': 'Eggs',
    'boiled eggs': 'Eggs',
    'milk carton': 'Milk',
    'milk jug': 'Milk',
    'skim milk': 'Milk',
    'whole milk': 'Milk',
    'lait': 'Milk',
    'cheese': 'Cheddar Cheese',
    'cheddar': 'Cheddar Cheese',
    'cheese block': 'Cheddar Cheese',
    'cheese wheel': 'Cheddar Cheese',
    'sliced cheese': 'Cheddar Cheese',
    'fromage': 'Cheddar Cheese',
    'yoghurt': 'Yogurt',
    'greek yogurt': 'Yogurt',
    'yaourt': 'Yogurt',
    'unsalted butter': 'Butter',
    'salted butter': 'Butter',
    'butter stick': 'Butter',
    'beurre': 'Butter',
    'cream': 'Heavy Cream',
    'whipping cream': 'Heavy Cream',
    'mozzarella cheese': 'Mozzarella',
    'parmesan cheese': 'Parmesan',
    'feta': 'Feta Cheese',
    'philadelphia': 'Cream Cheese',

    // Proteins
    'chicken': 'Chicken Breast',
    'raw chicken': 'Chicken Breast',
    'poultry': 'Chicken Breast',
    'beef': 'Ground Beef',
    'minced beef': 'Ground Beef',
    'minced meat': 'Ground Beef',
    'salmon': 'Salmon Fillet',
    'chicken escalope': 'Escalope',

    // Condiments, Oils & Pantry
    'tomato ketchup': 'Ketchup',
    'heinz ketchup': 'Ketchup',
    'yellow mustard': 'Mustard',
    'dijon mustard': 'Mustard',
    'honey mustard': 'Mustard',
    'mayo': 'Mayonnaise',
    'hellmanns': 'Mayonnaise',
    'kikkoman': 'Soy Sauce',
    'chili sauce': 'Hot Sauce',
    'sweet chili sauce': 'Hot Sauce',
    'sriracha': 'Hot Sauce',
    'tabasco': 'Hot Sauce',
    'harissa': 'Hot Sauce',
    'canola oil': 'Vegetable Oil',
    'sunflower oil': 'Vegetable Oil',
    'cooking oil': 'Vegetable Oil',
    'extra virgin olive oil': 'Olive Oil',
    'apple cider vinegar': 'Apple Vinegar',
    'cider vinegar': 'Apple Vinegar',
    'flour': 'All-Purpose Flour',
    'wheat flour': 'Whole Wheat Flour',
    'spaghetti': 'Pasta',
    'macaroni': 'Pasta',
    'loaf': 'Bread',
    'sliced bread': 'Bread',
    'baguette': 'Bread',
    'english muffins': 'Bread',
    'toast': 'Bread',
    'white rice': 'Rice',
    'basmati rice': 'Rice',
    'chicken stock': 'Chicken Broth',
    'vegetable stock': 'Vegetable Broth',
    'stock': 'Broth',
    'tomato puree': 'Tomato Paste',
    'concentrated tomato': 'Tomato Paste',
    'ginger root': 'Ginger',
    'fresh ginger': 'Ginger',
    'fresh basil': 'Basil',
    'water bottle': 'Water',
    'mineral water': 'Water',
    'sparkling water': 'Water',
  };

  /// "Orange juice" is not an orange: these words change what a food is.
  static const _changesMeaning = {
    'juice',
    'jam',
    'jelly',
    'sauce',
    'soup',
    'oil',
    'chips',
    'crisps',
    'salad',
    'pie',
    'cake',
    'powder',
    'syrup',
    'vinegar',
    'paste',
    'milk',
    'butter',
    'bread',
    'soda',
    'tea',
    'pickled',
    'ice',
  };

  static bool _isSameFood(String label, String name) => label
      .split(' ')
      .toSet()
      .difference(name.split(' ').toSet())
      .intersection(_changesMeaning)
      .isEmpty;

  /// Matches a single raw label string to the best ChefKit catalog entry, or `null`.
  static Map<String, String>? matchCatalogItem(
    String rawLabel,
    List<Map<String, String>> catalog,
  ) {
    if (rawLabel.trim().isEmpty || catalog.isEmpty) return null;

    final cleaned = _clean(rawLabel);
    if (cleaned.isEmpty) return null;

    // 1. Exact match against en/fr/ar names
    for (final item in catalog) {
      if (_clean(item['name_en'] ?? '') == cleaned ||
          _clean(item['name_fr'] ?? '') == cleaned ||
          _clean(item['name_ar'] ?? '') == cleaned ||
          _clean(item['key'] ?? '') == cleaned) {
        return item;
      }
    }

    // 2. Curated alias dictionary lookup (exact or singularized)
    final singular = _singularize(cleaned);
    final aliasTarget = _aliases[cleaned] ?? _aliases[singular];
    if (aliasTarget != null) {
      final found = _findByKey(aliasTarget, catalog);
      if (found != null) return found;
    }

    // 3. Longest-specific substring match (e.g., "tomato paste" over "tomato")
    final sortedCatalog = List<Map<String, String>>.from(catalog)
      ..sort(
        (a, b) =>
            (b['name_en']?.length ?? 0).compareTo(a['name_en']?.length ?? 0),
      );

    for (final item in sortedCatalog) {
      final en = _clean(item['name_en'] ?? '');
      if (!_isSameFood(cleaned, en)) continue;
      if (en.length >= 3 && _containsWholeWord(cleaned, en)) {
        return item;
      }
      final enSing = _singularize(en);
      if (enSing.length >= 3 && _containsWholeWord(cleaned, enSing)) {
        return item;
      }
    }

    // 4. Alias substring match (e.g., "heinz tomato ketchup bottle")
    final sortedAliases = _aliases.entries.toList()
      ..sort((a, b) => b.key.length.compareTo(a.key.length));
    for (final entry in sortedAliases) {
      if (_containsWholeWord(cleaned, entry.key) &&
          _isSameFood(cleaned, entry.key)) {
        final found = _findByKey(entry.value, catalog);
        if (found != null) return found;
      }
    }

    // 5. Fuzzy Levenshtein similarity fallback (>= 0.78)
    Map<String, String>? bestItem;
    double bestScore = 0.0;
    for (final item in catalog) {
      final en = _clean(item['name_en'] ?? '');
      if (en.isEmpty) continue;
      final score = max(
        _similarity(cleaned, en),
        _similarity(singular, _singularize(en)),
      );
      if (score > bestScore) {
        bestScore = score;
        bestItem = item;
      }
    }
    if (bestScore >= 0.78) {
      return bestItem;
    }

    return null;
  }

  /// Matches the labels, merges repeats of one ingredient into a single row,
  /// and marks what the user already has. Only certain, new ingredients start
  /// ticked.
  static List<DetectedIngredient> normalizeAndGroup({
    required List<RawIngredientDetection> rawDetections,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) {
    final groups = <String, List<RawIngredientDetection>>{};
    final matches = <String, Map<String, String>?>{};
    for (final raw in rawDetections) {
      final match = matchCatalogItem(raw.label, catalog);
      final group = match?['key'] ?? '?${_singularize(_clean(raw.label))}';
      groups.putIfAbsent(group, () => []).add(raw);
      matches[group] = match;
    }

    final rows = [
      for (final (index, MapEntry(key: group, value: items))
          in groups.entries.indexed)
        () {
          final match = matches[group];
          final isOwned = existingInventoryKeys.contains(match?['key']);
          final isCertain = items.any((item) => item.isCertain);
          return DetectedIngredient(
            id: 'found_$index',
            rawLabel: items.first.label,
            ingredient: match,
            isCertain: isCertain,
            boxes: [for (final item in items) ?item.box],
            isSelected: match != null && isCertain && !isOwned,
            isOwned: isOwned,
          );
        }(),
    ];

    int rank(DetectedIngredient item) =>
        item.isOwned ? 2 : (item.needsCheck ? 1 : 0);
    return [
      for (var level = 0; level < 3; level++)
        ...rows.where((row) => rank(row) == level),
    ];
  }

  static Map<String, String>? _findByKey(
    String targetKey,
    List<Map<String, String>> catalog,
  ) {
    final target = targetKey.toLowerCase();
    for (final item in catalog) {
      if ((item['key'] ?? '').toLowerCase() == target ||
          (item['name_en'] ?? '').toLowerCase() == target) {
        return item;
      }
    }
    return null;
  }

  static String _clean(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r"['’]"), '')
        .replaceAll(RegExp(r'[^a-z0-9\u0600-\u06FF\u00C0-\u024F\s-]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static String _singularize(String s) {
    if (s.endsWith('ies') && s.length > 4) {
      return '${s.substring(0, s.length - 3)}y';
    }
    if (s.endsWith('oes') && s.length > 4) {
      return s.substring(0, s.length - 2);
    }
    if (s.endsWith('s') && !s.endsWith('ss') && s.length > 3) {
      return s.substring(0, s.length - 1);
    }
    return s;
  }

  static bool _containsWholeWord(String text, String phrase) {
    final escaped = RegExp.escape(phrase);
    return RegExp('(^|\\s)$escaped(\\s|\$)').hasMatch(text);
  }

  static double _similarity(String a, String b) {
    if (a == b) return 1.0;
    final maxLen = max(a.length, b.length);
    if (maxLen == 0) return 1.0;
    return 1.0 - (_levenshtein(a, b) / maxLen);
  }

  static int _levenshtein(String s, String t) {
    final m = s.length;
    final n = t.length;
    final dp = List.generate(m + 1, (_) => List<int>.filled(n + 1, 0));
    for (var i = 0; i <= m; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= n; j++) {
      dp[0][j] = j;
    }
    for (var i = 1; i <= m; i++) {
      for (var j = 1; j <= n; j++) {
        final cost = s[i - 1] == t[j - 1] ? 0 : 1;
        dp[i][j] = min(
          min(dp[i - 1][j] + 1, dp[i][j - 1] + 1),
          dp[i - 1][j - 1] + cost,
        );
      }
    }
    return dp[m][n];
  }
}

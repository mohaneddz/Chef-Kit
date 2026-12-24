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
    'sweet potato': 'Potato',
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
    'lime': 'Lemon',
    'avocados': 'Avocado',

    // Dairy & Eggs
    'egg': 'Eggs',
    'egg carton': 'Eggs',
    'eggs carton': 'Eggs',
    'boiled eggs': 'Eggs',
    'milk carton': 'Milk',
    'milk jug': 'Milk',
    'skim milk': 'Milk',
    'whole milk': 'Milk',
    'almond milk': 'Milk',
    'latte': 'Milk',
    'lait': 'Milk',
    'cheese': 'Cheddar Cheese',
    'cheddar': 'Cheddar Cheese',
    'cheese block': 'Cheddar Cheese',
    'cheese wheel': 'Cheddar Cheese',
    'sliced cheese': 'Cheddar Cheese',
    'mozzarella': 'Cheddar Cheese',
    'parmesan': 'Cheddar Cheese',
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
    'philadelphia': 'Cream Cheese',

    // Proteins
    'chicken': 'Chicken Breast',
    'raw chicken': 'Chicken Breast',
    'poultry': 'Chicken Breast',
    'beef': 'Ground Beef',
    'minced beef': 'Ground Beef',
    'minced meat': 'Ground Beef',
    'salmon': 'Salmon Fillet',
    'fish fillet': 'Salmon Fillet',
    'turkey breast': 'Escalope',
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
    'balsamic vinegar': 'Vinegar',
    'flour': 'All-Purpose Flour',
    'wheat flour': 'Whole Wheat Flour',
    'spaghetti': 'Pasta',
    'macaroni': 'Pasta',
    'noodles': 'Pasta',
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
        (a, b) => (b['name_en']?.length ?? 0).compareTo(a['name_en']?.length ?? 0),
      );

    for (final item in sortedCatalog) {
      final en = _clean(item['name_en'] ?? '');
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
      if (_containsWholeWord(cleaned, entry.key)) {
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

  /// Normalizes, deduplicates multiple spatial boxes of the same ingredient,
  /// and tags existing inventory items.
  static List<DetectedIngredient> normalizeAndGroup({
    required List<RawIngredientDetection> rawDetections,
    required List<Map<String, String>> catalog,
    required Set<String> existingInventoryKeys,
  }) {
    final Map<String, _GroupAccumulator> grouped = {};
    int seq = 0;

    for (final raw in rawDetections) {
      final cleaned = _clean(raw.label);
      if (cleaned.isEmpty) continue;

      final matched = matchCatalogItem(raw.label, catalog);
      final groupKey = matched != null
          ? 'cat:${matched['key']}'
          : 'raw:${_singularize(cleaned)}';

      final existing = grouped[groupKey];
      if (existing == null) {
        grouped[groupKey] = _GroupAccumulator(
          id: 'det_${seq++}',
          rawLabel: raw.label.trim(),
          matched: matched,
          maxConfidence: raw.confidence.clamp(0.0, 1.0),
          boxes: [if (raw.box != null && raw.box!.isValid) raw.box!],
        );
      } else {
        if (raw.confidence > existing.maxConfidence) {
          existing.maxConfidence = raw.confidence.clamp(0.0, 1.0);
        }
        if (raw.box != null && raw.box!.isValid) {
          existing.boxes.add(raw.box!);
        }
      }
    }

    final normalizedExisting = existingInventoryKeys
        .map((k) => k.toLowerCase().trim())
        .toSet();

    final results = grouped.values.map((acc) {
      final key = acc.matched?['key']?.toLowerCase().trim();
      final alreadyOwned = key != null && normalizedExisting.contains(key);
      final isUncertain =
          acc.maxConfidence < DetectedIngredient.uncertaintyThreshold ||
          acc.matched == null;

      return DetectedIngredient(
        id: acc.id,
        rawLabel: acc.rawLabel,
        matchedIngredient: acc.matched,
        confidence: acc.maxConfidence,
        boxes: List.unmodifiable(acc.boxes),
        // High-confidence, matched, non-duplicate items are pre-selected.
        // Uncertain or duplicate items require explicit user action.
        isSelected: !alreadyOwned && !isUncertain,
        isAlreadyInInventory: alreadyOwned,
      );
    }).toList();

    // Sort: ready-to-add high confidence first, then uncertain, then already-owned.
    results.sort((a, b) {
      int rank(DetectedIngredient d) {
        if (d.isAlreadyInInventory) return 2;
        if (d.isUncertain) return 1;
        return 0;
      }

      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      return b.confidence.compareTo(a.confidence);
    });

    return results;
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

class _GroupAccumulator {
  final String id;
  final String rawLabel;
  final Map<String, String>? matched;
  double maxConfidence;
  final List<NormalizedBoundingBox> boxes;

  _GroupAccumulator({
    required this.id,
    required this.rawLabel,
    required this.matched,
    required this.maxConfidence,
    required this.boxes,
  });
}

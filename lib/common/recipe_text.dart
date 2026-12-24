import 'package:chefkit/domain/models/recipe.dart';
import 'package:chefkit/l10n/app_localizations.dart';

extension LocalizedRecipe on Recipe {
  String titleFor(String languageCode) => switch (languageCode) {
    'ar' when titleAr?.isNotEmpty ?? false => titleAr!,
    'fr' when titleFr?.isNotEmpty ?? false => titleFr!,
    _ => name,
  };

  List<String> tagsFor(String languageCode) => switch (languageCode) {
    'ar' when tagsAr?.isNotEmpty ?? false => tagsAr!,
    'fr' when tagsFr?.isNotEmpty ?? false => tagsFr!,
    _ => tags,
  };

  List<String> instructionsFor(String languageCode) => switch (languageCode) {
    'ar' when instructionsAr?.isNotEmpty ?? false => instructionsAr!,
    'fr' when instructionsFr?.isNotEmpty ?? false => instructionsFr!,
    _ => instructions,
  };

  /// The measured ingredient lines when present, otherwise the plain names.
  List<String> get ingredientLines =>
      ingredients.isNotEmpty ? ingredients : basicIngredients;

  bool matchesQuery(String query) {
    final needle = query.trim().toLowerCase();
    return [
      name,
      ?titleAr,
      ?titleFr,
      ...tags,
      ...?tagsAr,
      ...?tagsFr,
    ].any((text) => text.toLowerCase().contains(needle));
  }
}

/// "45 min" below an hour, "1 h 30 min" above.
String formatDuration(AppLocalizations l10n, int minutes) {
  if (minutes < 60) return l10n.minutes('$minutes');
  final hours = minutes ~/ 60;
  final rest = minutes % 60;
  return rest == 0
      ? l10n.durationHours(hours)
      : l10n.durationHoursMinutes(hours, rest);
}

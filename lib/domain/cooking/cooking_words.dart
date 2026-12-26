import 'package:chefkit/domain/recipe_matcher.dart';

/// Cooking words a beginner may not know: the forms to look for, then their
/// meaning, per language.
const _words = {
  'en': [
    (['simmer'], 'Simmer: cook in liquid that only bubbles gently.'),
    (['saute', 'sauté'], 'Sauté: fry quickly in a little fat, stirring.'),
    (['fold'], 'Fold: mix gently from the bottom up, keeping the air in.'),
    (['whisk'], 'Whisk: beat fast to mix in air.'),
    (['knead'], 'Knead: press and stretch dough until it is smooth.'),
    (['marinate'], 'Marinate: leave food in a sauce so it takes the flavour.'),
    (['dice', 'diced'], 'Dice: cut into small cubes.'),
    (['mince', 'minced'], 'Mince: chop into very small pieces.'),
    (['drain'], 'Drain: pour the liquid off.'),
    (['preheat'], 'Preheat: heat the oven before the food goes in.'),
    (['broil'], 'Broil: cook under strong heat from above.'),
  ],
  'fr': [
    (['mijoter', 'mijotez'], 'Mijoter : cuire à petits bouillons.'),
    (['revenir'], 'Faire revenir : dorer vite dans un peu de matière grasse.'),
    (
      ['pétrir', 'pétrissez'],
      'Pétrir : travailler la pâte jusqu’à ce qu’elle soit lisse.',
    ),
    (['mariner'], 'Mariner : laisser dans une sauce pour parfumer.'),
    (['égoutter', 'égouttez'], 'Égoutter : retirer le liquide.'),
    (
      ['préchauffer', 'préchauffez'],
      'Préchauffer : chauffer le four à l’avance.',
    ),
  ],
  'ar': [
    (
      ['اعجن', 'يعجن', 'العجن'],
      'العجن: الضغط على العجين ومده حتى يصبح ناعمًا.',
    ),
    (['تتبل', 'تبل', 'انقع'], 'التتبيل: ترك الطعام في خليط ليأخذ النكهة.'),
    (['صف', 'صفي'], 'التصفية: التخلص من السائل.'),
    (['قلب', 'حمر'], 'التحمير: القلي السريع في قليل من الدهن حتى يتغير اللون.'),
  ],
};

/// The meanings of the cooking words in [step].
List<String> wordsExplainedIn(String step, String language) => [
  for (final (forms, meaning)
      in _words[language] ?? const <(List<String>, String)>[])
    if (forms.any((form) => lineUsesIngredient(step, form))) meaning,
];

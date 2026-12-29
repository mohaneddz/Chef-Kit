/// The ChefKit website's dish photos and more Algerian dishes, bundled so they show without a connection.
///
/// A photo is shown for a recipe titled as the dish in it. The five Algerian
/// dishes of [_families] also cover titles that only mention them.
String? dishPhotoFor(String recipeName) {
  final title = recipeName.trim().toLowerCase();
  final file = _fileByTitle[title] ?? _familyFile(title);
  return file == null ? null : 'assets/images/dishes/$file';
}

const _titles = <String, List<String>>{
  'avocado_eggs.webp': ['avocado toast'],
  'baghrir.webp': ['baghrir'],
  'basbousa.webp': ['basbousa'],
  'bolognese.webp': ['spaghetti bolognese'],
  'broccoli_pasta.webp': ['broccoli pasta'],
  'carrot_soup.webp': ['carrot soup'],
  'carrots_mchermla.webp': ['carrot cumin salad', 'carrots mchermla'],
  'chakchouka.webp': ['shakshuka', 'chakchouka'],
  'chicken_potato_tray.webp': ['roast chicken and potatoes'],
  'chicken_skewers.webp': ['rosemary ranch chicken kabobs', 'chicken skewers'],
  'cocoa_cake.webp': ['cocoa cake'],
  'egg_fried_rice.webp': ['egg fried rice'],
  'french_toast.webp': ['french toast'],
  'garlic_chicken_rice.webp': ['garlic chicken rice'],
  'hmiss.webp': ['hmiss'],
  'honey_oats.webp': ['honey oats'],
  'kefta_tomato.webp': ['kefta in tomato sauce'],
  'lemon_salmon.webp': ['lemon garlic salmon', 'lemon salmon'],
  'lentil_soup.webp': ['adas lentil stew', 'lentil soup'],
  'loubia.webp': ['loubia'],
  'mac_cheese.webp': ['mac and cheese', "old school mac n' cheese"],
  'merguez_sandwich.webp': ['merguez sandwich'],
  'olive_chicken.webp': ['chicken tagine with olives', 'olive chicken'],
  'pancakes.webp': ['pancakes', "mc donald's pancakes"],
  'pasta_tomato.webp': ['tomato pasta'],
  'pizza.webp': ['margherita pizza'],
  'potato_gratin.webp': ['potato gratin'],
  'potato_omelette.webp': [
    'spanish potato omelet (tortilla a la espanola)',
    'potato omelette',
  ],
  'ratatouille.webp': ['ratatouille', 'end of summer ratatouille'],
  'rice_pudding.webp': ['rice pudding'],
  'shepherds_pie.webp': ["chef john's shepherd's pie", "shepherd's pie"],
  'spinach_rice.webp': ['spinach rice'],
  'stuffed_peppers.webp': ['stuffed peppers'],
  'sweet_chicken.webp': ['sweet chicken'],
  'tuna_pasta.webp': ['tuna pasta'],
  'vegetable_couscous.webp': ['vegetable couscous'],
  'yogurt_cake.webp': ['yogurt cake'],
  'zaalouk.webp': ['zaalouk'],
  'zucchini_fritters.webp': ['zucchini fritters'],
  'chorba_frik.webp': ['chorba frik'],
  'rechta.webp': ['rechta with chicken'],
  'chakhchoukha.webp': ['chakhchoukha'],
  'mtewem.webp': ['mtewem'],
  'dolma.webp': ['dolma'],
  'lham_lahlou.webp': ['lham lahlou'],
  'berkoukes.webp': ['berkoukes'],
  'bourek.webp': ['bourek'],
  'maakouda.webp': ['maakouda'],
  'kesra.webp': ['kesra'],
  'matlouh.webp': ['matlouh'],
  'msemen.webp': ['msemen'],
  'sfenj.webp': ['sfenj'],
  'tamina.webp': ['tamina'],
  'makrout.webp': ['makrout'],
  'mhalbi.webp': ['mhalbi'],
  'zviti.webp': ['zviti'],
  'sardines_chermoula.webp': ['sardines chermoula'],
  'meatballs_olives.webp': ['tagine zitoune meatballs'],
  'mesfouf.webp': ['mesfouf'],
  'cherbet.webp': ['cherbet'],
  'mint_tea.webp': ['mint tea'],
  'date_balls.webp': ['date energy balls'],
};

final _fileByTitle = {
  for (final entry in _titles.entries)
    for (final title in entry.value) title: entry.key,
};

final _families = {
  _word('bastilla|pastilla'): 'bastilla.jpg',
  _word('couscous'): 'couscous.jpg',
  _word('hrira|harira'): 'hrira.jpg',
  _word('roqaq'): 'roqaq.jpg',
  _word('tagine|tajine'): 'tagine.jpg',
};

/// The family photos show the usual dish, not a meatball version of it.
final _meatballs = _word('meatballs?|kefta|kofta');

String? _familyFile(String title) {
  if (_meatballs.hasMatch(title)) return null;
  for (final entry in _families.entries) {
    if (entry.key.hasMatch(title)) return entry.value;
  }
  return null;
}

RegExp _word(String spellings) => RegExp('\\b($spellings)\\b');

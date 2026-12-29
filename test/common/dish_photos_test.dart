import 'dart:convert';
import 'dart:io';

import 'package:chefkit/common/dish_photos.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every bundled recipe that should get a bundled photo, and which one.
const _expected = {
  'Adas Lentil Stew': 'lentil_soup.webp',
  'Avocado Toast': 'avocado_eggs.webp',
  'Baghrir': 'baghrir.webp',
  'Carrot Cumin Salad': 'carrots_mchermla.webp',
  "Chef John's Shepherd's Pie": 'shepherds_pie.webp',
  'Chicken Tagine with Olives': 'olive_chicken.webp',
  'End of Summer Ratatouille': 'ratatouille.webp',
  'Hmiss': 'hmiss.webp',
  'Lamb Couscous': 'couscous.jpg',
  'Lemon Garlic Salmon': 'lemon_salmon.webp',
  'Loubia': 'loubia.webp',
  'Mac and Cheese': 'mac_cheese.webp',
  'Margherita Pizza': 'pizza.webp',
  "Mc Donald's Pancakes": 'pancakes.webp',
  "Old School Mac n' Cheese": 'mac_cheese.webp',
  'Pancakes': 'pancakes.webp',
  'Potato Gratin': 'potato_gratin.webp',
  'Ratatouille': 'ratatouille.webp',
  'Roast Chicken and Potatoes': 'chicken_potato_tray.webp',
  'Rosemary Ranch Chicken Kabobs': 'chicken_skewers.webp',
  'Shakshuka': 'chakchouka.webp',
  'Spanish Potato Omelet (Tortilla a la Espanola)': 'potato_omelette.webp',
  'Chorba Frik': 'chorba_frik.webp',
  'Rechta with Chicken': 'rechta.webp',
  'Chakhchoukha': 'chakhchoukha.webp',
  'Mtewem': 'mtewem.webp',
  'Dolma': 'dolma.webp',
  'Lham Lahlou': 'lham_lahlou.webp',
  'Berkoukes': 'berkoukes.webp',
  'Bourek': 'bourek.webp',
  'Maakouda': 'maakouda.webp',
  'Kesra': 'kesra.webp',
  'Matlouh': 'matlouh.webp',
  'Msemen': 'msemen.webp',
  'Sfenj': 'sfenj.webp',
  'Tamina': 'tamina.webp',
  'Makrout': 'makrout.webp',
  'Mhalbi': 'mhalbi.webp',
  'Zviti': 'zviti.webp',
  'Sardines Chermoula': 'sardines_chermoula.webp',
  'Tagine Zitoune Meatballs': 'meatballs_olives.webp',
  'Mesfouf': 'mesfouf.webp',
  'Date Energy Balls': 'date_balls.webp',
  'Cherbet': 'cherbet.webp',
  'Mint Tea': 'mint_tea.webp',
};

String? _file(String name) => dishPhotoFor(name)?.split('/').last;

void main() {
  test('exactly these bundled recipes get a bundled photo', () {
    final recipes =
        jsonDecode(File('assets/data/recipes.json').readAsStringSync()) as List;
    final matched = {
      for (final recipe in recipes)
        if (_file(recipe['recipe_name'] as String) case final file?)
          recipe['recipe_name'] as String: file,
    };

    expect(matched, _expected);
  });

  test('every bundled photo exists and can be reached by a title', () {
    final files = Directory('assets/images/dishes')
        .listSync()
        .map((entry) => entry.uri.pathSegments.last)
        .where((name) => !name.endsWith('.json'))
        .toSet();
    final titles = {
      for (final file in files)
        file: file.split('.').first.replaceAll('_', ' '),
      'avocado_eggs.webp': 'Avocado Toast',
      'carrots_mchermla.webp': 'Carrots Mchermla',
      'kefta_tomato.webp': 'Kefta in Tomato Sauce',
      'lentil_soup.webp': 'Lentil Soup',
      'mac_cheese.webp': 'Mac and Cheese',
      'pasta_tomato.webp': 'Tomato Pasta',
      'bolognese.webp': 'Spaghetti Bolognese',
      'chicken_potato_tray.webp': 'Roast Chicken and Potatoes',
      'pizza.webp': 'Margherita Pizza',
      'shepherds_pie.webp': "Shepherd's Pie",
      'rechta.webp': 'Rechta With Chicken',
      'meatballs_olives.webp': 'Tagine Zitoune Meatballs',
      'date_balls.webp': 'Date Energy Balls',
    };

    expect(files, hasLength(67));
    for (final MapEntry(key: file, value: title) in titles.entries) {
      expect(_file(title), file, reason: title);
    }
  });

  test('a title that only mentions a photographed dish gets nothing', () {
    for (final name in [
      'Pizza Crust for Bread Machine',
      'Herbed Pizza Crust',
      'Oatmeal Pancakes',
      'Lamb Meatballs Tagine',
      'Salmon Puffs',
      'Lentil Salad',
      'Couscoussier cleaning guide',
    ]) {
      expect(_file(name), isNull, reason: name);
    }
  });

  test('the Algerian dishes still match titles that mention them', () {
    expect(_file('Seafood Bastilla'), 'bastilla.jpg');
    expect(_file('Friday Couscous'), 'couscous.jpg');
    expect(_file('Harira'), 'hrira.jpg');
    expect(_file('Roqaq'), 'roqaq.jpg');
    expect(_file('Lamb Tagine'), 'tagine.jpg');
  });
}

/// The ChefKit website's own photos of five Algerian dishes, bundled so they
/// show without a connection.
String? dishPhotoFor(String recipeName) {
  for (final entry in _dishes.entries) {
    if (entry.key.hasMatch(recipeName)) {
      return 'assets/images/dishes/${entry.value}.jpg';
    }
  }
  return null;
}

final _dishes = {
  _word('bastilla|pastilla'): 'bastilla',
  _word('couscous'): 'couscous',
  _word('hrira|harira'): 'hrira',
  _word('roqaq'): 'roqaq',
  _word('tagine|tajine'): 'tagine',
};

RegExp _word(String spellings) =>
    RegExp('\\b($spellings)\\b', caseSensitive: false);

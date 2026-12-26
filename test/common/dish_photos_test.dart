import 'dart:io';

import 'package:chefkit/common/dish_photos.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each dish name finds a photo that exists', () {
    for (final name in [
      'Seafood Bastilla',
      'Lamb Couscous',
      'Harira',
      'Roqaq',
      'Chicken Tagine with Olives',
    ]) {
      final path = dishPhotoFor(name);
      expect(path, isNotNull, reason: name);
      expect(File(path!).existsSync(), isTrue, reason: path);
    }
  });

  test('other dishes get no bundled photo', () {
    expect(dishPhotoFor('Apple Funnel Cake'), isNull);
    expect(dishPhotoFor('Couscoussier cleaning guide'), isNull);
  });
}

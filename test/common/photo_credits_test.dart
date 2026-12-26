import 'dart:convert';
import 'dart:io';

import 'package:chefkit/common/photo_credits.dart';
import 'package:flutter_test/flutter_test.dart';

/// Photos whose author and licence are not known. Do not add to this list:
/// find the credit for a new photo, or leave it out of the app.
const _unrecorded = {
  'bastilla.jpg',
  'couscous.jpg',
  'hrira.jpg',
  'roqaq.jpg',
  'tagine.jpg',
  'vegetable_couscous.webp',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final photos =
      (jsonDecode(File(creditsAsset).readAsStringSync()) as Map)['photos']
          as Map<String, dynamic>;

  test('every bundled dish photo has a credit entry', () {
    final files = Directory('assets/images/dishes')
        .listSync()
        .map((entry) => entry.uri.pathSegments.last)
        .where((name) => !name.endsWith('.json'))
        .toSet();

    expect(photos.keys.toSet(), files);
    for (final MapEntry(key: file, value: credit) in photos.entries) {
      if (_unrecorded.contains(file)) continue;
      for (final field in ['author', 'licence', 'licenceUrl', 'source']) {
        expect(credit[field], isNotEmpty, reason: '$file has no $field');
      }
    }
  });

  test('the licences page lists each credited author', () async {
    final entry = await photoCredits().single;
    final text = entry.paragraphs.map((p) => p.text).join('\n');

    for (final credit in photos.values) {
      if (credit['author'] case final String author) {
        expect(text, contains(author));
        expect(text, contains(credit['licence'] as String));
      }
    }
  });
}

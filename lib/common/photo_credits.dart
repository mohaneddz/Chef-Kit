import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const creditsAsset = 'assets/images/dishes/credits.json';

/// Adds the dish photo credits to the app's licences page. Most of the photos
/// may only be shared with their author and licence named.
void registerPhotoCredits() => LicenseRegistry.addLicense(photoCredits);

Stream<LicenseEntry> photoCredits() async* {
  final credits =
      jsonDecode(await rootBundle.loadString(creditsAsset))
          as Map<String, dynamic>;
  final photos = (credits['photos'] as Map<String, dynamic>).values
      .cast<Map<String, dynamic>>()
      .where((photo) => photo.containsKey('author'));

  yield LicenseEntryWithLineBreaks(
    ['ChefKit dish photos'],
    [
      credits['changes'],
      for (final photo in photos)
        '${photo['dish']}: "${photo['work']}" by ${photo['author']}, '
            '${photo['licence']} (${photo['licenceUrl']}). ${photo['source']}',
    ].join('\n\n'),
  );
}

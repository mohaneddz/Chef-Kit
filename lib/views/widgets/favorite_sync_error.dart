import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Says that a favourite change was not saved and has been reverted.
void showFavoriteSyncError(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.favoriteSyncFailed),
        behavior: SnackBarBehavior.floating,
      ),
    );
}

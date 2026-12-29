import 'package:chefkit/common/constants.dart';
import 'package:chefkit/common/photo_credits.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Whose pictures the app uses, in plain words, with the licence texts of its
/// code libraries one tap further.
class CreditsPage extends StatelessWidget {
  const CreditsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.credits)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          ListTile(
            leading: const Icon(Icons.brush_outlined),
            title: Text(l10n.creditsDrawings),
            subtitle: Text(l10n.creditsDrawingsBody),
          ),
          ListTile(
            leading: const Icon(Icons.photo_outlined),
            title: Text(l10n.creditsPhotos),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PhotoCreditsPage()),
            ),
          ),
          const Divider(),
          TextButton(
            onPressed: () =>
                showLicensePage(context: context, applicationName: 'ChefKit'),
            child: Text(l10n.openSourceLicences),
          ),
        ],
      ),
    );
  }
}

class PhotoCreditsPage extends StatefulWidget {
  const PhotoCreditsPage({super.key});

  @override
  State<PhotoCreditsPage> createState() => _PhotoCreditsPageState();
}

class _PhotoCreditsPageState extends State<PhotoCreditsPage> {
  final _credits = loadPhotoCredits();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.creditsPhotos)),
      body: FutureBuilder(
        future: _credits,
        builder: (context, snapshot) {
          final photos = snapshot.data;
          if (photos == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            itemCount: photos.length + 1,
            itemBuilder: (context, index) {
              if (index == 0) {
                return ListTile(title: Text(l10n.creditsPhotosNote));
              }
              final photo = photos[index - 1];
              return ListTile(
                title: Text(photo.dish),
                subtitle: SelectableText(
                  '${photo.author}\n${photo.licence}\n${photo.source}',
                  style: TextStyle(fontSize: 12, color: context.mutedText),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

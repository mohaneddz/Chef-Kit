import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Tells the user the content is the bundled copy, with a way to try again.
class OfflineNotice extends StatefulWidget {
  final VoidCallback? onRetry;

  const OfflineNotice({super.key, this.onRetry});

  @override
  State<OfflineNotice> createState() => _OfflineNoticeState();
}

class _OfflineNoticeState extends State<OfflineNotice> {
  bool _closed = false;

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    final onRetry = widget.onRetry;
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: context.brandTint,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off, color: context.brandText),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.offlineRecipesTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    l10n.offlineRecipesMessage,
                    style: const TextStyle(fontSize: 13),
                  ),
                  if (onRetry != null)
                    TextButton(
                      onPressed: onRetry,
                      style: TextButton.styleFrom(
                        foregroundColor: context.brandText,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(64, 48),
                      ),
                      child: Text(l10n.retry),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => setState(() => _closed = true),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
      ),
    );
  }
}

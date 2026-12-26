import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class SectionHeaderWidget extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAllPressed;
  final String? emoji;

  const SectionHeaderWidget({
    super.key,
    required this.title,
    this.emoji,
    this.onSeeAllPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          if (emoji != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: ExcludeSemantics(
                child: Text(emoji!, style: const TextStyle(fontSize: 20)),
              ),
            ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.titleLarge?.color,
                ),
              ),
            ),
          ),
          if (onSeeAllPressed != null)
            TextButton(
              onPressed: onSeeAllPressed,
              style: TextButton.styleFrom(
                foregroundColor: context.brandText,
                minimumSize: const Size(64, 48),
              ),
              child: Text(AppLocalizations.of(context)!.seeAll),
            ),
        ],
      ),
    );
  }
}

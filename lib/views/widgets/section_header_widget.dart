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
      // "See all" drops under the title when large text leaves them no room to
      // share a line, so the title never breaks inside a word.
      child: SizedBox(
        width: double.infinity,
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (emoji != null)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 8),
                    child: ExcludeSemantics(
                      child: Text(emoji!, style: const TextStyle(fontSize: 20)),
                    ),
                  ),
                Flexible(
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
              ],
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
      ),
    );
  }
}

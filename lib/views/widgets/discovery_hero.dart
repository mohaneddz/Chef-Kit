import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:flutter/material.dart';

/// The invitation at the top of discovery, with food floating around it.
class DiscoveryHero extends StatelessWidget {
  final VoidCallback onCook;

  const DiscoveryHero({super.key, required this.onCook});

  static const _food = ['tomato', 'avocado', 'garlic', 'lemon', 'bell_pepper'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDarkTheme;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? const [Color(0xFF3A2326), Color(0xFF33261D)]
              : const [Color(0xFFFFDDE0), Color(0xFFFFE6D2)],
        ),
      ),
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final (index, name) in _food.indexed)
                  Padding(
                    padding: EdgeInsets.only(top: index.isOdd ? 16 : 0),
                    child: Floating(
                      phase: index * 0.23,
                      child: Image.asset(
                        'assets/images/ingredients/$name.webp',
                        width: 52,
                        height: 52,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AccentTitle(l10n.heroTitle, size: 28, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(
            l10n.heroText,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: context.mutedText),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onCook,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(200, 52),
              shape: const StadiumBorder(),
            ),
            icon: const Icon(Icons.local_fire_department),
            label: Text(
              l10n.heroAction,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

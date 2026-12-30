import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/lively.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The invitation at the top of discovery, with food floating around it. Once
/// closed it stays closed; the Cook button in the bar does the same job.
class DiscoveryHero extends StatefulWidget {
  final VoidCallback onCook;

  const DiscoveryHero({super.key, required this.onCook});

  @override
  State<DiscoveryHero> createState() => _DiscoveryHeroState();
}

class _DiscoveryHeroState extends State<DiscoveryHero> {
  static const _closedPreference = 'chefkit_discovery_hero_closed';
  bool _closed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    if (mounted && (preferences.getBool(_closedPreference) ?? false)) {
      setState(() => _closed = true);
    }
  }

  Future<void> _close() async {
    setState(() => _closed = true);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_closedPreference, true);
  }

  static const _food = ['tomato', 'avocado', 'garlic', 'lemon', 'bell_pepper'];

  @override
  Widget build(BuildContext context) {
    if (_closed) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final isDark = context.isDarkTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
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
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: IconButton(
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: _close,
              icon: const Icon(Icons.close),
            ),
          ),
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
            onPressed: widget.onCook,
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

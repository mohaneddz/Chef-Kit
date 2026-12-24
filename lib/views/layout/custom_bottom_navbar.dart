import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Four tabs around the raised "Cook" action. Index 2 opens the cook sheet.
class CustomBottomNavigationBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemTapped;

  const CustomBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onItemTapped,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    Widget item(int index, IconData icon, IconData activeIcon, String label) =>
        Expanded(
          child: _NavItem(
            icon: selectedIndex == index ? activeIcon : icon,
            label: label,
            isSelected: selectedIndex == index,
            onTap: () => onItemTapped(index),
          ),
        );

    return Material(
      color: context.cardSurface,
      elevation: 12,
      shadowColor: const Color(0x551D1617),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              item(0, Icons.explore_outlined, Icons.explore, l10n.navDiscovery),
              item(1, Icons.kitchen_outlined, Icons.kitchen, l10n.navInventory),
              Expanded(
                child: _CookAction(
                  label: l10n.navCook,
                  onTap: () => onItemTapped(2),
                ),
              ),
              item(3, Icons.favorite_border, Icons.favorite, l10n.navFavorite),
              item(4, Icons.person_outline, Icons.person, l10n.navProfile),
            ],
          ),
        ),
      ),
    );
  }
}

/// Labels keep a fixed size cap so five of them still fit at large text sizes.
class _NavLabel extends StatelessWidget {
  final String text;
  final Color color;
  final FontWeight weight;

  const _NavLabel(this.text, {required this.color, required this.weight});

  @override
  Widget build(BuildContext context) {
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          text,
          maxLines: 1,
          style: TextStyle(fontSize: 12, fontWeight: weight, color: color),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? context.brandText : context.mutedText;
    return Semantics(
      button: true,
      selected: isSelected,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? context.brandTint : null,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: color, size: 26),
              ),
              const SizedBox(height: 2),
              _NavLabel(
                label,
                color: color,
                weight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CookAction extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _CookAction({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      child: InkResponse(
        onTap: onTap,
        radius: 44,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.red600, AppColors.orange],
                ),
              ),
              child: const Icon(
                Icons.local_fire_department,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(height: 2),
            _NavLabel(label, color: context.brandText, weight: FontWeight.w700),
          ],
        ),
      ),
    );
  }
}

import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/widgets/profile/user_avatar.dart';
import 'package:flutter/material.dart';

class ChefCardWidget extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final VoidCallback? onTap;
  final bool isOnFire;

  const ChefCardWidget({
    super.key,
    required this.name,
    this.imageUrl,
    this.onTap,
    this.isOnFire = false,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: isOnFire
          ? '$name, ${AppLocalizations.of(context)!.filterTrending}'
          : name,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Stack(
              alignment: AlignmentDirectional.bottomEnd,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      width: 2,
                      color: isOnFire ? AppColors.red600 : Colors.transparent,
                    ),
                  ),
                  child: UserAvatar(url: imageUrl, radius: 34),
                ),
                if (isOnFire)
                  const CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.brandDeep,
                    child: Icon(
                      Icons.local_fire_department,
                      size: 15,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).textTheme.titleLarge?.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

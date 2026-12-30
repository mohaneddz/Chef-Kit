import 'package:chefkit/domain/models/chef.dart';
import 'package:chefkit/views/screens/profile/chef_profile_public_page.dart';
import 'package:chefkit/views/widgets/profile/chef_card_widget.dart';
import 'package:flutter/material.dart';

/// Chefs side by side. Tapping one opens their profile.
class ChefRow extends StatelessWidget {
  final List<Chef> chefs;

  const ChefRow({super.key, required this.chefs});

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        for (final chef in chefs)
          SizedBox(
            width: 84,
            child: ChefCardWidget(
              name: chef.name,
              imageUrl: chef.imageUrl,
              isOnFire: chef.isOnFire,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChefProfilePublicPage(chefId: chef.id),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chefkit/blocs/notifications/notifications_bloc.dart';
import 'package:chefkit/blocs/notifications/notifications_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/notifications_page.dart';
import 'package:chefkit/views/widgets/header_backdrop.dart';
import 'package:chefkit/views/widgets/lively.dart';

class TopNavBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String subtitle;
  final bool centerTitle;
  final List<Widget>? additionalActions;
  final HeaderArt art;

  const TopNavBar({
    Key? key,
    required this.title,
    required this.subtitle,
    this.centerTitle = false,
    this.additionalActions,
    required this.art,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      backgroundColor: theme.appBarTheme.backgroundColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      flexibleSpace: const HeaderBackdrop(),
      toolbarHeight: preferredSize.height,
      title: Padding(
        padding: const EdgeInsets.only(top: 10),
        child: HeaderTitle(
          art: art,
          child: Column(
            crossAxisAlignment: centerTitle
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start,
            children: [
              FittedBox(fit: BoxFit.scaleDown, child: AccentTitle(title)),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: theme.textTheme.bodySmall?.color,
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  fontFamily: 'Outfit',
                ),
              ),
            ],
          ),
        ),
      ),
      centerTitle: centerTitle,
      actions: [
        ...(additionalActions ?? []),
        BlocBuilder<NotificationsBloc, NotificationsState>(
          builder: (context, state) => IconButton(
            tooltip: AppLocalizations.of(context)!.notificationsTitle,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsPage()),
            ),
            icon: Badge(
              isLabelVisible:
                  state is NotificationsLoaded && state.unreadCount > 0,
              smallSize: 10,
              backgroundColor: AppColors.red600,
              child: const Icon(Icons.notifications_outlined),
            ),
          ),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(80);
}

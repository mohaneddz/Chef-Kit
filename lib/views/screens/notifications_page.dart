import 'package:chefkit/blocs/auth/auth_cubit.dart';
import 'package:chefkit/blocs/notifications/notifications_bloc.dart';
import 'package:chefkit/blocs/notifications/notifications_event.dart';
import 'package:chefkit/blocs/notifications/notifications_state.dart';
import 'package:chefkit/common/constants.dart';
import 'package:chefkit/l10n/app_localizations.dart';
import 'package:chefkit/views/screens/authentication/singup_page.dart';
import 'package:chefkit/views/widgets/state_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    if (context.read<AuthCubit>().state.userId != null) _load();
  }

  void _load() =>
      context.read<NotificationsBloc>().add(const LoadNotifications());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isGuest = context.watch<AuthCubit>().state.userId == null;
    final state = context.watch<NotificationsBloc>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notificationsTitle),
        centerTitle: true,
        actions: [
          if (!isGuest && state is NotificationsLoaded && state.unreadCount > 0)
            IconButton(
              icon: const Icon(Icons.done_all),
              tooltip: l10n.markAllRead,
              onPressed: () => context.read<NotificationsBloc>().add(
                const MarkAllNotificationsAsRead(),
              ),
            ),
        ],
      ),
      body: isGuest
          ? StateMessage(
              icon: Icons.notifications_off_outlined,
              title: l10n.loginRequiredNotifications,
              actionLabel: l10n.signUp,
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SingupPage()),
              ),
            )
          : switch (state) {
              NotificationsError() => StateMessage(
                icon: Icons.wifi_off,
                title: l10n.connectionIssue,
                message: l10n.connectionIssueMessage,
                actionLabel: l10n.retry,
                onAction: _load,
              ),
              NotificationsLoaded(notifications: final items)
                  when items.isEmpty =>
                StateMessage(
                  icon: Icons.notifications_none,
                  title: l10n.noNotifications,
                  message: l10n.notificationsEmptyMessage,
                ),
              NotificationsLoaded(notifications: final items) =>
                ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (_, index) => _NotificationCard(items[index]),
                ),
              _ => const Center(child: CircularProgressIndicator()),
            },
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final Map<String, dynamic> notification;

  const _NotificationCard(this.notification);

  static String _timeAgo(AppLocalizations l10n, String? timestamp) {
    final date = DateTime.tryParse(timestamp ?? '');
    if (date == null) return '';
    final age = DateTime.now().difference(date);
    if (age.inMinutes < 1) return l10n.timeJustNow;
    if (age.inHours < 1) return l10n.timeMinAgo(age.inMinutes);
    if (age.inHours == 1) return l10n.timeHourAgo(1);
    if (age.inDays < 1) return l10n.timeHoursAgo(age.inHours);
    if (age.inDays == 1) return l10n.timeDayAgo(1);
    return l10n.timeDaysAgo(age.inDays);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isRead = notification['notification_is_read'] as bool? ?? false;
    final icon = switch (notification['notification_type']) {
      'follow' => Icons.person_add,
      'like' => Icons.favorite,
      'new_recipe' => Icons.restaurant_menu,
      'chef_trending' => Icons.whatshot,
      _ => Icons.notifications,
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: isRead ? Theme.of(context).dividerColor : context.brandText,
      ),
    );

    return MergeSemantics(
      child: ListTile(
        shape: shape,
        tileColor: isRead ? context.cardSurface : context.brandTint,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        onTap: isRead
            ? null
            : () => context.read<NotificationsBloc>().add(
                MarkNotificationAsRead(
                  notification['notification_id'] as String,
                ),
              ),
        leading: Icon(
          icon,
          color: isRead ? context.mutedText : context.brandText,
        ),
        title: Text(
          notification['notification_title'] as String? ??
              l10n.notificationsTitle,
          style: TextStyle(
            fontSize: 15,
            fontWeight: isRead ? FontWeight.w500 : FontWeight.w700,
            color: Theme.of(context).textTheme.titleLarge?.color,
          ),
        ),
        subtitle: Text(
          [
            notification['notification_message'] as String? ?? '',
            _timeAgo(l10n, notification['notification_created_at'] as String?),
          ].where((line) => line.isNotEmpty).join('\n'),
          style: TextStyle(fontSize: 13, color: context.mutedText),
        ),
        trailing: isRead
            ? null
            : Icon(
                Icons.circle,
                size: 10,
                color: context.brandText,
                semanticLabel: l10n.unreadNotification,
              ),
      ),
    );
  }
}

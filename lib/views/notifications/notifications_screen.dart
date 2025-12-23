import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../models/notification.dart';
import '../../services/locator.dart';
import '../../services/notification_service.dart';
import '../../view_models/auth_vm.dart';
import '../widgets/loader.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authVM = Provider.of<AuthViewModel>(context, listen: false);
    final notificationService = locator<NotificationService>();
    final currentUserId = authVM.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: StreamBuilder<List<AppNotification>>(
        stream: notificationService.getUserNotifications(currentUserId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: Loader());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('You have no notifications.'));
          }

          final notifications = snapshot.data!;

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notification = notifications[index];
              return NotificationTile(
                notification: notification,
                onTap: () {
                  if (!notification.isRead) {
                    notificationService.markAsRead(notification.id);
                  }

                  _handleNotificationTap(context, notification);
                },
              );
            },
          );
        },
      ),
    );
  }

  void _handleNotificationTap(BuildContext context, AppNotification notification) {
    switch (notification.type) {
      case 'message':
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Navigating to Chat... (Not fully implemented)')));
        break;
      case 'appointment_request':
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Navigating to Appointments... (Not fully implemented)')));
        break;
      default:

        break;
    }
  }
}

class NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const NotificationTile({super.key, required this.notification, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tileColor = notification.isRead
        ? theme.colorScheme.surface
        : theme.colorScheme.primary.withOpacity(0.1);

    final iconData = _getIconForType(notification.type);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      color: tileColor,
      child: ListTile(
        leading: Icon(iconData, color: theme.colorScheme.primary),
        title: Text(notification.title, style: TextStyle(fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold)),
        subtitle: Text(
          notification.body,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          timeago.format(notification.createdAt.toDate()),
          style: theme.textTheme.bodySmall,
        ),
        onTap: onTap,
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'message':
        return Icons.message_rounded;
      case 'appointment_request':
        return Icons.event_note_rounded;
      case 'status_update':
        return Icons.update_rounded;
      default:
        return Icons.notifications_active;
    }
  }
}
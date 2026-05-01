import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/notification.dart';
import '../../../core/widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          TextButton(
            onPressed: () {
              ref.read(notificationsProvider.notifier).state =
                  notifications.map((n) => n.markAsRead()).toList();
            },
            child: const Text('Đọc tất cả'),
          ),
        ],
      ),
      body: notifications.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.notifications_off_outlined,
              title: 'Chưa có thông báo',
            )
          : ListView.builder(
              itemCount: notifications.length,
              itemBuilder: (context, index) {
                final notif = notifications[index];
                return _NotificationTile(
                  notification: notif,
                  onTap: () {
                    // Mark as read
                    final updated = [...notifications];
                    updated[index] = notif.markAsRead();
                    ref.read(notificationsProvider.notifier).state = updated;
                  },
                );
              },
            ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification notification;
  final VoidCallback onTap;

  const _NotificationTile({
    required this.notification,
    required this.onTap,
  });

  IconData _typeIcon() {
    return switch (notification.type) {
      NotificationType.friendFailedTask => Icons.cancel,
      NotificationType.reactionReceived => Icons.thumb_up,
      NotificationType.commentReceived => Icons.comment,
      NotificationType.friendRequestReceived => Icons.person_add,
      NotificationType.friendRequestAccepted => Icons.people,
      NotificationType.taskReminder => Icons.alarm,
      NotificationType.taskAtRisk => Icons.warning,
      NotificationType.streakMilestone => Icons.local_fire_department,
      NotificationType.streakBroken => Icons.heart_broken,
      NotificationType.streakReviveAvailable => Icons.refresh,
      NotificationType.weeklyRecap => Icons.assessment,
    };
  }

  Color _typeColor(BuildContext context) {
    return switch (notification.type) {
      NotificationType.friendFailedTask => Theme.of(context).colorScheme.error,
      NotificationType.reactionReceived => Colors.blue,
      NotificationType.commentReceived => Colors.teal,
      NotificationType.friendRequestReceived => Colors.purple,
      NotificationType.friendRequestAccepted => Colors.green,
      NotificationType.taskReminder => Colors.orange,
      NotificationType.taskAtRisk => Colors.red,
      NotificationType.streakMilestone => const Color(0xFFFF6B6B),
      NotificationType.streakBroken => Colors.red,
      NotificationType.streakReviveAvailable => Colors.amber,
      NotificationType.weeklyRecap => Colors.indigo,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ListTile(
      onTap: onTap,
      tileColor: notification.isRead
          ? null
          : colorScheme.primaryContainer.withValues(alpha: 0.2),
      leading: CircleAvatar(
        backgroundColor: _typeColor(context).withValues(alpha: 0.15),
        child: Icon(_typeIcon(), color: _typeColor(context), size: 20),
      ),
      title: Text(
        notification.title,
        style: TextStyle(
          fontWeight: notification.isRead ? FontWeight.normal : FontWeight.w600,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            notification.body,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            _timeAgo(notification.createdAt),
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      isThreeLine: true,
    );
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return DateFormat('dd/MM/yyyy').format(dateTime);
  }
}

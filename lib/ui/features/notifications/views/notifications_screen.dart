import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/notification.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                NeoIconButton(
                  size: 44,
                  onTap: () => Navigator.of(context).pop(),
                  child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('Thông báo',
                      style: AppTheme.heading(fontSize: 24)),
                ),
                NeoButton(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 8),
                  color: AppColors.secondary,
                  onTap: () {
                    ref.read(notificationsProvider.notifier).state =
                        notifications
                            .map((n) => n.markAsRead())
                            .toList();
                  },
                  child: Text('Đọc tất cả',
                      style: AppTheme.body(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryForeground)),
                ),
              ],
            ),
          ),
          Expanded(
            child: notifications.isEmpty
                ? EmptyStateWidget(
                    icon: PhosphorIcons.bellSlash(),
                    title: 'Chưa có thông báo',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final notif = notifications[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _NotificationTile(
                          notification: notif,
                          onTap: () {
                            final updated = [...notifications];
                            updated[index] = notif.markAsRead();
                            ref
                                .read(notificationsProvider.notifier)
                                .state = updated;
                            switch (notif.type) {
                              case NotificationType.friendRequestReceived:
                              case NotificationType.friendRequestAccepted:
                                context.push('/friends/requests');
                              case NotificationType.streakMilestone:
                              case NotificationType.streakBroken:
                              case NotificationType.streakReviveAvailable:
                                context.push('/streak');
                              default:
                                break;
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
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

  PhosphorIconData _typeIcon() {
    return switch (notification.type) {
      NotificationType.friendFailedTask => PhosphorIcons.xCircle(PhosphorIconsStyle.bold),
      NotificationType.reactionReceived => PhosphorIcons.thumbsUp(),
      NotificationType.commentReceived => PhosphorIcons.chatCircle(),
      NotificationType.friendRequestReceived => PhosphorIcons.envelope(),
      NotificationType.friendRequestAccepted => PhosphorIcons.handshake(),
      NotificationType.taskReminder => PhosphorIcons.alarm(),
      NotificationType.taskAtRisk => PhosphorIcons.warning(),
      NotificationType.streakMilestone => PhosphorIcons.flame(),
      NotificationType.streakBroken => PhosphorIcons.heartBreak(),
      NotificationType.streakReviveAvailable => PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold),
      NotificationType.weeklyRecap => PhosphorIcons.chartBar(),
    };
  }

  Color _typeColor() {
    return switch (notification.type) {
      NotificationType.friendFailedTask => AppColors.destructive,
      NotificationType.reactionReceived => Colors.blue,
      NotificationType.commentReceived => Colors.teal,
      NotificationType.friendRequestReceived => Colors.purple,
      NotificationType.friendRequestAccepted => AppColors.primary,
      NotificationType.taskReminder => Colors.orange,
      NotificationType.taskAtRisk => AppColors.destructive,
      NotificationType.streakMilestone => AppColors.accent,
      NotificationType.streakBroken => AppColors.destructive,
      NotificationType.streakReviveAvailable => AppColors.secondary,
      NotificationType.weeklyRecap => Colors.indigo,
    };
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        padding: const EdgeInsets.all(14),
        shadow: notification.isRead ? const [] : AppShadows.small(),
        color: notification.isRead
            ? AppColors.card
            : AppColors.primary.withValues(alpha: 0.08),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: _typeColor().withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(AppRadius.small),
                border: Border.all(color: AppColors.border, width: 3),
              ),
              child: Center(
                child: PhosphorIcon(_typeIcon(), size: 24, color: _typeColor()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    notification.title,
                    style: AppTheme.body(
                      fontWeight: notification.isRead
                          ? FontWeight.w600
                          : FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    notification.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTheme.body(
                        fontSize: 14,
                        color: AppColors.mutedForeground),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _timeAgo(notification.createdAt),
                    style: AppTheme.body(
                        fontSize: 12,
                        color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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

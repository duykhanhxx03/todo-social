enum NotificationType {
  friendRequestReceived,
  friendRequestAccepted,
  taskReminder,
  taskAtRisk,
  friendFailedTask,
  reactionReceived,
  commentReceived,
  streakMilestone,
  streakBroken,
  streakReviveAvailable,
  weeklyRecap,
}

class AppNotification {
  final String id;
  final String recipientUserId;
  final NotificationType type;
  final String title;
  final String body;
  final String? entityType;
  final String? entityId;
  final bool isRead;
  final DateTime createdAt;

  // Populated
  final String? actorDisplayName;
  final String? actorAvatarUrl;

  const AppNotification({
    required this.id,
    required this.recipientUserId,
    required this.type,
    required this.title,
    required this.body,
    this.entityType,
    this.entityId,
    this.isRead = false,
    required this.createdAt,
    this.actorDisplayName,
    this.actorAvatarUrl,
  });

  AppNotification markAsRead() {
    return AppNotification(
      id: id,
      recipientUserId: recipientUserId,
      type: type,
      title: title,
      body: body,
      entityType: entityType,
      entityId: entityId,
      isRead: true,
      createdAt: createdAt,
      actorDisplayName: actorDisplayName,
      actorAvatarUrl: actorAvatarUrl,
    );
  }
}

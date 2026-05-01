enum EventType { failed, lateCompleted, streakMilestone, successShared }

enum ReactionCode { support, empathy, watching }

class AccountabilityEvent {
  final String id;
  final String ownerId;
  final String? occurrenceId;
  final EventType eventType;
  final String titleSnapshot;
  final String? aliasSnapshot;
  final DateTime dueAtSnapshot;
  final DateTime? failedAtSnapshot;
  final String visibilitySnapshot;
  final List<String> audienceSnapshot;
  final String reactionModeSnapshot;
  final int streakBefore;
  final int streakAfter;
  final bool streakRevived;
  final bool lateCompleted;
  final Map<ReactionCode, int> reactionSummary;
  final int commentCount;
  final DateTime createdAt;

  // Populated
  final String? ownerDisplayName;
  final String? ownerUsername;
  final String? ownerAvatarUrl;

  const AccountabilityEvent({
    required this.id,
    required this.ownerId,
    this.occurrenceId,
    required this.eventType,
    required this.titleSnapshot,
    this.aliasSnapshot,
    required this.dueAtSnapshot,
    this.failedAtSnapshot,
    this.visibilitySnapshot = 'SELECTED_FRIENDS',
    this.audienceSnapshot = const [],
    this.reactionModeSnapshot = 'supportive',
    this.streakBefore = 0,
    this.streakAfter = 0,
    this.streakRevived = false,
    this.lateCompleted = false,
    this.reactionSummary = const {},
    this.commentCount = 0,
    required this.createdAt,
    this.ownerDisplayName,
    this.ownerUsername,
    this.ownerAvatarUrl,
  });
}

class EventReaction {
  final String id;
  final String eventId;
  final String userId;
  final ReactionCode reactionCode;
  final String source; // PUSH_ACTION or IN_APP
  final DateTime createdAt;

  // Populated
  final String? userDisplayName;
  final String? userAvatarUrl;

  const EventReaction({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.reactionCode,
    this.source = 'IN_APP',
    required this.createdAt,
    this.userDisplayName,
    this.userAvatarUrl,
  });
}

class EventComment {
  final String id;
  final String eventId;
  final String userId;
  final String content;
  final String status;
  final DateTime createdAt;

  // Populated
  final String? userDisplayName;
  final String? userAvatarUrl;

  const EventComment({
    required this.id,
    required this.eventId,
    required this.userId,
    required this.content,
    this.status = 'active',
    required this.createdAt,
    this.userDisplayName,
    this.userAvatarUrl,
  });
}

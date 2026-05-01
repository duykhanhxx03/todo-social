enum FriendRequestStatus { pending, accepted, declined, cancelled }

class FriendRequest {
  final String id;
  final String senderId;
  final String receiverId;
  final FriendRequestStatus status;
  final DateTime createdAt;
  final DateTime? respondedAt;

  // Populated fields for display
  final String? senderDisplayName;
  final String? senderUsername;
  final String? senderAvatarUrl;
  final String? receiverDisplayName;
  final String? receiverUsername;
  final String? receiverAvatarUrl;

  const FriendRequest({
    required this.id,
    required this.senderId,
    required this.receiverId,
    this.status = FriendRequestStatus.pending,
    required this.createdAt,
    this.respondedAt,
    this.senderDisplayName,
    this.senderUsername,
    this.senderAvatarUrl,
    this.receiverDisplayName,
    this.receiverUsername,
    this.receiverAvatarUrl,
  });
}

class Friendship {
  final String id;
  final String userAId;
  final String userBId;
  final DateTime createdAt;

  // Populated
  final String? friendDisplayName;
  final String? friendUsername;
  final String? friendAvatarUrl;

  const Friendship({
    required this.id,
    required this.userAId,
    required this.userBId,
    required this.createdAt,
    this.friendDisplayName,
    this.friendUsername,
    this.friendAvatarUrl,
  });
}

enum RelationshipStatus {
  none,
  requestSent,
  requestReceived,
  friends,
  blocked,
  muted,
}

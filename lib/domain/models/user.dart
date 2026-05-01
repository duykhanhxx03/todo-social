class User {
  final String id;
  final String email;
  final bool emailVerified;
  final String status;
  final String timezone;
  final String language;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    this.emailVerified = false,
    this.status = 'active',
    this.timezone = 'UTC',
    this.language = 'vi',
    required this.createdAt,
  });

  User copyWith({
    String? email,
    bool? emailVerified,
    String? status,
    String? timezone,
    String? language,
  }) {
    return User(
      id: id,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      status: status ?? this.status,
      timezone: timezone ?? this.timezone,
      language: language ?? this.language,
      createdAt: createdAt,
    );
  }
}

class UserProfile {
  final String userId;
  final String username;
  final String displayName;
  final String? avatarUrl;
  final String? bio;
  final bool discoverByEmail;
  final bool discoverByUsername;
  final ReactionMode reactionMode;
  final VisibilityMode defaultFailureVisibility;
  final TimeOfDay? quietHoursStart;
  final TimeOfDay? quietHoursEnd;
  final bool sensitiveNotificationDefault;

  const UserProfile({
    required this.userId,
    required this.username,
    required this.displayName,
    this.avatarUrl,
    this.bio,
    this.discoverByEmail = false,
    this.discoverByUsername = true,
    this.reactionMode = ReactionMode.supportive,
    this.defaultFailureVisibility = VisibilityMode.selectedFriends,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.sensitiveNotificationDefault = false,
  });

  UserProfile copyWith({
    String? username,
    String? displayName,
    String? avatarUrl,
    String? bio,
    bool? discoverByEmail,
    bool? discoverByUsername,
    ReactionMode? reactionMode,
    VisibilityMode? defaultFailureVisibility,
    TimeOfDay? quietHoursStart,
    TimeOfDay? quietHoursEnd,
    bool? sensitiveNotificationDefault,
  }) {
    return UserProfile(
      userId: userId,
      username: username ?? this.username,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      discoverByEmail: discoverByEmail ?? this.discoverByEmail,
      discoverByUsername: discoverByUsername ?? this.discoverByUsername,
      reactionMode: reactionMode ?? this.reactionMode,
      defaultFailureVisibility:
          defaultFailureVisibility ?? this.defaultFailureVisibility,
      quietHoursStart: quietHoursStart ?? this.quietHoursStart,
      quietHoursEnd: quietHoursEnd ?? this.quietHoursEnd,
      sensitiveNotificationDefault:
          sensitiveNotificationDefault ?? this.sensitiveNotificationDefault,
    );
  }
}

class TimeOfDay {
  final int hour;
  final int minute;

  const TimeOfDay({required this.hour, required this.minute});
}

enum ReactionMode { supportive, playful }

enum VisibilityMode { private_, selectedFriends, allFriends }

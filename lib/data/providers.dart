import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user.dart';
import '../../domain/models/task.dart';
import '../../domain/models/event.dart';
import '../../domain/models/friend.dart';
import '../../domain/models/streak.dart';
import '../../domain/models/notification.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ============ Auth State ============

class AuthState {
  final User? currentUser;
  final UserProfile? currentProfile;
  final bool isLoading;
  final String? error;
  final bool isOnboarded;

  const AuthState({
    this.currentUser,
    this.currentProfile,
    this.isLoading = false,
    this.error,
    this.isOnboarded = false,
  });

  bool get isLoggedIn => currentUser != null;

  AuthState copyWith({
    User? currentUser,
    UserProfile? currentProfile,
    bool? isLoading,
    String? error,
    bool? isOnboarded,
  }) {
    return AuthState(
      currentUser: currentUser ?? this.currentUser,
      currentProfile: currentProfile ?? this.currentProfile,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isOnboarded: isOnboarded ?? this.isOnboarded,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty) {
      state = state.copyWith(isLoading: false, error: 'Vui lòng nhập đầy đủ thông tin');
      return false;
    }

    final user = User(
      id: _uuid.v4(),
      email: email,
      emailVerified: true,
      createdAt: DateTime.now(),
    );
    final profile = UserProfile(
      userId: user.id,
      username: email.split('@').first,
      displayName: email.split('@').first,
    );
    state = state.copyWith(
      currentUser: user,
      currentProfile: profile,
      isLoading: false,
      isOnboarded: true,
    );
    return true;
  }

  Future<bool> register(String email, String password, String displayName, String username) async {
    state = state.copyWith(isLoading: true, error: null);
    await Future.delayed(const Duration(seconds: 1));

    if (email.isEmpty || password.isEmpty || displayName.isEmpty || username.isEmpty) {
      state = state.copyWith(isLoading: false, error: 'Vui lòng nhập đầy đủ thông tin');
      return false;
    }
    if (password.length < 8) {
      state = state.copyWith(isLoading: false, error: 'Mật khẩu tối thiểu 8 ký tự');
      return false;
    }

    final user = User(
      id: _uuid.v4(),
      email: email,
      emailVerified: false,
      createdAt: DateTime.now(),
    );
    final profile = UserProfile(
      userId: user.id,
      username: username,
      displayName: displayName,
    );
    state = state.copyWith(
      currentUser: user,
      currentProfile: profile,
      isLoading: false,
      isOnboarded: false,
    );
    return true;
  }

  void completeOnboarding() {
    state = state.copyWith(isOnboarded: true);
  }

  void logout() {
    state = const AuthState();
  }

  void updateProfile(UserProfile profile) {
    state = state.copyWith(currentProfile: profile);
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// ============ Tasks State ============

class TasksNotifier extends StateNotifier<List<TaskTemplate>> {
  TasksNotifier() : super(_mockTasks);

  void addTask(TaskTemplate task) {
    state = [...state, task];
  }

  void updateTask(TaskTemplate task) {
    state = state.map((t) => t.id == task.id ? task : t).toList();
  }

  void deleteTask(String taskId) {
    state = state.where((t) => t.id != taskId).toList();
  }
}

final tasksProvider = StateNotifierProvider<TasksNotifier, List<TaskTemplate>>((ref) {
  return TasksNotifier();
});

// ============ Occurrences ============

class OccurrencesNotifier extends StateNotifier<List<TaskOccurrence>> {
  OccurrencesNotifier() : super(_mockOccurrences);

  void completeOccurrence(String occurrenceId) {
    state = state.map((o) {
      if (o.id == occurrenceId) {
        final now = DateTime.now();
        if (o.status == OccurrenceStatus.failed) {
          return o.copyWith(
            status: OccurrenceStatus.completedLate,
            lateCompletedAt: now,
          );
        }
        return o.copyWith(
          status: OccurrenceStatus.completedOnTime,
          completedAt: now,
        );
      }
      return o;
    }).toList();
  }

  void addOccurrence(TaskOccurrence occurrence) {
    state = [...state, occurrence];
  }
}

final occurrencesProvider =
    StateNotifierProvider<OccurrencesNotifier, List<TaskOccurrence>>((ref) {
  return OccurrencesNotifier();
});

// ============ Feed Events ============

final feedEventsProvider = StateProvider<List<AccountabilityEvent>>((ref) {
  return _mockEvents;
});

// ============ Friends ============

final friendsProvider = StateProvider<List<Friendship>>((ref) {
  return _mockFriends;
});

final friendRequestsProvider = StateProvider<List<FriendRequest>>((ref) {
  return _mockFriendRequests;
});

// ============ Streak ============

final streakProvider = StateProvider<StreakInfo>((ref) {
  return const StreakInfo(
    currentStreak: 7,
    todayStatus: StreakDayStatus.pending,
    longestStreak: 14,
    history: [],
  );
});

// ============ Notifications ============

final notificationsProvider = StateProvider<List<AppNotification>>((ref) {
  return _mockNotifications;
});

// ============ Mock Data ============

final _mockTasks = [
  TaskTemplate(
    id: '1',
    ownerId: 'me',
    title: 'Gym 6AM',
    description: 'Cardio 30 phút + Strength 30 phút',
    category: 'health',
    type: TaskType.recurringDaily,
    recurrenceRule: 'FREQ=DAILY',
    dueAt: DateTime.now().copyWith(hour: 6, minute: 0),
    gracePeriodMinutes: 10,
    accountabilityEnabled: true,
    visibilityMode: VisibilityMode.selectedFriends,
    audienceUserIds: ['u2', 'u3'],
    countTowardStreak: true,
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    updatedAt: DateTime.now(),
  ),
  TaskTemplate(
    id: '2',
    ownerId: 'me',
    title: 'Đọc sách 30 phút',
    description: 'Đọc ít nhất 20 trang',
    category: 'learning',
    type: TaskType.recurringDaily,
    dueAt: DateTime.now().copyWith(hour: 22, minute: 0),
    gracePeriodMinutes: 15,
    accountabilityEnabled: true,
    countTowardStreak: true,
    createdAt: DateTime.now().subtract(const Duration(days: 14)),
    updatedAt: DateTime.now(),
  ),
  TaskTemplate(
    id: '3',
    ownerId: 'me',
    title: 'Nộp báo cáo tuần',
    category: 'work',
    type: TaskType.recurringWeekly,
    dueAt: DateTime.now().copyWith(hour: 17, minute: 0),
    accountabilityEnabled: false,
    sensitiveFlag: true,
    socialAlias: 'Deadline công việc',
    createdAt: DateTime.now().subtract(const Duration(days: 7)),
    updatedAt: DateTime.now(),
  ),
  TaskTemplate(
    id: '4',
    ownerId: 'me',
    title: 'Uống 2L nước',
    category: 'health',
    type: TaskType.recurringDaily,
    dueAt: DateTime.now().copyWith(hour: 20, minute: 0),
    accountabilityEnabled: false,
    countTowardStreak: false,
    createdAt: DateTime.now().subtract(const Duration(days: 5)),
    updatedAt: DateTime.now(),
  ),
];

final _mockOccurrences = [
  TaskOccurrence(
    id: 'occ1',
    taskTemplateId: '1',
    ownerId: 'me',
    scheduledForDate: DateTime.now(),
    dueAt: DateTime.now().copyWith(hour: 6, minute: 0),
    status: OccurrenceStatus.completedOnTime,
    completedAt: DateTime.now().copyWith(hour: 5, minute: 50),
    taskTitle: 'Gym 6AM',
    taskCategory: 'health',
  ),
  TaskOccurrence(
    id: 'occ2',
    taskTemplateId: '2',
    ownerId: 'me',
    scheduledForDate: DateTime.now(),
    dueAt: DateTime.now().copyWith(hour: 22, minute: 0),
    status: OccurrenceStatus.active,
    taskTitle: 'Đọc sách 30 phút',
    taskCategory: 'learning',
  ),
  TaskOccurrence(
    id: 'occ3',
    taskTemplateId: '4',
    ownerId: 'me',
    scheduledForDate: DateTime.now(),
    dueAt: DateTime.now().copyWith(hour: 20, minute: 0),
    status: OccurrenceStatus.active,
    taskTitle: 'Uống 2L nước',
    taskCategory: 'health',
  ),
  TaskOccurrence(
    id: 'occ4',
    taskTemplateId: '1',
    ownerId: 'me',
    scheduledForDate: DateTime.now().subtract(const Duration(days: 1)),
    dueAt: DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 6, minute: 0),
    status: OccurrenceStatus.failed,
    failedAt: DateTime.now().subtract(const Duration(days: 1)).copyWith(hour: 6, minute: 10),
    taskTitle: 'Gym 6AM',
    taskCategory: 'health',
  ),
];

final _mockEvents = [
  AccountabilityEvent(
    id: 'evt1',
    ownerId: 'u2',
    eventType: EventType.failed,
    titleSnapshot: 'Gym 6AM',
    dueAtSnapshot: DateTime.now().subtract(const Duration(hours: 3)),
    failedAtSnapshot: DateTime.now().subtract(const Duration(hours: 3)),
    streakBefore: 5,
    streakAfter: 0,
    reactionSummary: {ReactionCode.support: 2, ReactionCode.watching: 1},
    commentCount: 3,
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    ownerDisplayName: 'Minh Trần',
    ownerUsername: 'minhtran',
    ownerAvatarUrl: null,
  ),
  AccountabilityEvent(
    id: 'evt2',
    ownerId: 'u3',
    eventType: EventType.failed,
    titleSnapshot: 'Chạy bộ 5km',
    dueAtSnapshot: DateTime.now().subtract(const Duration(hours: 5)),
    failedAtSnapshot: DateTime.now().subtract(const Duration(hours: 5)),
    streakBefore: 12,
    streakAfter: 0,
    streakRevived: true,
    reactionSummary: {ReactionCode.support: 4, ReactionCode.empathy: 2},
    commentCount: 5,
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ownerDisplayName: 'Hương Lê',
    ownerUsername: 'huongle',
    ownerAvatarUrl: null,
  ),
  AccountabilityEvent(
    id: 'evt3',
    ownerId: 'me',
    eventType: EventType.failed,
    titleSnapshot: 'Gym 6AM',
    dueAtSnapshot: DateTime.now().subtract(const Duration(days: 1)),
    failedAtSnapshot: DateTime.now().subtract(const Duration(days: 1)),
    streakBefore: 7,
    streakAfter: 0,
    lateCompleted: true,
    reactionSummary: {ReactionCode.support: 1},
    commentCount: 1,
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ownerDisplayName: 'Tôi',
    ownerUsername: 'me',
    ownerAvatarUrl: null,
  ),
  AccountabilityEvent(
    id: 'evt4',
    ownerId: 'u2',
    eventType: EventType.streakMilestone,
    titleSnapshot: 'Streak 30 ngày!',
    dueAtSnapshot: DateTime.now().subtract(const Duration(days: 2)),
    streakBefore: 29,
    streakAfter: 30,
    reactionSummary: {ReactionCode.support: 8, ReactionCode.empathy: 3},
    commentCount: 7,
    createdAt: DateTime.now().subtract(const Duration(days: 2)),
    ownerDisplayName: 'Minh Trần',
    ownerUsername: 'minhtran',
    ownerAvatarUrl: null,
  ),
];

final _mockFriends = [
  Friendship(
    id: 'f1',
    userAId: 'me',
    userBId: 'u2',
    createdAt: DateTime.now().subtract(const Duration(days: 60)),
    friendDisplayName: 'Minh Trần',
    friendUsername: 'minhtran',
  ),
  Friendship(
    id: 'f2',
    userAId: 'me',
    userBId: 'u3',
    createdAt: DateTime.now().subtract(const Duration(days: 30)),
    friendDisplayName: 'Hương Lê',
    friendUsername: 'huongle',
  ),
  Friendship(
    id: 'f3',
    userAId: 'me',
    userBId: 'u4',
    createdAt: DateTime.now().subtract(const Duration(days: 15)),
    friendDisplayName: 'Thành Nguyễn',
    friendUsername: 'thanhnguyen',
  ),
];

final _mockFriendRequests = [
  FriendRequest(
    id: 'fr1',
    senderId: 'u5',
    receiverId: 'me',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    senderDisplayName: 'Lan Phạm',
    senderUsername: 'lanpham',
  ),
];

final _mockNotifications = [
  AppNotification(
    id: 'n1',
    recipientUserId: 'me',
    type: NotificationType.friendFailedTask,
    title: 'Minh Trần vừa fail',
    body: 'Minh Trần vừa fail "Gym 6AM". Thả react?',
    entityType: 'event',
    entityId: 'evt1',
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    actorDisplayName: 'Minh Trần',
  ),
  AppNotification(
    id: 'n2',
    recipientUserId: 'me',
    type: NotificationType.reactionReceived,
    title: 'Hương Lê đã react',
    body: 'Hương Lê đã thả 💪 Cố lên vào fail event của bạn',
    entityType: 'event',
    entityId: 'evt3',
    createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    actorDisplayName: 'Hương Lê',
  ),
  AppNotification(
    id: 'n3',
    recipientUserId: 'me',
    type: NotificationType.friendRequestReceived,
    title: 'Lời mời kết bạn',
    body: 'Lan Phạm muốn kết bạn với bạn',
    entityType: 'friend_request',
    entityId: 'fr1',
    createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    actorDisplayName: 'Lan Phạm',
  ),
  AppNotification(
    id: 'n4',
    recipientUserId: 'me',
    type: NotificationType.streakMilestone,
    title: 'Streak milestone!',
    body: 'Bạn đã đạt 7 ngày liên tiếp! Tiếp tục nhé 🔥',
    createdAt: DateTime.now().subtract(const Duration(days: 1)),
  ),
  AppNotification(
    id: 'n5',
    recipientUserId: 'me',
    type: NotificationType.taskReminder,
    title: 'Sắp đến hạn',
    body: 'Đọc sách 30 phút sẽ đến hạn trong 1 giờ',
    entityType: 'task',
    entityId: '2',
    isRead: true,
    createdAt: DateTime.now().subtract(const Duration(hours: 1)),
  ),
];

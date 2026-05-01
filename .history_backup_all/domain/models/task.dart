import 'user.dart';

enum TaskType { oneTime, recurringDaily, recurringWeekly, recurringCustom }

enum OccurrenceStatus {
  scheduled,
  active,
  completedOnTime,
  failed,
  completedLate,
  cancelled,
  archived,
}

class TaskTemplate {
  final String id;
  final String ownerId;
  final String title;
  final String? description;
  final String? category;
  final TaskType type;
  final String? recurrenceRule;
  final DateTime? dueAt;
  final int gracePeriodMinutes;
  final bool accountabilityEnabled;
  final VisibilityMode visibilityMode;
  final List<String> audienceUserIds;
  final bool countTowardStreak;
  final bool successShareEnabled;
  final bool proofRequired;
  final bool sensitiveFlag;
  final String? socialAlias;
  final int lockWindowMinutes;
  final bool isActive;
  final List<TaskSubtask> subtasks;
  final List<int> reminders; // minutes before due
  final DateTime createdAt;
  final DateTime updatedAt;

  const TaskTemplate({
    required this.id,
    required this.ownerId,
    required this.title,
    this.description,
    this.category,
    this.type = TaskType.oneTime,
    this.recurrenceRule,
    this.dueAt,
    this.gracePeriodMinutes = 10,
    this.accountabilityEnabled = false,
    this.visibilityMode = VisibilityMode.selectedFriends,
    this.audienceUserIds = const [],
    this.countTowardStreak = true,
    this.successShareEnabled = false,
    this.proofRequired = false,
    this.sensitiveFlag = false,
    this.socialAlias,
    this.lockWindowMinutes = 60,
    this.isActive = true,
    this.subtasks = const [],
    this.reminders = const [60, 15],
    required this.createdAt,
    required this.updatedAt,
  });

  TaskTemplate copyWith({
    String? title,
    String? description,
    String? category,
    TaskType? type,
    String? recurrenceRule,
    DateTime? dueAt,
    int? gracePeriodMinutes,
    bool? accountabilityEnabled,
    VisibilityMode? visibilityMode,
    List<String>? audienceUserIds,
    bool? countTowardStreak,
    bool? successShareEnabled,
    bool? proofRequired,
    bool? sensitiveFlag,
    String? socialAlias,
    int? lockWindowMinutes,
    bool? isActive,
    List<TaskSubtask>? subtasks,
    List<int>? reminders,
  }) {
    return TaskTemplate(
      id: id,
      ownerId: ownerId,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      type: type ?? this.type,
      recurrenceRule: recurrenceRule ?? this.recurrenceRule,
      dueAt: dueAt ?? this.dueAt,
      gracePeriodMinutes: gracePeriodMinutes ?? this.gracePeriodMinutes,
      accountabilityEnabled:
          accountabilityEnabled ?? this.accountabilityEnabled,
      visibilityMode: visibilityMode ?? this.visibilityMode,
      audienceUserIds: audienceUserIds ?? this.audienceUserIds,
      countTowardStreak: countTowardStreak ?? this.countTowardStreak,
      successShareEnabled: successShareEnabled ?? this.successShareEnabled,
      proofRequired: proofRequired ?? this.proofRequired,
      sensitiveFlag: sensitiveFlag ?? this.sensitiveFlag,
      socialAlias: socialAlias ?? this.socialAlias,
      lockWindowMinutes: lockWindowMinutes ?? this.lockWindowMinutes,
      isActive: isActive ?? this.isActive,
      subtasks: subtasks ?? this.subtasks,
      reminders: reminders ?? this.reminders,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

class TaskSubtask {
  final String id;
  final String taskTemplateId;
  final String title;
  final bool isRequired;
  final int sortOrder;
  final bool isCompleted;

  const TaskSubtask({
    required this.id,
    required this.taskTemplateId,
    required this.title,
    this.isRequired = true,
    this.sortOrder = 0,
    this.isCompleted = false,
  });
}

class TaskOccurrence {
  final String id;
  final String taskTemplateId;
  final String ownerId;
  final DateTime scheduledForDate;
  final DateTime dueAt;
  final OccurrenceStatus status;
  final DateTime? completedAt;
  final DateTime? failedAt;
  final DateTime? lateCompletedAt;
  final String taskTitle;
  final String? taskCategory;

  const TaskOccurrence({
    required this.id,
    required this.taskTemplateId,
    required this.ownerId,
    required this.scheduledForDate,
    required this.dueAt,
    this.status = OccurrenceStatus.active,
    this.completedAt,
    this.failedAt,
    this.lateCompletedAt,
    required this.taskTitle,
    this.taskCategory,
  });

  TaskOccurrence copyWith({
    OccurrenceStatus? status,
    DateTime? completedAt,
    DateTime? failedAt,
    DateTime? lateCompletedAt,
  }) {
    return TaskOccurrence(
      id: id,
      taskTemplateId: taskTemplateId,
      ownerId: ownerId,
      scheduledForDate: scheduledForDate,
      dueAt: dueAt,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      failedAt: failedAt ?? this.failedAt,
      lateCompletedAt: lateCompletedAt ?? this.lateCompletedAt,
      taskTitle: taskTitle,
      taskCategory: taskCategory,
    );
  }

  bool get isOverdue =>
      status == OccurrenceStatus.active && DateTime.now().isAfter(dueAt);
}

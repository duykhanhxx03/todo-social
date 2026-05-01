enum StreakDayStatus { pending, passed, failed, revived, neutral }

class StreakInfo {
  final int currentStreak;
  final StreakDayStatus todayStatus;
  final int longestStreak;
  final List<StreakDay> history;

  const StreakInfo({
    this.currentStreak = 0,
    this.todayStatus = StreakDayStatus.pending,
    this.longestStreak = 0,
    this.history = const [],
  });
}

class StreakDay {
  final DateTime date;
  final StreakDayStatus status;
  final int streakValueAfter;
  final String? sourceEventId;

  const StreakDay({
    required this.date,
    required this.status,
    this.streakValueAfter = 0,
    this.sourceEventId,
  });
}

class StreakMilestone {
  final int days;
  final String label;
  final bool reached;

  const StreakMilestone({
    required this.days,
    required this.label,
    this.reached = false,
  });

  static const List<StreakMilestone> allMilestones = [
    StreakMilestone(days: 3, label: '3 ngày'),
    StreakMilestone(days: 7, label: '1 tuần'),
    StreakMilestone(days: 14, label: '2 tuần'),
    StreakMilestone(days: 30, label: '1 tháng'),
    StreakMilestone(days: 50, label: '50 ngày'),
    StreakMilestone(days: 100, label: '100 ngày'),
    StreakMilestone(days: 365, label: '1 năm'),
  ];
}

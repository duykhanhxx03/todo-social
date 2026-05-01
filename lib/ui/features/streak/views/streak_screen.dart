import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/streak.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class StreakScreen extends ConsumerWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                const Text('🔥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Text('Streak Center',
                    style: AppTheme.heading(fontSize: 24)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                NeoCard(
                  padding: const EdgeInsets.all(24),
                  shadow: AppShadows.large(),
                  child: Column(
                    children: [
                      const StreakFireWidget(
                          streakCount: 7, size: 72),
                      const SizedBox(height: 16),
                      Text(
                        '${streak.currentStreak} ngày liên tiếp',
                        style: AppTheme.heading(fontSize: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Kỷ lục: ${streak.longestStreak} ngày',
                        style: AppTheme.body(
                            color: AppColors.mutedForeground,
                            fontSize: 15),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: _todayStatusColor(streak.todayStatus)
                              .withValues(alpha: 0.15),
                          borderRadius:
                              BorderRadius.circular(AppRadius.full),
                          border: Border.all(
                              color: AppColors.border, width: 3),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                                _todayStatusEmoji(streak.todayStatus),
                                style:
                                    const TextStyle(fontSize: 18)),
                            const SizedBox(width: 8),
                            Text(
                              'Hôm nay: ${_todayStatusLabel(streak.todayStatus)}',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w800,
                                  color: _todayStatusColor(
                                      streak.todayStatus)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const SectionHeader(
                    title: 'Tuần này', emoji: '📅'),
                _WeekCalendar(),
                const SizedBox(height: 24),
                const SectionHeader(
                    title: 'Milestones', emoji: '🏆'),
                ...StreakMilestone.allMilestones.map((m) {
                  final reached = streak.currentStreak >= m.days;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NeoCard(
                      padding: const EdgeInsets.all(14),
                      shadow: reached
                          ? AppShadows.small()
                          : const [],
                      color: reached
                          ? AppColors.secondary.withValues(alpha: 0.15)
                          : AppColors.card,
                      child: Row(
                        children: [
                          Text(reached ? '🏆' : '🔒',
                              style:
                                  const TextStyle(fontSize: 28)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(m.label,
                                    style: AppTheme.body(
                                        fontWeight:
                                            FontWeight.w800,
                                        color: reached
                                            ? AppColors.foreground
                                            : AppColors
                                                .mutedForeground)),
                                Text('${m.days} ngày liên tiếp',
                                    style: AppTheme.body(
                                        fontSize: 13,
                                        color: AppColors
                                            .mutedForeground)),
                              ],
                            ),
                          ),
                          if (reached)
                            const Text('✅',
                                style: TextStyle(fontSize: 20))
                          else
                            Text(
                              '${m.days - streak.currentStreak} ngày nữa',
                              style: AppTheme.body(
                                  fontSize: 13,
                                  color:
                                      AppColors.mutedForeground),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 24),
                const SectionHeader(
                    title: 'Thống kê', emoji: '📊'),
                NeoCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      _StatRow(
                          label: 'Streak hiện tại',
                          value:
                              '${streak.currentStreak} ngày'),
                      _StatRow(
                          label: 'Streak dài nhất',
                          value:
                              '${streak.longestStreak} ngày'),
                      _StatRow(
                          label: 'Tổng ngày hoàn thành',
                          value: '25 ngày'),
                      _StatRow(
                          label: 'Số lần revive',
                          value: '1 lần'),
                      _StatRow(
                          label: 'Tỉ lệ on-time',
                          value: '87%'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _todayStatusColor(StreakDayStatus status) {
    return switch (status) {
      StreakDayStatus.passed => Colors.green,
      StreakDayStatus.failed => AppColors.destructive,
      StreakDayStatus.revived => Colors.orange,
      StreakDayStatus.pending => Colors.blue,
      StreakDayStatus.neutral => AppColors.mutedForeground,
    };
  }

  String _todayStatusEmoji(StreakDayStatus status) {
    return switch (status) {
      StreakDayStatus.passed => '✅',
      StreakDayStatus.failed => '❌',
      StreakDayStatus.revived => '🔄',
      StreakDayStatus.pending => '⏳',
      StreakDayStatus.neutral => '⚪',
    };
  }

  String _todayStatusLabel(StreakDayStatus status) {
    return switch (status) {
      StreakDayStatus.passed => 'Đạt',
      StreakDayStatus.failed => 'Thất bại',
      StreakDayStatus.revived => 'Đã revive',
      StreakDayStatus.pending => 'Đang chờ',
      StreakDayStatus.neutral => 'Không có task',
    };
  }
}

class _WeekCalendar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final days = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];

    final statuses = [
      StreakDayStatus.passed,
      StreakDayStatus.passed,
      StreakDayStatus.failed,
      StreakDayStatus.revived,
      StreakDayStatus.passed,
      StreakDayStatus.passed,
      StreakDayStatus.pending,
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (i) {
        final date = startOfWeek.add(Duration(days: i));
        final isToday = date.day == now.day;
        final status =
            i < statuses.length ? statuses[i] : StreakDayStatus.neutral;
        return _DayCell(
          label: days[i],
          day: date.day,
          isToday: isToday,
          status: status,
        );
      }),
    );
  }
}

class _DayCell extends StatelessWidget {
  final String label;
  final int day;
  final bool isToday;
  final StreakDayStatus status;

  const _DayCell({
    required this.label,
    required this.day,
    required this.isToday,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = switch (status) {
      StreakDayStatus.passed => Colors.green,
      StreakDayStatus.failed => AppColors.destructive,
      StreakDayStatus.revived => Colors.orange,
      StreakDayStatus.pending => Colors.blue,
      StreakDayStatus.neutral => AppColors.muted,
    };

    final statusEmoji = switch (status) {
      StreakDayStatus.passed => '✅',
      StreakDayStatus.failed => '❌',
      StreakDayStatus.revived => '🔄',
      StreakDayStatus.pending => '⏳',
      StreakDayStatus.neutral => '',
    };

    return Column(
      children: [
        Text(label,
            style: AppTheme.body(
                fontSize: 12, color: AppColors.mutedForeground)),
        const SizedBox(height: 4),
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(AppRadius.small),
            border: Border.all(
              color: isToday ? AppColors.border : AppColors.border.withValues(alpha: 0.3),
              width: isToday ? 3 : 2,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$day',
                    style: AppTheme.body(
                        fontSize: 12,
                        fontWeight:
                            isToday ? FontWeight.w900 : FontWeight.w700,
                        color: isToday
                            ? AppColors.foreground
                            : statusColor)),
                if (statusEmoji.isNotEmpty)
                  Text(statusEmoji,
                      style: const TextStyle(fontSize: 10)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style:
                  AppTheme.body(color: AppColors.mutedForeground)),
          Text(value,
              style: AppTheme.body(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/streak.dart';
import '../../../core/widgets.dart';

class StreakScreen extends ConsumerWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final streak = ref.watch(streakProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Streak Center')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Main streak card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const StreakFireWidget(streakCount: 7, size: 72),
                  const SizedBox(height: 16),
                  Text(
                    '${streak.currentStreak} ngày liên tiếp',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Kỷ lục: ${streak.longestStreak} ngày',
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Today status
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _todayStatusColor(streak.todayStatus)
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _todayStatusIcon(streak.todayStatus),
                          color: _todayStatusColor(streak.todayStatus),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Hôm nay: ${_todayStatusLabel(streak.todayStatus)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: _todayStatusColor(streak.todayStatus),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Weekly calendar
          Text(
            'Tuần này',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          _WeekCalendar(),

          const SizedBox(height: 24),

          // Milestones
          Text(
            'Milestones',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
          ...StreakMilestone.allMilestones.map((m) {
            final reached = streak.currentStreak >= m.days;
            return Card(
              child: ListTile(
                leading: Icon(
                  reached ? Icons.emoji_events : Icons.emoji_events_outlined,
                  color: reached ? Colors.amber : colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                  size: 28,
                ),
                title: Text(
                  m.label,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: reached ? null : colorScheme.onSurfaceVariant,
                  ),
                ),
                subtitle: Text('${m.days} ngày liên tiếp'),
                trailing: reached
                    ? const Icon(Icons.check_circle, color: Colors.green)
                    : Text(
                        '${m.days - streak.currentStreak} ngày nữa',
                        style: TextStyle(
                          fontSize: 13,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
              ),
            );
          }),

          const SizedBox(height: 24),

          // Stats card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Thống kê',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 16),
                  _StatRow(label: 'Streak hiện tại', value: '${streak.currentStreak} ngày'),
                  _StatRow(label: 'Streak dài nhất', value: '${streak.longestStreak} ngày'),
                  _StatRow(label: 'Tổng ngày hoàn thành', value: '25 ngày'),
                  _StatRow(label: 'Số lần revive', value: '1 lần'),
                  _StatRow(label: 'Tỉ lệ on-time', value: '87%'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _todayStatusColor(StreakDayStatus status) {
    return switch (status) {
      StreakDayStatus.passed => Colors.green,
      StreakDayStatus.failed => Colors.red,
      StreakDayStatus.revived => Colors.orange,
      StreakDayStatus.pending => Colors.blue,
      StreakDayStatus.neutral => Colors.grey,
    };
  }

  IconData _todayStatusIcon(StreakDayStatus status) {
    return switch (status) {
      StreakDayStatus.passed => Icons.check_circle,
      StreakDayStatus.failed => Icons.cancel,
      StreakDayStatus.revived => Icons.refresh,
      StreakDayStatus.pending => Icons.schedule,
      StreakDayStatus.neutral => Icons.remove_circle_outline,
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

    // Mock data for the week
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
        final status = i < statuses.length ? statuses[i] : StreakDayStatus.neutral;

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
    final colorScheme = Theme.of(context).colorScheme;
    final statusColor = switch (status) {
      StreakDayStatus.passed => Colors.green,
      StreakDayStatus.failed => Colors.red,
      StreakDayStatus.revived => Colors.orange,
      StreakDayStatus.pending => Colors.blue,
      StreakDayStatus.neutral => colorScheme.outlineVariant,
    };

    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: isToday
                ? Border.all(color: colorScheme.primary, width: 2)
                : null,
          ),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                color: isToday ? colorScheme.primary : statusColor,
              ),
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
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

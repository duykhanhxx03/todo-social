import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../core/widgets.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final occurrences = ref.watch(occurrencesProvider);
    final streak = ref.watch(streakProvider);
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = notifications.where((n) => !n.isRead).length;

    final todayOccurrences = occurrences.where((o) {
      final now = DateTime.now();
      return o.scheduledForDate.year == now.year &&
          o.scheduledForDate.month == now.month &&
          o.scheduledForDate.day == now.day;
    }).toList();

    final completedCount = todayOccurrences
        .where((o) =>
            o.status == OccurrenceStatus.completedOnTime ||
            o.status == OccurrenceStatus.completedLate)
        .length;
    final totalCount = todayOccurrences.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hôm nay'),
        actions: [
          // Streak indicator
          InkWell(
            onTap: () => context.push('/streak'),
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: StreakFireWidget(
                streakCount: streak.currentStreak,
                size: 28,
              ),
            ),
          ),
          // Notifications
          IconButton(
            icon: Badge(
              isLabelVisible: unreadCount > 0,
              label: Text('$unreadCount'),
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => context.push('/notifications'),
          ),
        ],
      ),
      body: todayOccurrences.isEmpty
          ? const EmptyStateWidget(
              icon: Icons.task_alt,
              title: 'Chưa có task nào hôm nay',
              subtitle: 'Tạo task đầu tiên để bắt đầu!',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Progress summary
                _ProgressCard(
                  completed: completedCount,
                  total: totalCount,
                  streakCount: streak.currentStreak,
                ),
                const SizedBox(height: 20),
                Text(
                  'Tasks hôm nay',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 12),
                ...todayOccurrences.map((occ) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _OccurrenceCard(
                        occurrence: occ,
                        onComplete: () {
                          ref
                              .read(occurrencesProvider.notifier)
                              .completeOccurrence(occ.id);
                        },
                        onTap: () => context.push('/task/${occ.taskTemplateId}'),
                      ),
                    )),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/task/create'),
        icon: const Icon(Icons.add),
        label: const Text('Tạo Task'),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int completed;
  final int total;
  final int streakCount;

  const _ProgressCard({
    required this.completed,
    required this.total,
    required this.streakCount,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = total > 0 ? completed / total : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$completed/$total hoàn thành',
                        style:
                            Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('EEEE, dd/MM/yyyy', 'vi').format(DateTime.now()),
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                StreakFireWidget(streakCount: streakCount),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OccurrenceCard extends StatelessWidget {
  final TaskOccurrence occurrence;
  final VoidCallback onComplete;
  final VoidCallback onTap;

  const _OccurrenceCard({
    required this.occurrence,
    required this.onComplete,
    required this.onTap,
  });

  Color _statusColor(BuildContext context) {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return Colors.green;
      case OccurrenceStatus.completedLate:
        return Colors.orange;
      case OccurrenceStatus.failed:
        return Theme.of(context).colorScheme.error;
      case OccurrenceStatus.active:
        return occurrence.isOverdue
            ? Theme.of(context).colorScheme.error
            : Theme.of(context).colorScheme.primary;
      default:
        return Theme.of(context).colorScheme.onSurfaceVariant;
    }
  }

  IconData _statusIcon() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return Icons.check_circle;
      case OccurrenceStatus.completedLate:
        return Icons.check_circle_outline;
      case OccurrenceStatus.failed:
        return Icons.cancel;
      case OccurrenceStatus.active:
        return occurrence.isOverdue
            ? Icons.warning_rounded
            : Icons.radio_button_unchecked;
      default:
        return Icons.radio_button_unchecked;
    }
  }

  String _statusLabel() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return 'Hoàn thành';
      case OccurrenceStatus.completedLate:
        return 'Hoàn thành muộn';
      case OccurrenceStatus.failed:
        return 'Thất bại';
      case OccurrenceStatus.active:
        return occurrence.isOverdue ? 'Quá hạn' : 'Đang chờ';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCompletable = occurrence.status == OccurrenceStatus.active ||
        occurrence.status == OccurrenceStatus.failed;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Status indicator / Complete button
              if (isCompletable)
                InkWell(
                  onTap: onComplete,
                  borderRadius: BorderRadius.circular(20),
                  child: Icon(
                    _statusIcon(),
                    color: _statusColor(context),
                    size: 28,
                  ),
                )
              else
                Icon(
                  _statusIcon(),
                  color: _statusColor(context),
                  size: 28,
                ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      occurrence.taskTitle,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration:
                            occurrence.status == OccurrenceStatus.completedOnTime
                                ? TextDecoration.lineThrough
                                : null,
                        color:
                            occurrence.status == OccurrenceStatus.completedOnTime
                                ? colorScheme.onSurfaceVariant
                                : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 14,
                          color: _statusColor(context),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          DateFormat('HH:mm').format(occurrence.dueAt),
                          style: TextStyle(
                            fontSize: 13,
                            color: _statusColor(context),
                          ),
                        ),
                        if (occurrence.taskCategory != null) ...[
                          const SizedBox(width: 12),
                          StatusBadge(
                            label: occurrence.taskCategory!,
                            color: colorScheme.tertiary,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              StatusBadge(
                label: _statusLabel(),
                color: _statusColor(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

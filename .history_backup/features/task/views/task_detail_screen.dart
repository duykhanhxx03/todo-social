import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../../domain/models/user.dart';
import '../../../core/widgets.dart';

class TaskDetailScreen extends ConsumerWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(tasksProvider);
    final occurrences = ref.watch(occurrencesProvider);
    final task = tasks.where((t) => t.id == taskId).firstOrNull;

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Chi tiết Task')),
        body: const EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'Không tìm thấy task',
        ),
      );
    }

    final taskOccurrences = occurrences
        .where((o) => o.taskTemplateId == taskId)
        .toList()
      ..sort((a, b) => b.scheduledForDate.compareTo(a.scheduledForDate));

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Task'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: ListTile(
                  leading: Icon(Icons.edit),
                  title: Text('Chỉnh sửa'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: ListTile(
                  leading: Icon(Icons.delete, color: Colors.red),
                  title: Text('Xóa', style: TextStyle(color: Colors.red)),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
            onSelected: (value) {
              if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Xóa task?'),
                    content: const Text(
                      'Task sẽ bị xóa. Lịch sử và events đã publish sẽ được giữ lại.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Hủy'),
                      ),
                      FilledButton(
                        onPressed: () {
                          ref.read(tasksProvider.notifier).deleteTask(taskId);
                          Navigator.pop(ctx);
                          Navigator.pop(context);
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: colorScheme.error,
                        ),
                        child: const Text('Xóa'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Task info card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          task.title,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ),
                      if (task.sensitiveFlag)
                        const StatusBadge(
                          label: 'Nhạy cảm',
                          color: Colors.orange,
                          icon: Icons.visibility_off,
                        ),
                    ],
                  ),
                  if (task.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      task.description!,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(
                        label: _taskTypeLabel(task.type),
                        color: colorScheme.primary,
                        icon: Icons.repeat,
                      ),
                      if (task.category != null)
                        StatusBadge(
                          label: task.category!,
                          color: colorScheme.tertiary,
                        ),
                      if (task.accountabilityEnabled)
                        StatusBadge(
                          label: 'Accountability',
                          color: Colors.deepPurple,
                          icon: Icons.people,
                        ),
                      if (task.countTowardStreak)
                        const StatusBadge(
                          label: 'Streak',
                          color: Color(0xFFFF6B6B),
                          icon: Icons.local_fire_department,
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(
                    icon: Icons.access_time,
                    label: 'Hạn chót',
                    value: task.dueAt != null
                        ? DateFormat('HH:mm - dd/MM/yyyy').format(task.dueAt!)
                        : 'Chưa đặt',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.timer,
                    label: 'Grace period',
                    value: '${task.gracePeriodMinutes} phút',
                  ),
                  const SizedBox(height: 8),
                  _InfoRow(
                    icon: Icons.lock_clock,
                    label: 'Lock window',
                    value: '${task.lockWindowMinutes} phút trước deadline',
                  ),
                  if (task.accountabilityEnabled) ...[
                    const SizedBox(height: 8),
                    _InfoRow(
                      icon: Icons.visibility,
                      label: 'Visibility',
                      value: _visibilityLabel(task.visibilityMode),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Occurrences history
          Text(
            'Lịch sử thực hiện',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),

          if (taskOccurrences.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Chưa có lịch sử',
                textAlign: TextAlign.center,
              ),
            )
          else
            ...taskOccurrences.map((occ) => _OccurrenceHistoryItem(
                  occurrence: occ,
                  onComplete: () {
                    ref.read(occurrencesProvider.notifier).completeOccurrence(occ.id);
                  },
                )),
        ],
      ),
    );
  }

  String _taskTypeLabel(TaskType type) {
    return switch (type) {
      TaskType.oneTime => 'Một lần',
      TaskType.recurringDaily => 'Hàng ngày',
      TaskType.recurringWeekly => 'Hàng tuần',
      TaskType.recurringCustom => 'Tùy chỉnh',
    };
  }

  String _visibilityLabel(VisibilityMode mode) {
    return switch (mode) {
      VisibilityMode.private_ => 'Riêng tư',
      VisibilityMode.selectedFriends => 'Bạn bè được chọn',
      VisibilityMode.allFriends => 'Tất cả bạn bè',
    };
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
          ),
        ),
      ],
    );
  }
}

class _OccurrenceHistoryItem extends StatelessWidget {
  final TaskOccurrence occurrence;
  final VoidCallback onComplete;

  const _OccurrenceHistoryItem({
    required this.occurrence,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final (statusColor, statusIcon, statusLabel) = _statusInfo(context);

    return Card(
      child: ListTile(
        leading: Icon(statusIcon, color: statusColor),
        title: Text(DateFormat('dd/MM/yyyy').format(occurrence.scheduledForDate)),
        subtitle: Text(
          'Hạn: ${DateFormat('HH:mm').format(occurrence.dueAt)} - $statusLabel',
          style: TextStyle(color: statusColor),
        ),
        trailing: (occurrence.status == OccurrenceStatus.active ||
                occurrence.status == OccurrenceStatus.failed)
            ? FilledButton.tonal(
                onPressed: onComplete,
                child: Text(
                  occurrence.status == OccurrenceStatus.failed
                      ? 'Hoàn thành muộn'
                      : 'Hoàn thành',
                ),
              )
            : null,
      ),
    );
  }

  (Color, IconData, String) _statusInfo(BuildContext context) {
    return switch (occurrence.status) {
      OccurrenceStatus.completedOnTime => (Colors.green, Icons.check_circle, 'Đúng hạn'),
      OccurrenceStatus.completedLate => (Colors.orange, Icons.check_circle_outline, 'Muộn'),
      OccurrenceStatus.failed => (Theme.of(context).colorScheme.error, Icons.cancel, 'Thất bại'),
      OccurrenceStatus.active => occurrence.isOverdue
          ? (Theme.of(context).colorScheme.error, Icons.warning, 'Quá hạn')
          : (Theme.of(context).colorScheme.primary, Icons.schedule, 'Đang chờ'),
      _ => (Theme.of(context).colorScheme.onSurfaceVariant, Icons.circle, ''),
    };
  }
}

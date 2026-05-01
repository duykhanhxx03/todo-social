import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../../domain/models/user.dart';
import '../../../core/theme.dart';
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
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(context),
            const Expanded(
              child: EmptyStateWidget(
                emoji: '❓',
                title: 'Không tìm thấy task',
              ),
            ),
          ],
        ),
      );
    }

    final taskOccurrences = occurrences
        .where((o) => o.taskTemplateId == taskId)
        .toList()
      ..sort((a, b) => b.scheduledForDate.compareTo(a.scheduledForDate));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context, ref: ref, task: task),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                NeoCard(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(task.title,
                                style: AppTheme.heading(fontSize: 22)),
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
                        Text(task.description!,
                            style: AppTheme.body(
                                color: AppColors.mutedForeground)),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge(
                            label: _taskTypeLabel(task.type),
                            color: AppColors.primary,
                            icon: Icons.repeat,
                          ),
                          if (task.category != null)
                            StatusBadge(
                              label: task.category!,
                              color: AppColors.secondary,
                            ),
                          if (task.accountabilityEnabled)
                            const StatusBadge(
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
                          emoji: '⏰',
                          label: 'Hạn chót',
                          value: task.dueAt != null
                              ? DateFormat('HH:mm - dd/MM/yyyy')
                                  .format(task.dueAt!)
                              : 'Chưa đặt'),
                      const SizedBox(height: 8),
                      _InfoRow(
                          emoji: '⏳',
                          label: 'Grace period',
                          value: '${task.gracePeriodMinutes} phút'),
                      const SizedBox(height: 8),
                      _InfoRow(
                          emoji: '🔒',
                          label: 'Lock window',
                          value:
                              '${task.lockWindowMinutes} phút trước deadline'),
                      if (task.accountabilityEnabled) ...[
                        const SizedBox(height: 8),
                        _InfoRow(
                            emoji: '👁️',
                            label: 'Visibility',
                            value:
                                _visibilityLabel(task.visibilityMode)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(title: 'Lịch sử thực hiện', emoji: '📋'),
                if (taskOccurrences.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Text('Chưa có lịch sử',
                          style: AppTheme.body(
                              color: AppColors.mutedForeground)),
                    ),
                  )
                else
                  ...taskOccurrences.map((occ) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OccurrenceHistoryItem(
                          occurrence: occ,
                          onComplete: () {
                            ref
                                .read(occurrencesProvider.notifier)
                                .completeOccurrence(occ.id);
                          },
                        ),
                      )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context,
      {WidgetRef? ref, TaskTemplate? task}) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, MediaQuery.of(context).padding.top + 12, 20, 16),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border:
            Border(bottom: BorderSide(color: AppColors.border, width: 4)),
      ),
      child: Row(
        children: [
          NeoIconButton(
            size: 40,
            onTap: () => context.pop(),
            child: const Text('←',
                style: TextStyle(
                    fontSize: 20, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          const Text('📋', style: TextStyle(fontSize: 24)),
          const SizedBox(width: 8),
          Expanded(
            child: Text('Chi tiết Task',
                style: AppTheme.heading(fontSize: 22)),
          ),
          if (task != null && ref != null)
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
                    title:
                        Text('Xóa', style: TextStyle(color: Colors.red)),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
              onSelected: (value) {
                if (value == 'delete') {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text('Xóa task?',
                          style: AppTheme.heading(fontSize: 20)),
                      content: Text(
                        'Task sẽ bị xóa. Lịch sử và events đã publish sẽ được giữ lại.',
                        style: AppTheme.body(),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Hủy',
                              style: AppTheme.body(
                                  color: AppColors.mutedForeground)),
                        ),
                        NeoButton(
                          color: AppColors.destructive,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          onTap: () {
                            ref
                                .read(tasksProvider.notifier)
                                .deleteTask(taskId);
                            Navigator.pop(ctx);
                            Navigator.pop(context);
                          },
                          child: Text('Xóa',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryForeground)),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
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
  final String emoji;
  final String label;
  final String value;

  const _InfoRow({
    required this.emoji,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 16)),
        const SizedBox(width: 8),
        Text('$label: ',
            style: AppTheme.body(
                fontSize: 14, color: AppColors.mutedForeground)),
        Expanded(
          child: Text(value,
              style:
                  AppTheme.body(fontWeight: FontWeight.w800, fontSize: 14)),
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
    final (statusColor, statusEmoji, statusLabel) = _statusInfo();

    return NeoCard(
      padding: const EdgeInsets.all(14),
      shadow: AppShadows.small(),
      child: Row(
        children: [
          Text(statusEmoji, style: const TextStyle(fontSize: 22)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    DateFormat('dd/MM/yyyy')
                        .format(occurrence.scheduledForDate),
                    style: AppTheme.body(fontWeight: FontWeight.w800)),
                Text(
                  'Hạn: ${DateFormat('HH:mm').format(occurrence.dueAt)} - $statusLabel',
                  style: AppTheme.body(
                      fontSize: 13, color: statusColor),
                ),
              ],
            ),
          ),
          if (occurrence.status == OccurrenceStatus.active ||
              occurrence.status == OccurrenceStatus.failed)
            NeoButton(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              color: occurrence.status == OccurrenceStatus.failed
                  ? AppColors.secondary
                  : AppColors.primary,
              onTap: onComplete,
              child: Text(
                occurrence.status == OccurrenceStatus.failed
                    ? 'Hoàn thành muộn'
                    : 'Hoàn thành',
                style: AppTheme.body(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryForeground),
              ),
            ),
        ],
      ),
    );
  }

  (Color, String, String) _statusInfo() {
    return switch (occurrence.status) {
      OccurrenceStatus.completedOnTime => (Colors.green, '✅', 'Đúng hạn'),
      OccurrenceStatus.completedLate => (Colors.orange, '⚠️', 'Muộn'),
      OccurrenceStatus.failed => (AppColors.destructive, '❌', 'Thất bại'),
      OccurrenceStatus.active => occurrence.isOverdue
          ? (AppColors.destructive, '🚨', 'Quá hạn')
          : (AppColors.primary, '⏳', 'Đang chờ'),
      _ => (AppColors.mutedForeground, '⚪', ''),
    };
  }
}

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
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
            Expanded(
              child: EmptyStateWidget(
                icon: PhosphorIcons.question(),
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
                            StatusBadge(
                              label: 'Nhạy cảm',
                              color: Colors.orange,
                              icon: PhosphorIcons.eyeSlash(),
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
                            icon: PhosphorIcons.arrowsCounterClockwise(),
                          ),
                          if (task.category != null)
                            StatusBadge(
                              label: task.category!,
                              color: AppColors.secondary,
                            ),
                          if (task.accountabilityEnabled)
                            StatusBadge(
                              label: 'Accountability',
                              color: Colors.deepPurple,
                              icon: PhosphorIcons.usersThree(),
                            ),
                          if (task.countTowardStreak)
                            StatusBadge(
                              label: 'Streak',
                              color: Color(0xFFFF6B6B),
                              icon: PhosphorIcons.flame(),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _InfoRow(
                          icon: PhosphorIcons.alarm(),
                          label: 'Hạn chót',
                          value: task.dueAt != null
                              ? DateFormat('HH:mm - dd/MM/yyyy')
                                  .format(task.dueAt!)
                              : 'Chưa đặt'),
                      const SizedBox(height: 8),
                      _InfoRow(
                          icon: PhosphorIcons.hourglass(),
                          label: 'Grace period',
                          value: '${task.gracePeriodMinutes} phút'),
                      const SizedBox(height: 8),
                      _InfoRow(
                          icon: PhosphorIcons.lock(),
                          label: 'Lock window',
                          value:
                              '${task.lockWindowMinutes} phút trước deadline'),
                      if (task.accountabilityEnabled) ...[
                        const SizedBox(height: 8),
                        _InfoRow(
                            icon: PhosphorIcons.eye(),
                            label: 'Visibility',
                            value:
                                _visibilityLabel(task.visibilityMode)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(title: 'Lịch sử thực hiện', icon: PhosphorIcons.clipboardText()),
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
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border:
            Border(bottom: BorderSide(color: AppColors.border, width: 4)),
      ),
      child: Row(
        children: [
          NeoIconButton(
            size: 44,
            onTap: () => context.pop(),
            child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Chi tiết Task',
                style: AppTheme.heading(fontSize: 24)),
          ),
          if (task != null && ref != null)
            PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: ListTile(
                    leading: PhosphorIcon(PhosphorIcons.pencilSimple()),
                    title: const Text('Chỉnh sửa'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  child: ListTile(
                    leading: PhosphorIcon(PhosphorIcons.trash(), color: Colors.red),
                    title:
                        const Text('Xóa', style: TextStyle(color: Colors.red)),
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
  final PhosphorIconData icon;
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
        PhosphorIcon(icon, size: 20),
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
    final (statusColor, statusIcon, statusLabel) = _statusInfo();

    return NeoCard(
      padding: const EdgeInsets.all(14),
      shadow: AppShadows.small(),
      child: Row(
        children: [
          PhosphorIcon(statusIcon, size: 26, color: statusColor),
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

  (Color, PhosphorIconData, String) _statusInfo() {
    return switch (occurrence.status) {
      OccurrenceStatus.completedOnTime => (Colors.green, PhosphorIcons.checkCircle(PhosphorIconsStyle.bold), 'Đúng hạn'),
      OccurrenceStatus.completedLate => (Colors.orange, PhosphorIcons.warning(), 'Muộn'),
      OccurrenceStatus.failed => (AppColors.destructive, PhosphorIcons.xCircle(PhosphorIconsStyle.bold), 'Thất bại'),
      OccurrenceStatus.active => occurrence.isOverdue
          ? (AppColors.destructive, PhosphorIcons.warning(), 'Quá hạn')
          : (AppColors.primary, PhosphorIcons.hourglass(PhosphorIconsStyle.bold), 'Đang chờ'),
      _ => (AppColors.mutedForeground, PhosphorIcons.minus(), ''),
    };
  }
}

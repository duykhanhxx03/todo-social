import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/task.dart';
import '../../../core/theme.dart';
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
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Neo Header ──
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.only(
                top: MediaQuery.of(context).padding.top + 12,
                bottom: 24,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                color: AppColors.background,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4),
                ),
                boxShadow: [
                  BoxShadow(color: AppColors.border, offset: Offset(0, 4)),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                        text: 'Hôm nay ',
                        style: AppTheme.heading(
                            fontSize: 28, color: AppColors.border),
                      ),
                      const TextSpan(
                          text: '☀️', style: TextStyle(fontSize: 28)),
                    ]),
                  ),
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => context.push('/streak'),
                        child: StreakFireWidget(
                          streakCount: streak.currentStreak,
                          size: 36,
                        ),
                      ),
                      const SizedBox(width: 8),
                      NeoIconButton(
                        onTap: () => context.push('/notifications'),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            const Text('🔔',
                                style: TextStyle(fontSize: 22)),
                            if (unreadCount > 0)
                              Positioned(
                                top: -6,
                                right: -8,
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    '$unreadCount',
                                    style: AppTheme.body(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w900,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // ── Body ──
          if (todayOccurrences.isEmpty)
            const SliverFillRemaining(
              child: EmptyStateWidget(
                emoji: '🎯',
                title: 'Chưa có task nào hôm nay',
                subtitle: 'Tạo task đầu tiên để bắt đầu!',
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _ProgressCard(
                    completed: completedCount,
                    total: totalCount,
                    streakCount: streak.currentStreak,
                  ),
                  const SizedBox(height: 24),
                  const SectionHeader(title: 'Tasks hôm nay', emoji: '📝'),
                  const SizedBox(height: 8),
                  ...todayOccurrences.map((occ) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _OccurrenceCard(
                          occurrence: occ,
                          onComplete: () {
                            ref
                                .read(occurrencesProvider.notifier)
                                .completeOccurrence(occ.id);
                          },
                          onTap: () =>
                              context.push('/task/${occ.taskTemplateId}'),
                        ),
                      )),
                ]),
              ),
            ),
        ],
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
    final progress = total > 0 ? completed / total : 0.0;

    return NeoCard(
      color: AppColors.primary,
      borderRadius: 32,
      shadow: AppShadows.large(),
      rotation: -1,
      padding: const EdgeInsets.all(24),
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
                      style: AppTheme.heading(
                        fontSize: 22,
                        color: AppColors.primaryForeground,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('EEEE, dd/MM/yyyy', 'vi')
                          .format(DateTime.now()),
                      style: AppTheme.body(
                        fontSize: 13,
                        color:
                            AppColors.primaryForeground.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              StreakFireWidget(streakCount: streakCount, size: 48),
            ],
          ),
          const SizedBox(height: 16),
          // Progress bar with Neo style
          Container(
            height: 14,
            decoration: BoxDecoration(
              color: AppColors.border.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: progress,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ),
        ],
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

  String _statusEmoji() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return '✅';
      case OccurrenceStatus.completedLate:
        return '⏰';
      case OccurrenceStatus.failed:
        return '❌';
      case OccurrenceStatus.active:
        return occurrence.isOverdue ? '⚠️' : '⬜';
      default:
        return '⬜';
    }
  }

  Color _statusColor() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return AppColors.primary;
      case OccurrenceStatus.completedLate:
        return AppColors.secondary;
      case OccurrenceStatus.failed:
        return AppColors.destructive;
      case OccurrenceStatus.active:
        return occurrence.isOverdue ? AppColors.destructive : AppColors.primary;
      default:
        return AppColors.mutedForeground;
    }
  }

  String _statusLabel() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return 'Hoàn thành';
      case OccurrenceStatus.completedLate:
        return 'Muộn';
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
    final isCompletable = occurrence.status == OccurrenceStatus.active ||
        occurrence.status == OccurrenceStatus.failed;

    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        borderRadius: 24,
        shadow: AppShadows.medium(),
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Status emoji / tap to complete
            GestureDetector(
              onTap: isCompletable ? onComplete : null,
              child: Text(
                _statusEmoji(),
                style: const TextStyle(fontSize: 28),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    occurrence.taskTitle,
                    style: AppTheme.heading(
                      fontSize: 15,
                      color: occurrence.status ==
                              OccurrenceStatus.completedOnTime
                          ? AppColors.mutedForeground
                          : AppColors.foreground,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        '⏰ ${DateFormat('HH:mm').format(occurrence.dueAt)}',
                        style: AppTheme.body(
                          fontSize: 12,
                          color: _statusColor(),
                        ),
                      ),
                      if (occurrence.taskCategory != null) ...[
                        const SizedBox(width: 10),
                        StatusBadge(
                          label: occurrence.taskCategory!,
                          color: AppColors.secondary,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            StatusBadge(
              label: _statusLabel(),
              color: _statusColor(),
            ),
          ],
        ),
      ),
    );
  }
}

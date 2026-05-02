import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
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
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 12, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Hôm nay',
                    style: AppTheme.heading(fontSize: 24, color: AppColors.border),
                  ),
                  Row(
                    children: [
                      NeoButton(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 6),
                        onTap: () => context.push('/streak'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            PhosphorIcon(
                              PhosphorIcons.fire(PhosphorIconsStyle.fill),
                              size: 28,
                              color: AppColors.secondary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${streak.currentStreak}',
                              style: AppTheme.heading(
                                fontSize: 15,
                                color: AppColors.border,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      NeoIconButton(
                        onTap: () => context.push('/notifications'),
                        child: Stack(
                          clipBehavior: Clip.none,
                          children: [
                            PhosphorIcon(PhosphorIcons.bell(PhosphorIconsStyle.bold), size: 26),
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
            SliverFillRemaining(
              child: EmptyStateWidget(
                icon: PhosphorIcons.target(),
                title: 'Chưa có task nào hôm nay',
                subtitle: 'Tạo task đầu tiên để bắt đầu!',
                action: NeoButton(
                  onTap: () => context.push('/task/create'),
                  color: AppColors.primary,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 14),
                  child: Text(
                    '+ Tạo task',
                    style: AppTheme.heading(
                        fontSize: 16,
                        color: AppColors.primaryForeground),
                  ),
                ),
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
                  SectionHeader(
                    title: 'Tasks hôm nay',
                    icon: PhosphorIcons.notepad(),
                    trailing: NeoIconButton(
                      onTap: () => context.push('/task/create'),
                      size: 40,
                      color: AppColors.secondary,
                      child: PhosphorIcon(PhosphorIcons.plus(PhosphorIconsStyle.bold), size: 22),
                    ),
                  ),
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
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Stack(
              children: [
                Container(
                  color: AppColors.border.withValues(alpha: 0.15),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0.0, 1.0),
                  heightFactor: 1.0,
                  child: Container(
                    color: AppColors.secondary,
                  ),
                ),
              ],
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

  PhosphorIconData _statusIcon() {
    switch (occurrence.status) {
      case OccurrenceStatus.completedOnTime:
        return PhosphorIcons.checkCircle(PhosphorIconsStyle.bold);
      case OccurrenceStatus.completedLate:
        return PhosphorIcons.clockCounterClockwise();
      case OccurrenceStatus.failed:
        return PhosphorIcons.xCircle(PhosphorIconsStyle.bold);
      case OccurrenceStatus.active:
        return occurrence.isOverdue ? PhosphorIcons.warning(PhosphorIconsStyle.bold) : PhosphorIcons.square();
      default:
        return PhosphorIcons.square();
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

  bool get _isDone =>
      occurrence.status == OccurrenceStatus.completedOnTime ||
      occurrence.status == OccurrenceStatus.completedLate;

  @override
  Widget build(BuildContext context) {
    final isCompletable = occurrence.status == OccurrenceStatus.active ||
        occurrence.status == OccurrenceStatus.failed;
    final statusColor = _statusColor();

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 3),
          boxShadow: AppShadows.medium(),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Status strip ──
                Container(
                  width: 6,
                  color: statusColor,
                ),
                // ── Content ──
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 14, 14),
                    child: Row(
                      children: [
                        // Tap-to-complete icon
                        GestureDetector(
                          onTap: isCompletable ? onComplete : null,
                          behavior: HitTestBehavior.opaque,
                          child: Padding(
                            padding: const EdgeInsets.only(right: 12),
                            child: PhosphorIcon(
                              _statusIcon(),
                              size: 26,
                              color: statusColor,
                            ),
                          ),
                        ),
                        // Task info
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                occurrence.taskTitle,
                                style: AppTheme.heading(
                                  fontSize: 15,
                                  color: _isDone
                                      ? AppColors.mutedForeground
                                      : AppColors.foreground,
                                ).copyWith(
                                  decoration: _isDone
                                      ? TextDecoration.lineThrough
                                      : null,
                                  decorationColor: AppColors.mutedForeground,
                                  decorationThickness: 2.5,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  PhosphorIcon(
                                    PhosphorIcons.clock(PhosphorIconsStyle.bold),
                                    size: 13,
                                    color: statusColor,
                                  ),
                                  const SizedBox(width: 3),
                                  Text(
                                    DateFormat('HH:mm').format(occurrence.dueAt),
                                    style: AppTheme.body(
                                      fontSize: 12,
                                      color: statusColor,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (occurrence.taskCategory != null) ...[
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondary
                                            .withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(
                                          color: AppColors.secondary
                                              .withValues(alpha: 0.5),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Text(
                                        occurrence.taskCategory!,
                                        style: AppTheme.body(
                                          fontSize: 11,
                                          color: AppColors.border,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        // Chevron hint
                        if (!_isDone)
                          PhosphorIcon(
                            PhosphorIcons.caretRight(PhosphorIconsStyle.bold),
                            size: 16,
                            color: AppColors.mutedForeground,
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

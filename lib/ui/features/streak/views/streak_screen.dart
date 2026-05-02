import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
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
          // ── Header ──────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                NeoIconButton(
                  size: 44,
                  onTap: () => Navigator.of(context).pop(),
                  child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
                ),
                const SizedBox(width: 12),
                Text('Streak Center', style: AppTheme.heading(fontSize: 24)),
              ],
            ),
          ),

          // ── Body ────────────────────────────────────────────
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
              children: [
                // ── Hero Card ────────────────────────────────
                _HeroCard(streak: streak),

                const SizedBox(height: 28),

                // ── Week Calendar ────────────────────────────
                SectionHeader(title: 'Tuần này', icon: PhosphorIcons.calendar()),
                const SizedBox(height: 12),
                NeoCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                  shadow: AppShadows.medium(),
                  child: _WeekCalendar(),
                ),

                const SizedBox(height: 28),

                // ── Stats 2-column grid ───────────────────────
                SectionHeader(title: 'Thống kê', icon: PhosphorIcons.chartBar()),
                const SizedBox(height: 12),
                _StatsGrid(streak: streak),

                const SizedBox(height: 28),

                // ── Milestones ────────────────────────────────
                SectionHeader(title: 'Milestones', icon: PhosphorIcons.trophy()),
                const SizedBox(height: 12),
                ...StreakMilestone.allMilestones.asMap().entries.map((e) {
                  final i = e.key;
                  final m = e.value;
                  final reached = streak.currentStreak >= m.days;
                  final rotations = [-1.5, 1.0, -0.8, 1.5, -1.2, 0.9];
                  final rot = reached ? rotations[i % rotations.length] : 0.0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: NeoCard(
                      rotation: rot,
                      padding: const EdgeInsets.all(16),
                      shadow: reached ? AppShadows.medium() : AppShadows.small(),
                      color: reached ? AppColors.secondary : AppColors.card,
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: reached
                                  ? AppColors.secondary
                                  : AppColors.muted,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppColors.border, width: 3),
                              boxShadow: reached
                                  ? AppShadows.small()
                                  : null,
                            ),
                            child: Center(
                              child: PhosphorIcon(
                                reached ? PhosphorIcons.trophy(PhosphorIconsStyle.bold) : PhosphorIcons.lock(PhosphorIconsStyle.bold),
                                size: 26,
                                color: reached ? AppColors.foreground : AppColors.mutedForeground,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  m.label,
                                  style: AppTheme.body(
                                    fontWeight: FontWeight.w800,
                                    color: reached
                                        ? AppColors.foreground
                                        : AppColors.mutedForeground,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${m.days} ngày liên tiếp',
                                  style: AppTheme.body(
                                    fontSize: 13,
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (reached)
                            PhosphorIcon(PhosphorIcons.checkCircle(PhosphorIconsStyle.bold), size: 24, color: AppColors.primary)
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: AppColors.muted,
                                borderRadius: BorderRadius.circular(100),
                                border: Border.all(
                                    color: AppColors.border, width: 2),
                              ),
                              child: Text(
                                '${m.days - streak.currentStreak}d',
                                style: AppTheme.body(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.mutedForeground,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),

                // ── Revive section ────────────────────────────
                if (streak.currentStreak == 0) ...[
                  const SizedBox(height: 16),
                  NeoCard(
                    color: AppColors.accent,
                    borderRadius: 28,
                    rotation: -1.5,
                    shadow: AppShadows.large(),
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        PhosphorIcon(PhosphorIcons.heartBreak(PhosphorIconsStyle.bold), size: 56, color: AppColors.primaryForeground),
                        const SizedBox(height: 12),
                        Text(
                          'Streak đã mất!',
                          style: AppTheme.heading(
                              fontSize: 22,
                              color: AppColors.primaryForeground),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Xem quảng cáo để khôi phục streak ngay hôm nay',
                          style: AppTheme.body(
                              fontSize: 14,
                              color: AppColors.primaryForeground
                                  .withValues(alpha: 0.85)),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        NeoButton(
                          color: AppColors.accent,
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Tính năng Revive sắp có!')),
                            );
                          },
                          child: Center(
                            child: Text(
                              'Revive Streak',
                              style: AppTheme.heading(
                                  fontSize: 16,
                                  color: AppColors.primaryForeground),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Hero Card — dramatic focal point for streak count
// ═══════════════════════════════════════════════════════════════
class _HeroCard extends StatelessWidget {
  final dynamic streak;
  const _HeroCard({required this.streak});

  PhosphorIconData _statusIcon(StreakDayStatus s) => switch (s) {
        StreakDayStatus.passed => PhosphorIcons.checkCircle(PhosphorIconsStyle.bold),
        StreakDayStatus.failed => PhosphorIcons.xCircle(PhosphorIconsStyle.bold),
        StreakDayStatus.revived => PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold),
        StreakDayStatus.pending => PhosphorIcons.hourglass(PhosphorIconsStyle.bold),
        StreakDayStatus.neutral => PhosphorIcons.minus(),
      };

  String _statusLabel(StreakDayStatus s) => switch (s) {
        StreakDayStatus.passed => 'Đạt',
        StreakDayStatus.failed => 'Thất bại',
        StreakDayStatus.revived => 'Đã revive',
        StreakDayStatus.pending => 'Đang chờ',
        StreakDayStatus.neutral => 'Không có task',
      };

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.primary,
      rotation: -1.0,
      shadow: AppShadows.extraLarge(),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
      child: Column(
        children: [
          // Flame + count
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              PhosphorIcon(
                PhosphorIcons.fire(PhosphorIconsStyle.fill),
                size: 64,
                color: AppColors.accent,
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${streak.currentStreak}',
                    style: AppTheme.heading(
                      fontSize: 72,
                      color: AppColors.primaryForeground,
                    ),
                  ),
                  Text(
                    'ngày liên tiếp',
                    style: AppTheme.body(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryForeground.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Best streak badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primaryForeground.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.border, width: 3),
              boxShadow: AppShadows.small(),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(PhosphorIcons.medal(PhosphorIconsStyle.bold), size: 22, color: AppColors.primaryForeground),
                const SizedBox(width: 8),
                Text(
                  'Kỷ lục: ${streak.longestStreak} ngày',
                  style: AppTheme.body(
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryForeground),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Today status pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryForeground.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.border, width: 3),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(_statusIcon(streak.todayStatus), size: 20, color: AppColors.primaryForeground),
                const SizedBox(width: 8),
                Text(
                  'Hôm nay: ${_statusLabel(streak.todayStatus)}',
                  style: AppTheme.body(
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryForeground,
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

// ═══════════════════════════════════════════════════════════════
// Stats 2-column grid of NeoCards
// ═══════════════════════════════════════════════════════════════
class _StatsGrid extends StatelessWidget {
  final dynamic streak;
  const _StatsGrid({required this.streak});

  @override
  Widget build(BuildContext context) {
    // (icon, label, value, bgColor, fgColor)
    final items = [
      (PhosphorIcons.flame(), 'Streak hiện tại', '${streak.currentStreak} ngày',
          AppColors.secondary, AppColors.foreground),
      (PhosphorIcons.medal(), 'Streak dài nhất', '${streak.longestStreak} ngày',
          AppColors.primary, AppColors.primaryForeground),
      (PhosphorIcons.checkCircle(PhosphorIconsStyle.bold), 'Ngày hoàn thành', '25 ngày',
          AppColors.input, AppColors.foreground),
      (PhosphorIcons.sparkle(), 'Tỉ lệ on-time', '87%',
          AppColors.accent, AppColors.primaryForeground),
      (PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold), 'Số lần revive', '1 lần',
          AppColors.muted, AppColors.foreground),
      (PhosphorIcons.calendarDots(), 'Tháng này', '18 ngày',
          AppColors.card, AppColors.foreground),
    ];

    final rotations = [-1.2, 1.5, -0.8, 1.2, -1.5, 0.8];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.35,
      children: items.asMap().entries.map((e) {
        final i = e.key;
        final (icon, label, value, bgColor, fgColor) = e.value;
        return NeoCard(
          rotation: rotations[i],
          shadow: AppShadows.medium(),
          color: bgColor,
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PhosphorIcon(icon, size: 26, color: fgColor),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: AppTheme.heading(
                      fontSize: 20,
                      color: fgColor,
                    ),
                  ),
                  Text(
                    label,
                    style: AppTheme.body(
                      fontSize: 12,
                      color: fgColor.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Week Calendar
// ═══════════════════════════════════════════════════════════════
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
        final isToday = date.day == now.day &&
            date.month == now.month &&
            date.year == now.year;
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
      StreakDayStatus.passed => AppColors.primary,
      StreakDayStatus.failed => AppColors.destructive,
      StreakDayStatus.revived => AppColors.secondary,
      StreakDayStatus.pending => AppColors.accent,
      StreakDayStatus.neutral => AppColors.muted,
    };

    final statusIcon = switch (status) {
      StreakDayStatus.passed => PhosphorIcons.checkCircle(PhosphorIconsStyle.bold),
      StreakDayStatus.failed => PhosphorIcons.xCircle(PhosphorIconsStyle.bold),
      StreakDayStatus.revived => PhosphorIcons.arrowCounterClockwise(PhosphorIconsStyle.bold),
      StreakDayStatus.pending => PhosphorIcons.hourglass(PhosphorIconsStyle.bold),
      StreakDayStatus.neutral => null,
    };

    final bgColor = isToday
        ? AppColors.primary
        : statusColor.withValues(alpha: 0.15);

    final borderWidth = isToday ? 3.5 : 2.5;
    final borderColor = isToday ? AppColors.border : AppColors.border.withValues(alpha: 0.5);

    return Column(
      children: [
        Text(
          label,
          style: AppTheme.body(
            fontSize: 11,
            fontWeight: isToday ? FontWeight.w900 : FontWeight.w600,
            color: isToday ? AppColors.foreground : AppColors.mutedForeground,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: 40,
          height: 48,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: borderWidth),
            boxShadow: isToday ? AppShadows.small() : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$day',
                style: AppTheme.body(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: isToday
                      ? AppColors.primaryForeground
                      : AppColors.foreground,
                ),
              ),
              if (statusIcon != null) ...[
                const SizedBox(height: 2),
                PhosphorIcon(statusIcon!, size: 13, color: isToday ? AppColors.primaryForeground : statusColor),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

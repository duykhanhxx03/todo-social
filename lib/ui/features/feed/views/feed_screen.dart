import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/event.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(feedEventsProvider);
    final friendEvents = events.where((e) => e.ownerId != 'me').toList();
    final myEvents = events.where((e) => e.ownerId == 'me').toList();

    final shownEvents = _selectedTab == 0 ? friendEvents : myEvents;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ── Header ───────────────────────────────────────────
          Container(
            padding: EdgeInsets.fromLTRB(
                16, MediaQuery.of(context).padding.top + 12, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                Text('Feed', style: AppTheme.heading(fontSize: 24)),
                const Spacer(),
                NeoIconButton(
                  size: 44,
                  onTap: () {},
                  child: PhosphorIcon(PhosphorIcons.bell(PhosphorIconsStyle.bold), size: 24),
                ),
              ],
            ),
          ),

          // ── Tab Switcher ─────────────────────────────────────
          Container(
            color: AppColors.card,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                _NeoTab(
                  label: 'Bạn bè',
                  isSelected: _selectedTab == 0,
                  onTap: () => setState(() => _selectedTab = 0),
                ),
                const SizedBox(width: 10),
                _NeoTab(
                  label: 'Của tôi',
                  isSelected: _selectedTab == 1,
                  onTap: () => setState(() => _selectedTab = 1),
                ),
              ],
            ),
          ),

          // ── Feed List ────────────────────────────────────────
          Expanded(
            child: shownEvents.isEmpty
                ? EmptyStateWidget(
                    icon: PhosphorIcons.envelope(),
                    title: 'Chưa có gì ở đây',
                    subtitle:
                        'Khi bạn bè fail hoặc đạt milestone, sự kiện sẽ xuất hiện tại đây',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                    itemCount: shownEvents.length,
                    itemBuilder: (context, index) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: _EventCard(event: shownEvents[index]),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neo Tab Switcher
// ═══════════════════════════════════════════════════════════════
class _NeoTab extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NeoTab({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.card,
            borderRadius: BorderRadius.circular(AppRadius.small),
            border: Border.all(color: AppColors.border, width: 3),
            boxShadow: isSelected ? AppShadows.small() : null,
          ),
          child: Center(
            child: Text(
              label,
              style: AppTheme.body(
                fontWeight: FontWeight.w900,
                color: isSelected
                    ? AppColors.primaryForeground
                    : AppColors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Event Card
// ═══════════════════════════════════════════════════════════════
class _EventCard extends StatelessWidget {
  final AccountabilityEvent event;
  const _EventCard({required this.event});

  // Per-type accent color for left strip
  Color get _accent => switch (event.eventType) {
        EventType.failed => const Color(0xFFEF4444),
        EventType.lateCompleted => const Color(0xFFF59E0B),
        EventType.streakMilestone => const Color(0xFF10B981),
        EventType.successShared => const Color(0xFF64748B),
      };

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return DateFormat('dd/MM/yyyy').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final accent = _accent;

    return GestureDetector(
      onTap: () => context.push('/event/${event.id}'),
      child: NeoCard(
        padding: EdgeInsets.zero,
        shadow: AppShadows.medium(),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.base - 4),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left accent bar — solid
                Container(
                  width: 5,
                  color: accent,
                ),

                // Card body
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    // Author row
                    Row(
                      children: [
                        AppAvatar(
                          displayName: event.ownerDisplayName ?? '?',
                          imageUrl: event.ownerAvatarUrl,
                          radius: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                event.ownerDisplayName ??
                                    event.ownerUsername ??
                                    '',
                                style: AppTheme.body(
                                    fontWeight: FontWeight.w900),
                              ),
                              if (event.ownerUsername != null)
                                Text(
                                  '@${event.ownerUsername}',
                                  style: AppTheme.body(
                                    fontSize: 12,
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        // Time
                        Text(
                          _timeAgo(event.createdAt),
                          style: AppTheme.body(
                            fontSize: 11,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Event content block
                    _ContentBlock(event: event),

                    const SizedBox(height: 12),

                    // Divider
                    Container(
                      height: 2,
                      color: AppColors.border.withValues(alpha: 0.15),
                    ),

                    const SizedBox(height: 10),

                    // Action row
                    _ActionRow(event: event),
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

// ═══════════════════════════════════════════════════════════════
// Event Content Block — card bg + left border accent
// ═══════════════════════════════════════════════════════════════
class _ContentBlock extends StatelessWidget {
  final AccountabilityEvent event;

  const _ContentBlock({required this.event});

  @override
  Widget build(BuildContext context) {
    final displayTitle = event.aliasSnapshot ?? event.titleSnapshot;

    return Container(
        decoration: BoxDecoration(
          color: AppColors.muted,
          borderRadius: BorderRadius.circular(AppRadius.small),
        ),
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: switch (event.eventType) {
            EventType.failed => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '"$displayTitle"',
                            style: AppTheme.body(
                              fontWeight: FontWeight.w900,
                              color: AppColors.foreground,
                            ),
                          ),
                          if (event.failedAtSnapshot != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Hạn: ${DateFormat('HH:mm').format(event.dueAtSnapshot)}  •  Fail lúc: ${DateFormat('HH:mm').format(event.failedAtSnapshot!)}',
                              style: AppTheme.body(
                                fontSize: 12,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ],
                          if (event.lateCompleted) ...[
                            const SizedBox(height: 6),
                            _InlineBadge(
                              icon: PhosphorIcons.alarm(),
                              label: 'Đã hoàn thành muộn',
                              bg: AppColors.secondary,
                              fg: AppColors.foreground,
                            ),
                          ],
                          if (event.streakRevived) ...[
                            const SizedBox(height: 4),
                            _InlineBadge(
                              icon: PhosphorIcons.arrowCounterClockwise(),
                              label: 'Streak đã revive',
                              bg: AppColors.accent,
                              fg: AppColors.primaryForeground,
                            ),
                          ],
                        ],
                      ),
            EventType.lateCompleted => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '"$displayTitle"',
                            style: AppTheme.body(
                              fontWeight: FontWeight.w900,
                              color: AppColors.foreground,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Hoàn thành muộn ${DateFormat('HH:mm').format(event.dueAtSnapshot)}',
                            style: AppTheme.body(
                              fontSize: 12,
                              color: AppColors.mutedForeground,
                            ),
                          ),
                        ],
                      ),
            EventType.streakMilestone => Row(
                        children: [
                          PhosphorIcon(
                            PhosphorIcons.fire(PhosphorIconsStyle.fill),
                            size: 30,
                            color: const Color(0xFFF59E0B),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Đạt ${event.streakAfter} ngày liên tiếp!',
                                  style: AppTheme.heading(
                                      fontSize: 17,
                                      color: AppColors.foreground),
                                ),
                                Text(
                                  event.titleSnapshot,
                                  style: AppTheme.body(
                                    fontSize: 13,
                                    color: AppColors.mutedForeground,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
            EventType.successShared => Row(
                        children: [
                          PhosphorIcon(
                            PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
                            size: 26,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              '"$displayTitle"',
                              style: AppTheme.body(
                                fontWeight: FontWeight.w900,
                                color: AppColors.foreground,
                              ),
                            ),
                          ),
                        ],
                      ),
                  },
        ),
      );
  }
}

// ═══════════════════════════════════════════════════════════════
// Inline badge (inside content block)
// ═══════════════════════════════════════════════════════════════
class _InlineBadge extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _InlineBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.border, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          PhosphorIcon(icon, size: 16),
          const SizedBox(width: 5),
          Text(label,
              style: AppTheme.body(
                  fontSize: 12, fontWeight: FontWeight.w900, color: fg)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Action Row — react + comment, chevron to detail
// ═══════════════════════════════════════════════════════════════
class _ActionRow extends StatelessWidget {
  final AccountabilityEvent event;
  const _ActionRow({required this.event});

  @override
  Widget build(BuildContext context) {
    final totalReactions =
        event.reactionSummary.values.fold(0, (a, b) => a + b);

    return Row(
      children: [
        // React
        GestureDetector(
          onTap: () {},
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(100),
              border:
                  Border.all(color: AppColors.border, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(
                  PhosphorIcons.smiley(PhosphorIconsStyle.bold),
                  size: 17,
                  color: AppColors.foreground,
                ),
                if (totalReactions > 0) ...
                  [
                    const SizedBox(width: 5),
                    Text(
                      '$totalReactions',
                      style: AppTheme.body(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: AppColors.foreground,
                      ),
                    ),
                  ],
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        // Comment
        GestureDetector(
          onTap: () => context.push('/event/${event.id}'),
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(100),
              border:
                  Border.all(color: AppColors.border, width: 2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                PhosphorIcon(
                  PhosphorIcons.chatCircle(PhosphorIconsStyle.bold),
                  size: 17,
                  color: AppColors.foreground,
                ),
                const SizedBox(width: 5),
                Text(
                  event.commentCount > 0
                      ? '${event.commentCount}'
                      : 'Bình luận',
                  style: AppTheme.body(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: AppColors.foreground,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        // Chevron to detail — card is tappable but this gives explicit affordance
        GestureDetector(
          onTap: () => context.push('/event/${event.id}'),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: AppColors.muted,
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: PhosphorIcon(
              PhosphorIcons.caretRight(PhosphorIconsStyle.bold),
              size: 14,
              color: AppColors.foreground,
            ),
          ),
        ),
      ],
    );
  }
}

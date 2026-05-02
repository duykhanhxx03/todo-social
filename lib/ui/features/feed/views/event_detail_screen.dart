import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/event.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class EventDetailScreen extends ConsumerWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(feedEventsProvider);
    final event = events.where((e) => e.id == eventId).firstOrNull;

    if (event == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: EmptyStateWidget(
                icon: PhosphorIcons.question(),
                title: 'Không tìm thấy sự kiện',
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
              children: [
                _AuthorRow(event: event),
                const SizedBox(height: 16),
                _TaskBlock(event: event),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Reactions',
                  icon: PhosphorIcons.smiley(),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    ReactionButton(
                      icon: PhosphorIcons.barbell(),
                      label: 'Cố lên',
                      count: event.reactionSummary[ReactionCode.support] ?? 0,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    ReactionButton(
                      icon: PhosphorIcons.heart(),
                      label: 'Đồng cảm',
                      count: event.reactionSummary[ReactionCode.empathy] ?? 0,
                      onTap: () {},
                    ),
                    const SizedBox(width: 8),
                    ReactionButton(
                      icon: PhosphorIcons.eye(),
                      label: 'Theo dõi',
                      count: event.reactionSummary[ReactionCode.watching] ?? 0,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SectionHeader(
                  title: 'Bình luận (${event.commentCount})',
                  icon: PhosphorIcons.chatCircle(),
                ),
                const SizedBox(height: 10),
                const _CommentItem(
                  displayName: 'Minh Trần',
                  content: 'Cố lên bạn! Mai lại phấn đấu nhé',
                  timeAgo: '2 giờ trước',
                ),
                const _CommentItem(
                  displayName: 'Hương Lê',
                  content: 'Tôi cũng gần fail hôm nay, hiểu cảm giác',
                  timeAgo: '1 giờ trước',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Expanded(child: NeoTextField(hintText: 'Viết bình luận...')),
                    const SizedBox(width: 8),
                    NeoIconButton(
                      size: 44,
                      onTap: () {},
                      color: AppColors.primary,
                      child: PhosphorIcon(
                        PhosphorIcons.paperPlaneTilt(PhosphorIconsStyle.bold),
                        size: 20,
                        color: AppColors.primaryForeground,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, MediaQuery.of(context).padding.top + 12, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(bottom: BorderSide(color: AppColors.border, width: 4)),
      ),
      child: Row(
        children: [
          NeoIconButton(
            size: 44,
            onTap: () => context.pop(),
            child: PhosphorIcon(
                PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Chi tiết', style: AppTheme.heading(fontSize: 24)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Author row
// ═══════════════════════════════════════════════════════════════
class _AuthorRow extends StatelessWidget {
  final AccountabilityEvent event;
  const _AuthorRow({required this.event});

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
    return Row(
      children: [
        AppAvatar(
          displayName: event.ownerDisplayName ?? '?',
          imageUrl: event.ownerAvatarUrl,
          radius: 22,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                event.ownerDisplayName ?? event.ownerUsername ?? '',
                style: AppTheme.body(fontWeight: FontWeight.w900),
              ),
              if (event.ownerUsername != null)
                Text(
                  '@${event.ownerUsername}',
                  style: AppTheme.body(
                      fontSize: 12, color: AppColors.mutedForeground),
                ),
            ],
          ),
        ),
        Text(
          _timeAgo(event.createdAt),
          style: AppTheme.body(fontSize: 12, color: AppColors.mutedForeground),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Task content block
// ═══════════════════════════════════════════════════════════════
class _TaskBlock extends StatelessWidget {
  final AccountabilityEvent event;
  const _TaskBlock({required this.event});

  Color get _accent => switch (event.eventType) {
        EventType.failed => AppColors.destructive,
        EventType.lateCompleted => AppColors.secondary,
        EventType.streakMilestone => AppColors.primary,
        EventType.successShared => const Color(0xFF64748B),
      };

  PhosphorIconData get _typeIcon => switch (event.eventType) {
        EventType.failed =>
          PhosphorIcons.xCircle(PhosphorIconsStyle.bold),
        EventType.lateCompleted =>
          PhosphorIcons.clockCounterClockwise(PhosphorIconsStyle.bold),
        EventType.streakMilestone =>
          PhosphorIcons.fire(PhosphorIconsStyle.fill),
        EventType.successShared =>
          PhosphorIcons.checkCircle(PhosphorIconsStyle.fill),
      };

  String get _typeLabel => switch (event.eventType) {
        EventType.failed => 'Đã fail',
        EventType.lateCompleted => 'Hoàn thành muộn',
        EventType.streakMilestone => 'Streak milestone',
        EventType.successShared => 'Hoàn thành',
      };

  @override
  Widget build(BuildContext context) {
    final displayTitle = event.aliasSnapshot ?? event.titleSnapshot;
    final accent = _accent;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppRadius.base),
        border: Border.all(color: AppColors.border, width: 3),
        boxShadow: AppShadows.medium(),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.base - 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Colored type header
            Container(
              color: accent,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  PhosphorIcon(_typeIcon, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    _typeLabel,
                    style: AppTheme.body(
                        fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ],
              ),
            ),
            // Task content
            Padding(
              padding: const EdgeInsets.all(16),
              child: _buildContent(displayTitle),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(String displayTitle) {
    switch (event.eventType) {
      case EventType.failed:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(displayTitle, style: AppTheme.heading(fontSize: 18)),
            const SizedBox(height: 8),
            _InfoRow(
              icon: PhosphorIcons.clock(PhosphorIconsStyle.bold),
              label: 'Hạn',
              value: DateFormat('HH:mm, dd/MM').format(event.dueAtSnapshot),
              color: AppColors.mutedForeground,
            ),
            if (event.failedAtSnapshot != null) ...[
              const SizedBox(height: 4),
              _InfoRow(
                icon: PhosphorIcons.xCircle(PhosphorIconsStyle.bold),
                label: 'Fail lúc',
                value: DateFormat('HH:mm, dd/MM').format(event.failedAtSnapshot!),
                color: AppColors.destructive,
              ),
            ],
          ],
        );
      case EventType.lateCompleted:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(displayTitle, style: AppTheme.heading(fontSize: 18)),
            const SizedBox(height: 8),
            _InfoRow(
              icon: PhosphorIcons.clock(PhosphorIconsStyle.bold),
              label: 'Hạn',
              value: DateFormat('HH:mm, dd/MM').format(event.dueAtSnapshot),
              color: AppColors.mutedForeground,
            ),
          ],
        );
      case EventType.streakMilestone:
        return Row(
          children: [
            PhosphorIcon(
              PhosphorIcons.fire(PhosphorIconsStyle.fill),
              size: 40,
              color: AppColors.secondary,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${event.streakAfter} ngày liên tiếp!',
                    style: AppTheme.heading(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    event.titleSnapshot,
                    style: AppTheme.body(color: AppColors.mutedForeground),
                  ),
                ],
              ),
            ),
          ],
        );
      case EventType.successShared:
        return Text(displayTitle, style: AppTheme.heading(fontSize: 18));
    }
  }
}

// ═══════════════════════════════════════════════════════════════
// Info row helper
// ═══════════════════════════════════════════════════════════════
class _InfoRow extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(icon, size: 14, color: color),
        const SizedBox(width: 5),
        Text(
          '$label: ',
          style: AppTheme.body(
              fontSize: 13, color: color, fontWeight: FontWeight.w700),
        ),
        Text(
          value,
          style: AppTheme.body(
              fontSize: 13, color: color, fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Comment item
// ═══════════════════════════════════════════════════════════════
class _CommentItem extends StatelessWidget {
  final String displayName;
  final String content;
  final String timeAgo;

  const _CommentItem({
    required this.displayName,
    required this.content,
    required this.timeAgo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppAvatar(displayName: displayName, radius: 16),
          const SizedBox(width: 10),
          Expanded(
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
              decoration: BoxDecoration(
                color: AppColors.muted,
                borderRadius: BorderRadius.circular(AppRadius.small),
                border: Border.all(
                    color: AppColors.border.withValues(alpha: 0.3),
                    width: 1.5),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        displayName,
                        style: AppTheme.body(
                            fontWeight: FontWeight.w900, fontSize: 13),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeAgo,
                        style: AppTheme.body(
                            fontSize: 11,
                            color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(content, style: AppTheme.body(fontSize: 14)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

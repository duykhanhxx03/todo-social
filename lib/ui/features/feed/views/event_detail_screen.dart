import 'package:flutter/material.dart';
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
            _NeoHeader(context, title: 'Chi tiết Event', showBack: true),
            const Expanded(
              child: EmptyStateWidget(
                emoji: '❓',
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
          _NeoHeader(context, title: 'Chi tiết Event', showBack: true),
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
                          AppAvatar(
                            displayName: event.ownerDisplayName ?? '?',
                            imageUrl: event.ownerAvatarUrl,
                            radius: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(event.ownerDisplayName ?? '',
                                    style: AppTheme.body(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16)),
                                Text('@${event.ownerUsername ?? ''}',
                                    style: AppTheme.body(
                                        fontSize: 13,
                                        color: AppColors.mutedForeground)),
                              ],
                            ),
                          ),
                          Text(
                            DateFormat('dd/MM HH:mm').format(event.createdAt),
                            style: AppTheme.body(
                                fontSize: 12, color: AppColors.mutedForeground),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      if (event.eventType == EventType.failed) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                AppColors.destructive.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppRadius.small),
                            border: Border.all(
                                color: AppColors.border, width: 3),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Text('❌',
                                      style: TextStyle(fontSize: 20)),
                                  const SizedBox(width: 8),
                                  Text('Task thất bại',
                                      style: AppTheme.heading(
                                          fontSize: 16,
                                          color: AppColors.destructive)),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                event.aliasSnapshot ?? event.titleSnapshot,
                                style: AppTheme.heading(fontSize: 18),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Hạn: ${DateFormat('HH:mm dd/MM').format(event.dueAtSnapshot)}',
                                style: AppTheme.body(
                                    color: AppColors.mutedForeground),
                              ),
                              if (event.failedAtSnapshot != null)
                                Text(
                                  'Fail lúc: ${DateFormat('HH:mm dd/MM').format(event.failedAtSnapshot!)}',
                                  style: AppTheme.body(
                                      color: AppColors.destructive),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (event.eventType == EventType.streakMilestone) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.accent.withValues(alpha: 0.1),
                            borderRadius:
                                BorderRadius.circular(AppRadius.small),
                            border: Border.all(
                                color: AppColors.border, width: 3),
                          ),
                          child: Column(
                            children: [
                              const Text('🔥',
                                  style: TextStyle(fontSize: 48)),
                              const SizedBox(height: 8),
                              Text(event.titleSnapshot,
                                  style: AppTheme.heading(fontSize: 20)),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          const Text('🔥', style: TextStyle(fontSize: 18)),
                          const SizedBox(width: 4),
                          Text(
                            'Streak: ${event.streakBefore} → ${event.streakAfter}',
                            style: AppTheme.body(fontWeight: FontWeight.w800),
                          ),
                          if (event.streakRevived) ...[
                            const SizedBox(width: 8),
                            const StatusBadge(
                                label: 'Revived',
                                color: Color(0xFFFF6B6B)),
                          ],
                          if (event.lateCompleted) ...[
                            const SizedBox(width: 8),
                            const StatusBadge(
                                label: 'Hoàn thành muộn',
                                color: Colors.orange),
                          ],
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                SectionHeader(title: 'Reactions', emoji: '💬'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ReactionButton(
                      emoji: '💪',
                      label: 'Cố lên',
                      count: event.reactionSummary[ReactionCode.support] ?? 0,
                      onTap: () {},
                    ),
                    ReactionButton(
                      emoji: '❤️',
                      label: 'Đồng cảm',
                      count: event.reactionSummary[ReactionCode.empathy] ?? 0,
                      onTap: () {},
                    ),
                    ReactionButton(
                      emoji: '👀',
                      label: 'Theo dõi',
                      count: event.reactionSummary[ReactionCode.watching] ?? 0,
                      onTap: () {},
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SectionHeader(
                    title: 'Bình luận (${event.commentCount})', emoji: '📝'),
                _CommentItem(
                  displayName: 'Minh Trần',
                  content: 'Cố lên bạn! Mai lại phấn đấu 💪',
                  timeAgo: '2 giờ trước',
                ),
                _CommentItem(
                  displayName: 'Hương Lê',
                  content: 'Tôi cũng gần fail hôm nay, hiểu cảm giác 😅',
                  timeAgo: '1 giờ trước',
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: NeoTextField(
                        hintText: 'Viết bình luận...',
                      ),
                    ),
                    const SizedBox(width: 8),
                    NeoIconButton(
                      onTap: () {},
                      color: AppColors.primary,
                      child: const Text('📤',
                          style: TextStyle(fontSize: 20)),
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

  Widget _NeoHeader(BuildContext context,
      {required String title, bool showBack = false}) {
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
          if (showBack) ...[
            NeoIconButton(
              size: 40,
              onTap: () => context.pop(),
              child: const Text('←',
                  style: TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
              child: Text(title, style: AppTheme.heading(fontSize: 24))),
        ],
      ),
    );
  }
}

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
      padding: const EdgeInsets.only(bottom: 12),
      child: NeoCard(
        padding: const EdgeInsets.all(12),
        borderWidth: 3,
        shadow: AppShadows.small(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppAvatar(displayName: displayName, radius: 16),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(displayName,
                          style: AppTheme.body(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                      const SizedBox(width: 8),
                      Text(timeAgo,
                          style: AppTheme.body(
                              fontSize: 11,
                              color: AppColors.mutedForeground)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(content, style: AppTheme.body(fontSize: 14)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

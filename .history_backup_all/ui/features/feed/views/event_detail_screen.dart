import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/event.dart';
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
        appBar: AppBar(title: const Text('Chi tiết Event')),
        body: const EmptyStateWidget(
          icon: Icons.error_outline,
          title: 'Không tìm thấy sự kiện',
        ),
      );
    }

    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chi tiết Event'),
        actions: [
          PopupMenuButton(
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'report',
                child: Text('Báo cáo'),
              ),
              const PopupMenuItem(
                value: 'mute',
                child: Text('Tắt thông báo'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Event card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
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
                            Text(
                              event.ownerDisplayName ?? '',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '@${event.ownerUsername ?? ''}',
                              style: TextStyle(
                                fontSize: 13,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        DateFormat('dd/MM HH:mm').format(event.createdAt),
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Event info
                  if (event.eventType == EventType.failed) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: colorScheme.errorContainer.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.cancel, color: colorScheme.error),
                              const SizedBox(width: 8),
                              Text(
                                'Task thất bại',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.error,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            event.aliasSnapshot ?? event.titleSnapshot,
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Hạn: ${DateFormat('HH:mm dd/MM').format(event.dueAtSnapshot)}',
                            style: TextStyle(color: colorScheme.onSurfaceVariant),
                          ),
                          if (event.failedAtSnapshot != null)
                            Text(
                              'Fail lúc: ${DateFormat('HH:mm dd/MM').format(event.failedAtSnapshot!)}',
                              style: TextStyle(color: colorScheme.error),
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
                        color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.local_fire_department,
                            size: 48,
                            color: Color(0xFFFF6B6B),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            event.titleSnapshot,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Streak impact
                  Row(
                    children: [
                      const Icon(Icons.local_fire_department,
                          size: 18, color: Color(0xFFFF6B6B)),
                      const SizedBox(width: 4),
                      Text(
                        'Streak: ${event.streakBefore} → ${event.streakAfter}',
                        style: const TextStyle(fontWeight: FontWeight.w500),
                      ),
                      if (event.streakRevived) ...[
                        const SizedBox(width: 8),
                        const StatusBadge(
                          label: 'Revived',
                          color: Color(0xFFFF6B6B),
                        ),
                      ],
                      if (event.lateCompleted) ...[
                        const SizedBox(width: 8),
                        const StatusBadge(
                          label: 'Hoàn thành muộn',
                          color: Colors.orange,
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Reactions section
          Text(
            'Reactions',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 12),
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

          // Comments section
          Row(
            children: [
              Text(
                'Bình luận (${event.commentCount})',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Mock comments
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

          // Comment input
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Viết bình luận...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: () {},
                icon: const Icon(Icons.send),
              ),
            ],
          ),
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
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      timeAgo,
                      style: TextStyle(
                        fontSize: 11,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(content, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

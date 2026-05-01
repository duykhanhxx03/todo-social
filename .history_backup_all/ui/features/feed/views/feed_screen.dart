import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/event.dart';
import '../../../core/widgets.dart';

class FeedScreen extends ConsumerStatefulWidget {
  const FeedScreen({super.key});

  @override
  ConsumerState<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends ConsumerState<FeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final events = ref.watch(feedEventsProvider);
    final friendEvents = events.where((e) => e.ownerId != 'me').toList();
    final myEvents = events.where((e) => e.ownerId == 'me').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feed'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Bạn bè'),
            Tab(text: 'Của tôi'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _EventList(events: friendEvents),
          _EventList(events: myEvents),
        ],
      ),
    );
  }
}

class _EventList extends StatelessWidget {
  final List<AccountabilityEvent> events;

  const _EventList({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const EmptyStateWidget(
        icon: Icons.dynamic_feed_outlined,
        title: 'Chưa có sự kiện nào',
        subtitle: 'Khi bạn hoặc bạn bè fail task, events sẽ xuất hiện ở đây',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: _EventCard(event: events[index]),
        );
      },
    );
  }
}

class _EventCard extends StatelessWidget {
  final AccountabilityEvent event;

  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      child: InkWell(
        onTap: () => context.push('/event/${event.id}'),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  AppAvatar(
                    displayName: event.ownerDisplayName ?? '?',
                    imageUrl: event.ownerAvatarUrl,
                    radius: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          event.ownerDisplayName ?? event.ownerUsername ?? '',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          _timeAgo(event.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _eventTypeBadge(context),
                ],
              ),
              const SizedBox(height: 12),

              // Event content
              _buildEventContent(context),

              // Streak impact
              if (event.eventType == EventType.failed) ...[
                const SizedBox(height: 12),
                _StreakImpact(event: event),
              ],

              // Reactions
              if (event.reactionSummary.isNotEmpty) ...[
                const SizedBox(height: 12),
                _ReactionSummary(reactions: event.reactionSummary),
              ],

              // Footer
              const SizedBox(height: 12),
              Row(
                children: [
                  _ActionButton(
                    icon: Icons.thumb_up_outlined,
                    label: 'React',
                    onTap: () {},
                  ),
                  const SizedBox(width: 16),
                  _ActionButton(
                    icon: Icons.comment_outlined,
                    label: '${event.commentCount} bình luận',
                    onTap: () => context.push('/event/${event.id}'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _eventTypeBadge(BuildContext context) {
    final (color, label, icon) = switch (event.eventType) {
      EventType.failed => (
          Theme.of(context).colorScheme.error,
          'Fail',
          Icons.close,
        ),
      EventType.lateCompleted => (
          Colors.orange,
          'Muộn',
          Icons.access_time,
        ),
      EventType.streakMilestone => (
          const Color(0xFFFF6B6B),
          'Milestone',
          Icons.local_fire_department,
        ),
      EventType.successShared => (
          Colors.green,
          'Thành công',
          Icons.check,
        ),
    };
    return StatusBadge(label: label, color: color, icon: icon);
  }

  Widget _buildEventContent(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final displayTitle =
        event.aliasSnapshot ?? event.titleSnapshot;

    switch (event.eventType) {
      case EventType.failed:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(Icons.cancel, color: colorScheme.error, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Đã fail "$displayTitle"',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    if (event.failedAtSnapshot != null)
                      Text(
                        'Hạn: ${DateFormat('HH:mm').format(event.dueAtSnapshot)} • Fail: ${DateFormat('HH:mm').format(event.failedAtSnapshot!)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    if (event.lateCompleted)
                      const StatusBadge(
                        label: 'Đã hoàn thành muộn',
                        color: Colors.orange,
                        icon: Icons.check,
                      ),
                    if (event.streakRevived)
                      const StatusBadge(
                        label: 'Streak đã revive',
                        color: Color(0xFFFF6B6B),
                        icon: Icons.local_fire_department,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      case EventType.streakMilestone:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFFF6B6B).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              const Icon(Icons.local_fire_department,
                  color: Color(0xFFFF6B6B), size: 28),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '🔥 ${event.titleSnapshot}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        );
      default:
        return Text(displayTitle);
    }
  }

  String _timeAgo(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return DateFormat('dd/MM/yyyy').format(dateTime);
  }
}

class _StreakImpact extends StatelessWidget {
  final AccountabilityEvent event;

  const _StreakImpact({required this.event});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.local_fire_department, size: 16, color: Color(0xFFFF6B6B)),
        const SizedBox(width: 4),
        Text(
          'Streak: ${event.streakBefore} → ${event.streakAfter}',
          style: TextStyle(
            fontSize: 13,
            color: Theme.of(context).colorScheme.error,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ReactionSummary extends StatelessWidget {
  final Map<ReactionCode, int> reactions;

  const _ReactionSummary({required this.reactions});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: reactions.entries.map((entry) {
        final (emoji, label) = switch (entry.key) {
          ReactionCode.support => ('💪', 'Cố lên'),
          ReactionCode.empathy => ('❤️', 'Đồng cảm'),
          ReactionCode.watching => ('👀', 'Theo dõi'),
        };
        return ReactionButton(
          emoji: emoji,
          label: label,
          count: entry.value,
          onTap: () {},
        );
      }).toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

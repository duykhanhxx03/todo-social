import 'package:flutter/material.dart';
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

class _FeedScreenState extends ConsumerState<FeedScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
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
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('📰', style: TextStyle(fontSize: 28)),
                    const SizedBox(width: 10),
                    Text('Feed', style: AppTheme.heading(fontSize: 28)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _NeoTab(
                      label: '👥 Bạn bè',
                      isSelected: _selectedTab == 0,
                      onTap: () => _tabController.animateTo(0),
                    ),
                    const SizedBox(width: 8),
                    _NeoTab(
                      label: '🙋 Của tôi',
                      isSelected: _selectedTab == 1,
                      onTap: () => _tabController.animateTo(1),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _EventList(events: friendEvents),
                _EventList(events: myEvents),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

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
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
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
                fontWeight: FontWeight.w800,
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

class _EventList extends StatelessWidget {
  final List<AccountabilityEvent> events;
  const _EventList({required this.events});

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) {
      return const EmptyStateWidget(
        emoji: '📰',
        title: 'Chưa có sự kiện nào',
        subtitle: 'Khi bạn hoặc bạn bè fail task, events sẽ xuất hiện ở đây',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: events.length,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: _EventCard(event: events[index]),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final AccountabilityEvent event;
  const _EventCard({required this.event});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/event/${event.id}'),
      child: NeoCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
                        style: AppTheme.body(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _timeAgo(event.createdAt),
                        style: AppTheme.body(
                            fontSize: 12, color: AppColors.mutedForeground),
                      ),
                    ],
                  ),
                ),
                _eventTypeBadge(),
              ],
            ),
            const SizedBox(height: 12),
            _buildEventContent(context),
            if (event.eventType == EventType.failed) ...[
              const SizedBox(height: 12),
              _StreakImpact(event: event),
            ],
            if (event.reactionSummary.isNotEmpty) ...[
              const SizedBox(height: 12),
              _ReactionSummary(reactions: event.reactionSummary),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                _ActionButton(emoji: '👍', label: 'React', onTap: () {}),
                const SizedBox(width: 16),
                _ActionButton(
                  emoji: '💬',
                  label: '${event.commentCount} bình luận',
                  onTap: () => context.push('/event/${event.id}'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _eventTypeBadge() {
    final (color, label, icon) = switch (event.eventType) {
      EventType.failed => (AppColors.destructive, 'Fail', Icons.close),
      EventType.lateCompleted => (Colors.orange, 'Muộn', Icons.access_time),
      EventType.streakMilestone => (
        AppColors.accent,
        'Milestone',
        Icons.local_fire_department
      ),
      EventType.successShared => (AppColors.primary, 'Thành công', Icons.check),
    };
    return StatusBadge(label: label, color: color, icon: icon);
  }

  Widget _buildEventContent(BuildContext context) {
    final displayTitle = event.aliasSnapshot ?? event.titleSnapshot;
    switch (event.eventType) {
      case EventType.failed:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.destructive.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.small),
            border: Border.all(color: AppColors.border, width: 3),
          ),
          child: Row(
            children: [
              const Text('❌', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Đã fail "$displayTitle"',
                        style: AppTheme.body(fontWeight: FontWeight.w800)),
                    if (event.failedAtSnapshot != null)
                      Text(
                        'Hạn: ${DateFormat('HH:mm').format(event.dueAtSnapshot)} • Fail: ${DateFormat('HH:mm').format(event.failedAtSnapshot!)}',
                        style: AppTheme.body(
                            fontSize: 12, color: AppColors.mutedForeground),
                      ),
                    if (event.lateCompleted)
                      const StatusBadge(
                          label: 'Đã hoàn thành muộn',
                          color: Colors.orange,
                          icon: Icons.check),
                    if (event.streakRevived)
                      const StatusBadge(
                          label: 'Streak đã revive',
                          color: Color(0xFFFF6B6B),
                          icon: Icons.local_fire_department),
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
            color: AppColors.accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.small),
            border: Border.all(color: AppColors.border, width: 3),
          ),
          child: Row(
            children: [
              const Text('🔥', style: TextStyle(fontSize: 28)),
              const SizedBox(width: 8),
              Expanded(
                child: Text('🔥 ${event.titleSnapshot}',
                    style: AppTheme.heading(fontSize: 16)),
              ),
            ],
          ),
        );
      default:
        return Text(displayTitle, style: AppTheme.body());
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
        const Text('🔥', style: TextStyle(fontSize: 16)),
        const SizedBox(width: 4),
        Text(
          'Streak: ${event.streakBefore} → ${event.streakAfter}',
          style: AppTheme.body(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.destructive),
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
            emoji: emoji, label: label, count: entry.value, onTap: () {});
      }).toList(),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String emoji;
  final String label;
  final VoidCallback onTap;
  const _ActionButton(
      {required this.emoji, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(emoji, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 4),
          Text(label,
              style: AppTheme.body(
                  fontSize: 13, color: AppColors.mutedForeground)),
        ],
      ),
    );
  }
}

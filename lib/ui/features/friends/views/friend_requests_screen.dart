import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/friend.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class FriendRequestsScreen extends ConsumerStatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  ConsumerState<FriendRequestsScreen> createState() =>
      _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends ConsumerState<FriendRequestsScreen>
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
    final requests = ref.watch(friendRequestsProvider);
    final incoming = requests.where((r) => r.receiverId == 'me').toList();
    final outgoing = requests.where((r) => r.senderId == 'me').toList();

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
                    NeoIconButton(
                      size: 40,
                      onTap: () => context.pop(),
                      child: const Text('←',
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text('Lời mời kết bạn',
                          style: AppTheme.heading(fontSize: 22)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _tabController.animateTo(0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 0
                                ? AppColors.primary
                                : AppColors.card,
                            borderRadius:
                                BorderRadius.circular(AppRadius.small),
                            border: Border.all(
                                color: AppColors.border, width: 3),
                            boxShadow:
                                _selectedTab == 0 ? AppShadows.small() : null,
                          ),
                          child: Center(
                            child: Text(
                              '📩 Nhận được',
                              style: AppTheme.body(
                                fontWeight: FontWeight.w800,
                                color: _selectedTab == 0
                                    ? AppColors.primaryForeground
                                    : AppColors.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _tabController.animateTo(1),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _selectedTab == 1
                                ? AppColors.primary
                                : AppColors.card,
                            borderRadius:
                                BorderRadius.circular(AppRadius.small),
                            border: Border.all(
                                color: AppColors.border, width: 3),
                            boxShadow:
                                _selectedTab == 1 ? AppShadows.small() : null,
                          ),
                          child: Center(
                            child: Text(
                              '📤 Đã gửi',
                              style: AppTheme.body(
                                fontWeight: FontWeight.w800,
                                color: _selectedTab == 1
                                    ? AppColors.primaryForeground
                                    : AppColors.foreground,
                              ),
                            ),
                          ),
                        ),
                      ),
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
                _RequestList(
                  requests: incoming,
                  isIncoming: true,
                  onAccept: (id) {
                    final currentRequests = ref.read(friendRequestsProvider);
                    ref.read(friendRequestsProvider.notifier).state =
                        currentRequests.where((r) => r.id != id).toList();
                    final request =
                        currentRequests.firstWhere((r) => r.id == id);
                    final currentFriends = ref.read(friendsProvider);
                    ref.read(friendsProvider.notifier).state = [
                      ...currentFriends,
                      Friendship(
                        id: 'f_${DateTime.now().millisecondsSinceEpoch}',
                        userAId: 'me',
                        userBId: request.senderId,
                        createdAt: DateTime.now(),
                        friendDisplayName: request.senderDisplayName,
                        friendUsername: request.senderUsername,
                        friendAvatarUrl: request.senderAvatarUrl,
                      ),
                    ];
                  },
                  onDecline: (id) {
                    final currentRequests = ref.read(friendRequestsProvider);
                    ref.read(friendRequestsProvider.notifier).state =
                        currentRequests.where((r) => r.id != id).toList();
                  },
                ),
                _RequestList(
                  requests: outgoing,
                  isIncoming: false,
                  onCancel: (id) {
                    final currentRequests = ref.read(friendRequestsProvider);
                    ref.read(friendRequestsProvider.notifier).state =
                        currentRequests.where((r) => r.id != id).toList();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestList extends StatelessWidget {
  final List<FriendRequest> requests;
  final bool isIncoming;
  final void Function(String id)? onAccept;
  final void Function(String id)? onDecline;
  final void Function(String id)? onCancel;

  const _RequestList({
    required this.requests,
    required this.isIncoming,
    this.onAccept,
    this.onDecline,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    if (requests.isEmpty) {
      return EmptyStateWidget(
        emoji: isIncoming ? '📩' : '📤',
        title: isIncoming ? 'Không có lời mời nào' : 'Chưa gửi lời mời nào',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        final displayName =
            isIncoming ? request.senderDisplayName : request.receiverDisplayName;
        final username =
            isIncoming ? request.senderUsername : request.receiverUsername;
        final avatarUrl =
            isIncoming ? request.senderAvatarUrl : request.receiverAvatarUrl;

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: NeoCard(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AppAvatar(
                  displayName: displayName ?? '?',
                  imageUrl: avatarUrl,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(displayName ?? '',
                          style: AppTheme.body(fontWeight: FontWeight.w800)),
                      Text('@${username ?? ''}',
                          style: AppTheme.body(
                              fontSize: 13,
                              color: AppColors.mutedForeground)),
                    ],
                  ),
                ),
                if (isIncoming) ...[
                  NeoIconButton(
                    size: 36,
                    color: AppColors.destructive.withValues(alpha: 0.2),
                    onTap: () => onDecline?.call(request.id),
                    child: const Text('✕',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 8),
                  NeoButton(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    onTap: () => onAccept?.call(request.id),
                    child: Text('Chấp nhận',
                        style: AppTheme.body(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryForeground)),
                  ),
                ] else
                  NeoButton(
                    color: AppColors.muted,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    onTap: () => onCancel?.call(request.id),
                    child: Text('Hủy',
                        style: AppTheme.body(
                            fontSize: 13, fontWeight: FontWeight.w800)),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friends = ref.watch(friendsProvider);
    final requests = ref.watch(friendRequestsProvider);
    final pendingCount = requests.where((r) => r.receiverId == 'me').length;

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
            child: Row(
              children: [
                const Text('👥', style: TextStyle(fontSize: 28)),
                const SizedBox(width: 10),
                Expanded(
                    child:
                        Text('Bạn bè', style: AppTheme.heading(fontSize: 24))),
                NeoIconButton(
                  size: 40,
                  onTap: () => context.push('/friends/search'),
                  child: const Text('🔍', style: TextStyle(fontSize: 18)),
                ),
                const SizedBox(width: 8),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    NeoIconButton(
                      size: 40,
                      onTap: () => context.push('/friends/requests'),
                      child:
                          const Text('📩', style: TextStyle(fontSize: 18)),
                    ),
                    if (pendingCount > 0)
                      Positioned(
                        right: -4,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.destructive,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.border, width: 2),
                          ),
                          child: Text('$pendingCount',
                              style: AppTheme.body(
                                  fontSize: 10,
                                  color: AppColors.primaryForeground)),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: friends.isEmpty
                ? EmptyStateWidget(
                    emoji: '👥',
                    title: 'Chưa có bạn bè',
                    subtitle:
                        'Tìm và kết bạn để bắt đầu accountability',
                    action: NeoButton(
                      onTap: () => context.push('/friends/search'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('🔍',
                              style: TextStyle(fontSize: 16)),
                          const SizedBox(width: 8),
                          Text('Tìm bạn bè',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.primaryForeground)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: friends.length,
                    itemBuilder: (context, index) {
                      final friend = friends[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: NeoCard(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              AppAvatar(
                                displayName:
                                    friend.friendDisplayName ?? '?',
                                imageUrl: friend.friendAvatarUrl,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(friend.friendDisplayName ?? '',
                                        style: AppTheme.body(
                                            fontWeight: FontWeight.w800)),
                                    Text(
                                        '@${friend.friendUsername ?? ''}',
                                        style: AppTheme.body(
                                            fontSize: 13,
                                            color: AppColors
                                                .mutedForeground)),
                                  ],
                                ),
                              ),
                              PopupMenuButton(
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'mute',
                                    child: ListTile(
                                      leading: Icon(
                                          Icons
                                              .notifications_off_outlined),
                                      title: Text('Tắt thông báo'),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'unfriend',
                                    child: ListTile(
                                      leading:
                                          Icon(Icons.person_remove),
                                      title: Text('Hủy kết bạn'),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'block',
                                    child: ListTile(
                                      leading: Icon(Icons.block,
                                          color: Colors.red),
                                      title: Text('Chặn',
                                          style: TextStyle(
                                              color: Colors.red)),
                                      contentPadding: EdgeInsets.zero,
                                    ),
                                  ),
                                ],
                                onSelected: (value) {
                                  if (value == 'unfriend') {
                                    _showUnfriendDialog(
                                        context,
                                        ref,
                                        friend.id,
                                        friend.friendDisplayName ??
                                            '');
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showUnfriendDialog(
      BuildContext context, WidgetRef ref, String friendId, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Hủy kết bạn?', style: AppTheme.heading(fontSize: 20)),
        content:
            Text('Bạn có chắc muốn hủy kết bạn với $name?',
                style: AppTheme.body()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Hủy', style: AppTheme.body(color: AppColors.mutedForeground)),
          ),
          NeoButton(
            color: AppColors.destructive,
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            onTap: () {
              final currentFriends = ref.read(friendsProvider);
              ref.read(friendsProvider.notifier).state =
                  currentFriends.where((f) => f.id != friendId).toList();
              Navigator.pop(ctx);
            },
            child: Text('Xác nhận',
                style: AppTheme.body(
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryForeground)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../core/widgets.dart';

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final friends = ref.watch(friendsProvider);
    final requests = ref.watch(friendRequestsProvider);
    final pendingCount =
        requests.where((r) => r.receiverId == 'me').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Bạn bè'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_search),
            onPressed: () => context.push('/friends/search'),
          ),
          if (pendingCount > 0)
            IconButton(
              icon: Badge(
                label: Text('$pendingCount'),
                child: const Icon(Icons.person_add),
              ),
              onPressed: () => context.push('/friends/requests'),
            )
          else
            IconButton(
              icon: const Icon(Icons.person_add_outlined),
              onPressed: () => context.push('/friends/requests'),
            ),
        ],
      ),
      body: friends.isEmpty
          ? EmptyStateWidget(
              icon: Icons.people_outline,
              title: 'Chưa có bạn bè',
              subtitle: 'Tìm và kết bạn để bắt đầu accountability',
              action: ElevatedButton.icon(
                onPressed: () => context.push('/friends/search'),
                icon: const Icon(Icons.search),
                label: const Text('Tìm bạn bè'),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: friends.length,
              itemBuilder: (context, index) {
                final friend = friends[index];
                return Card(
                  child: ListTile(
                    leading: AppAvatar(
                      displayName: friend.friendDisplayName ?? '?',
                      imageUrl: friend.friendAvatarUrl,
                    ),
                    title: Text(
                      friend.friendDisplayName ?? '',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('@${friend.friendUsername ?? ''}'),
                    trailing: PopupMenuButton(
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'mute',
                          child: ListTile(
                            leading: Icon(Icons.notifications_off_outlined),
                            title: Text('Tắt thông báo'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'unfriend',
                          child: ListTile(
                            leading: Icon(Icons.person_remove),
                            title: Text('Hủy kết bạn'),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'block',
                          child: ListTile(
                            leading:
                                Icon(Icons.block, color: Colors.red),
                            title: Text('Chặn',
                                style: TextStyle(color: Colors.red)),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                      onSelected: (value) {
                        if (value == 'unfriend') {
                          _showUnfriendDialog(context, ref, friend.id,
                              friend.friendDisplayName ?? '');
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }

  void _showUnfriendDialog(
      BuildContext context, WidgetRef ref, String friendId, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hủy kết bạn?'),
        content: Text('Bạn có chắc muốn hủy kết bạn với $name?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () {
              final currentFriends = ref.read(friendsProvider);
              ref.read(friendsProvider.notifier).state =
                  currentFriends.where((f) => f.id != friendId).toList();
              Navigator.pop(ctx);
            },
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Xác nhận'),
          ),
        ],
      ),
    );
  }
}

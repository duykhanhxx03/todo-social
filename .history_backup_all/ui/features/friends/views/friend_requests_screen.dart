import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/friend.dart';
import '../../../core/widgets.dart';

class FriendRequestsScreen extends ConsumerWidget {
  const FriendRequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final requests = ref.watch(friendRequestsProvider);
    final incoming =
        requests.where((r) => r.receiverId == 'me').toList();
    final outgoing =
        requests.where((r) => r.senderId == 'me').toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Lời mời kết bạn'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Nhận được'),
              Tab(text: 'Đã gửi'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _RequestList(
              requests: incoming,
              isIncoming: true,
              onAccept: (id) {
                final currentRequests = ref.read(friendRequestsProvider);
                ref.read(friendRequestsProvider.notifier).state =
                    currentRequests.where((r) => r.id != id).toList();
                // Add to friends
                final request = currentRequests.firstWhere((r) => r.id == id);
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
        icon: isIncoming ? Icons.person_add : Icons.send,
        title: isIncoming
            ? 'Không có lời mời nào'
            : 'Chưa gửi lời mời nào',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        final displayName = isIncoming
            ? request.senderDisplayName
            : request.receiverDisplayName;
        final username = isIncoming
            ? request.senderUsername
            : request.receiverUsername;
        final avatarUrl = isIncoming
            ? request.senderAvatarUrl
            : request.receiverAvatarUrl;

        return Card(
          child: ListTile(
            leading: AppAvatar(
              displayName: displayName ?? '?',
              imageUrl: avatarUrl,
            ),
            title: Text(
              displayName ?? '',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Text('@${username ?? ''}'),
            trailing: isIncoming
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.red),
                        onPressed: () => onDecline?.call(request.id),
                      ),
                      const SizedBox(width: 4),
                      FilledButton(
                        onPressed: () => onAccept?.call(request.id),
                        child: const Text('Chấp nhận'),
                      ),
                    ],
                  )
                : TextButton(
                    onPressed: () => onCancel?.call(request.id),
                    child: const Text('Hủy'),
                  ),
          ),
        );
      },
    );
  }
}

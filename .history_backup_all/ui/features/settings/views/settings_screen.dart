import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/user.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profile = authState.currentProfile;
    final colorScheme = Theme.of(context).colorScheme;

    if (profile == null) return const SizedBox();

    return Scaffold(
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        children: [
          // Privacy section
          _SectionHeader(title: 'Quyền riêng tư'),
          SwitchListTile(
            title: const Text('Tìm thấy bằng username'),
            subtitle: const Text('Cho phép người khác tìm bạn bằng username'),
            value: profile.discoverByUsername,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(discoverByUsername: v),
                  );
            },
          ),
          SwitchListTile(
            title: const Text('Tìm thấy bằng email'),
            subtitle: const Text('Cho phép người khác tìm bạn bằng email'),
            value: profile.discoverByEmail,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(discoverByEmail: v),
                  );
            },
          ),
          ListTile(
            title: const Text('Audience mặc định'),
            subtitle: Text(_visibilityLabel(profile.defaultFailureVisibility)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _showVisibilityPicker(context, ref, profile),
          ),

          const Divider(),

          // Notifications section
          _SectionHeader(title: 'Thông báo'),
          SwitchListTile(
            title: const Text('Ẩn title trên lock screen'),
            subtitle:
                const Text('Notification nhạy cảm chỉ hiện text chung'),
            value: profile.sensitiveNotificationDefault,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(sensitiveNotificationDefault: v),
                  );
            },
          ),
          ListTile(
            title: const Text('Quiet hours'),
            subtitle: const Text('Tắt push notifications trong giờ nghỉ'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),

          const Divider(),

          // Reactions section
          _SectionHeader(title: 'Reactions'),
          ListTile(
            title: const Text('Chế độ reaction'),
            subtitle: Text(profile.reactionMode == ReactionMode.supportive
                ? 'Hỗ trợ (💪❤️👀)'
                : 'Playful (😅💪👀)'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              final newMode = profile.reactionMode == ReactionMode.supportive
                  ? ReactionMode.playful
                  : ReactionMode.supportive;
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(reactionMode: newMode),
                  );
            },
          ),

          const Divider(),

          // Account section
          _SectionHeader(title: 'Tài khoản'),
          ListTile(
            title: const Text('Đổi mật khẩu'),
            leading: const Icon(Icons.lock_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Xuất dữ liệu'),
            leading: const Icon(Icons.download_outlined),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            title: const Text('Đăng xuất tất cả thiết bị'),
            leading: const Icon(Icons.devices),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {},
          ),
          ListTile(
            title: Text(
              'Xóa tài khoản',
              style: TextStyle(color: colorScheme.error),
            ),
            leading: Icon(Icons.delete_forever, color: colorScheme.error),
            trailing: Icon(Icons.chevron_right, color: colorScheme.error),
            onTap: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Xóa tài khoản?'),
                  content: const Text(
                    'Hành động này không thể hoàn tác. '
                    'Toàn bộ dữ liệu sẽ bị xóa vĩnh viễn.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Hủy'),
                    ),
                    FilledButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        ref.read(authProvider.notifier).logout();
                        context.go('/login');
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.error,
                      ),
                      child: const Text('Xóa tài khoản'),
                    ),
                  ],
                ),
              );
            },
          ),

          const Divider(),

          // About
          _SectionHeader(title: 'Giới thiệu'),
          const ListTile(
            title: Text('Phiên bản'),
            subtitle: Text('0.1.0+1 (MVP)'),
          ),
          const ListTile(
            title: Text('Điều khoản sử dụng'),
            trailing: Icon(Icons.open_in_new),
          ),
          const ListTile(
            title: Text('Chính sách bảo mật'),
            trailing: Icon(Icons.open_in_new),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _visibilityLabel(VisibilityMode mode) {
    return switch (mode) {
      VisibilityMode.private_ => 'Riêng tư',
      VisibilityMode.selectedFriends => 'Bạn bè được chọn',
      VisibilityMode.allFriends => 'Tất cả bạn bè',
    };
  }

  void _showVisibilityPicker(
      BuildContext context, WidgetRef ref, UserProfile profile) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Audience mặc định khi fail task',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),
          RadioListTile<VisibilityMode>(
            title: const Text('Riêng tư'),
            subtitle: const Text('Chỉ mình bạn thấy'),
            value: VisibilityMode.private_,
            groupValue: profile.defaultFailureVisibility,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(defaultFailureVisibility: v),
                  );
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<VisibilityMode>(
            title: const Text('Bạn bè được chọn'),
            subtitle: const Text('Chỉ bạn bè được chọn mới thấy'),
            value: VisibilityMode.selectedFriends,
            groupValue: profile.defaultFailureVisibility,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(defaultFailureVisibility: v),
                  );
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<VisibilityMode>(
            title: const Text('Tất cả bạn bè'),
            subtitle: const Text('Toàn bộ bạn bè sẽ thấy'),
            value: VisibilityMode.allFriends,
            groupValue: profile.defaultFailureVisibility,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(defaultFailureVisibility: v),
                  );
              Navigator.pop(ctx);
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

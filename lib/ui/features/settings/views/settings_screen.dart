import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../../domain/models/user.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profile = authState.currentProfile;

    if (profile == null) return const SizedBox();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 12, 16, 14),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                NeoIconButton(
                  size: 44,
                  onTap: () => Navigator.of(context).pop(),
                  child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
                ),
                const SizedBox(width: 12),
                Text('Cài đặt', style: AppTheme.heading(fontSize: 24)),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SectionHeader(title: 'Quyền riêng tư', icon: PhosphorIcons.lock()),
                _NeoSwitchTile(
                  icon: PhosphorIcons.user(),
                  title: 'Tìm thấy bằng username',
                  subtitle:
                      'Cho phép người khác tìm bạn bằng username',
                  value: profile.discoverByUsername,
                  onChanged: (v) {
                    ref.read(authProvider.notifier).updateProfile(
                          profile.copyWith(discoverByUsername: v),
                        );
                  },
                ),
                const SizedBox(height: 12),
                _NeoSwitchTile(
                  icon: PhosphorIcons.envelope(),
                  title: 'Tìm thấy bằng email',
                  subtitle:
                      'Cho phép người khác tìm bạn bằng email',
                  value: profile.discoverByEmail,
                  onChanged: (v) {
                    ref.read(authProvider.notifier).updateProfile(
                          profile.copyWith(discoverByEmail: v),
                        );
                  },
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () =>
                      _showVisibilityPicker(context, ref, profile),
                  child: NeoCard(
                    padding: const EdgeInsets.all(14),
                    shadow: AppShadows.small(),
                    child: Row(
                      children: [
                        PhosphorIcon(PhosphorIcons.usersThree(), size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('Audience mặc định',
                                  style: AppTheme.body(
                                      fontWeight: FontWeight.w800)),
                              Text(
                                _visibilityLabel(
                                    profile.defaultFailureVisibility),
                                style: AppTheme.body(
                                    fontSize: 13,
                                    color:
                                        AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                        PhosphorIcon(PhosphorIcons.arrowRight(), size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                    title: 'Thông báo', icon: PhosphorIcons.bell()),
                _NeoSwitchTile(
                  icon: PhosphorIcons.bellSlash(),
                  title: 'Ẩn title trên lock screen',
                  subtitle:
                      'Notification nhạy cảm chỉ hiện text chung',
                  value: profile.sensitiveNotificationDefault,
                  onChanged: (v) {
                    ref.read(authProvider.notifier).updateProfile(
                          profile.copyWith(
                              sensitiveNotificationDefault: v),
                        );
                  },
                ),
                const SizedBox(height: 12),
                _NeoSettingsTile(
                  icon: PhosphorIcons.moon(),
                  title: 'Quiet hours',
                  subtitle:
                      'Tắt push notifications trong giờ nghỉ',
                  onTap: () {},
                ),
                const SizedBox(height: 24),
                SectionHeader(
                    title: 'Reactions', icon: PhosphorIcons.chatCircle()),
                GestureDetector(
                  onTap: () {
                    final newMode =
                        profile.reactionMode == ReactionMode.supportive
                            ? ReactionMode.playful
                            : ReactionMode.supportive;
                    ref.read(authProvider.notifier).updateProfile(
                          profile.copyWith(reactionMode: newMode),
                        );
                  },
                  child: NeoCard(
                    padding: const EdgeInsets.all(14),
                    shadow: AppShadows.small(),
                    child: Row(
                      children: [
                        PhosphorIcon(PhosphorIcons.smiley(), size: 26),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text('Chế độ reaction',
                                  style: AppTheme.body(
                                      fontWeight: FontWeight.w800)),
                              Text(
                                profile.reactionMode ==
                                        ReactionMode.supportive
                                    ? 'Hỗ trợ (💪❤️👀)'
                                    : 'Playful (😅💪👀)',
                                style: AppTheme.body(
                                    fontSize: 13,
                                    color:
                                        AppColors.mutedForeground),
                              ),
                            ],
                          ),
                        ),
                        PhosphorIcon(PhosphorIcons.arrowRight(), size: 22),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                    title: 'Tài khoản', icon: PhosphorIcons.house()),
                _NeoSettingsTile(
                  icon: PhosphorIcons.key(),
                  title: 'Đổi mật khẩu',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _NeoSettingsTile(
                  icon: PhosphorIcons.downloadSimple(),
                  title: 'Xuất dữ liệu',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                _NeoSettingsTile(
                  icon: PhosphorIcons.deviceMobile(),
                  title: 'Đăng xuất tất cả thiết bị',
                  onTap: () {},
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: Text('Xóa tài khoản?',
                            style: AppTheme.heading(fontSize: 20)),
                        content: Text(
                          'Hành động này không thể hoàn tác. '
                          'Toàn bộ dữ liệu sẽ bị xóa vĩnh viễn.',
                          style: AppTheme.body(),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text('Hủy',
                                style: AppTheme.body(
                                    color:
                                        AppColors.mutedForeground)),
                          ),
                          NeoButton(
                            color: AppColors.destructive,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            onTap: () {
                              Navigator.pop(ctx);
                              ref
                                  .read(authProvider.notifier)
                                  .logout();
                              context.go('/login');
                            },
                            child: Text('Xóa tài khoản',
                                style: AppTheme.body(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors
                                        .primaryForeground)),
                          ),
                        ],
                      ),
                    );
                  },
                  child: NeoCard(
                    padding: const EdgeInsets.all(14),
                    shadow: AppShadows.small(),
                    color: AppColors.destructive
                        .withValues(alpha: 0.08),
                    child: Row(
                      children: [
                        PhosphorIcon(PhosphorIcons.trash(PhosphorIconsStyle.bold), size: 26, color: AppColors.destructive),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text('Xóa tài khoản',
                              style: AppTheme.body(
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.destructive)),
                        ),
                        PhosphorIcon(PhosphorIcons.arrowRight(), size: 22, color: AppColors.destructive),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SectionHeader(
                    title: 'Giới thiệu', icon: PhosphorIcons.info()),
                NeoCard(
                  padding: const EdgeInsets.all(14),
                  shadow: AppShadows.small(),
                  child: Column(
                    children: [
                      _InfoItem(
                          icon: PhosphorIcons.package(),
                          label: 'Phiên bản',
                          value: '0.1.0+1 (MVP)'),
                      const SizedBox(height: 12),
                      _InfoItem(
                          icon: PhosphorIcons.scroll(),
                          label: 'Điều khoản sử dụng'),
                      const SizedBox(height: 12),
                      _InfoItem(
                          icon: PhosphorIcons.shieldCheck(),
                          label: 'Chính sách bảo mật'),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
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
      backgroundColor: AppColors.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        side: BorderSide(color: AppColors.border, width: 4),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Audience mặc định khi fail task',
              style: AppTheme.heading(fontSize: 18),
            ),
          ),
          RadioListTile<VisibilityMode>(
            title: Text('Riêng tư', style: AppTheme.body(fontWeight: FontWeight.w800)),
            subtitle: Text('Chỉ mình bạn thấy',
                style: AppTheme.body(
                    fontSize: 13, color: AppColors.mutedForeground)),
            value: VisibilityMode.private_,
            groupValue: profile.defaultFailureVisibility,
            activeColor: AppColors.primary,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(defaultFailureVisibility: v),
                  );
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<VisibilityMode>(
            title: Text('Bạn bè được chọn',
                style: AppTheme.body(fontWeight: FontWeight.w800)),
            subtitle: Text('Chỉ bạn bè được chọn mới thấy',
                style: AppTheme.body(
                    fontSize: 13, color: AppColors.mutedForeground)),
            value: VisibilityMode.selectedFriends,
            groupValue: profile.defaultFailureVisibility,
            activeColor: AppColors.primary,
            onChanged: (v) {
              ref.read(authProvider.notifier).updateProfile(
                    profile.copyWith(defaultFailureVisibility: v),
                  );
              Navigator.pop(ctx);
            },
          ),
          RadioListTile<VisibilityMode>(
            title: Text('Tất cả bạn bè',
                style: AppTheme.body(fontWeight: FontWeight.w800)),
            subtitle: Text('Toàn bộ bạn bè sẽ thấy',
                style: AppTheme.body(
                    fontSize: 13, color: AppColors.mutedForeground)),
            value: VisibilityMode.allFriends,
            groupValue: profile.defaultFailureVisibility,
            activeColor: AppColors.primary,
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

class _NeoSwitchTile extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NeoSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      padding: const EdgeInsets.all(14),
      shadow: AppShadows.small(),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: AppTheme.body(fontWeight: FontWeight.w800)),
                Text(subtitle,
                    style: AppTheme.body(
                        fontSize: 13,
                        color: AppColors.mutedForeground)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _NeoSettingsTile extends StatelessWidget {
  final PhosphorIconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const _NeoSettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        padding: const EdgeInsets.all(14),
        shadow: AppShadows.small(),
        child: Row(
          children: [
            PhosphorIcon(icon, size: 26),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style:
                          AppTheme.body(fontWeight: FontWeight.w800)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: AppTheme.body(
                            fontSize: 13,
                            color: AppColors.mutedForeground)),
                ],
              ),
            ),
            PhosphorIcon(PhosphorIcons.arrowRight(), size: 22),
          ],
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  final PhosphorIconData icon;
  final String label;
  final String? value;

  const _InfoItem({
    required this.icon,
    required this.label,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        PhosphorIcon(icon, size: 20),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label,
              style: AppTheme.body(fontWeight: FontWeight.w700)),
        ),
        if (value != null)
          Text(value!,
              style: AppTheme.body(
                  fontSize: 13, color: AppColors.mutedForeground)),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final profile = authState.currentProfile;
    final streak = ref.watch(streakProvider);
    final friends = ref.watch(friendsProvider);

    if (profile == null) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ── Semi-Circle Header ──
            SizedBox(
              height: 300,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Backdrop
                  const SemiCircleBackdrop(
                    height: 250,
                    color: AppColors.primary,
                  ),
                  // Top bar actions
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 16,
                    right: 16,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text.rich(
                          TextSpan(children: [
                            TextSpan(
                              text: 'Profile ',
                              style: AppTheme.heading(
                                fontSize: 24,
                                color: AppColors.primaryForeground,
                              ),
                            ),
                            const TextSpan(
                              text: '😀',
                              style: TextStyle(fontSize: 24),
                            ),
                          ]),
                        ),
                        Row(
                          children: [
                            NeoIconButton(
                              onTap: () => context.push('/notifications'),
                              child: const Text('🔔',
                                  style: TextStyle(fontSize: 22)),
                            ),
                            const SizedBox(width: 8),
                            NeoIconButton(
                              onTap: () => context.push('/settings'),
                              child: const Text('⚙️',
                                  style: TextStyle(fontSize: 22)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Avatar on curve boundary
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Transform.rotate(
                        angle: 0.05,
                        child: AppAvatar(
                          displayName: profile.displayName,
                          imageUrl: profile.avatarUrl,
                          radius: 54,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // ── Name & Bio ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Text(
                    profile.displayName,
                    style: AppTheme.heading(fontSize: 26),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '@${profile.username}',
                    style: AppTheme.body(color: AppColors.mutedForeground),
                  ),
                  if (profile.bio != null && profile.bio!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      profile.bio!,
                      style: AppTheme.body(
                        fontSize: 14,
                        color: AppColors.mutedForeground,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 20),
            // ── Stats Row (scrapbook rotated cards) ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                children: [
                  Expanded(
                    child: NeoCard(
                      rotation: -2,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      color: AppColors.secondary,
                      child: _ProfileStat(
                        value: '${streak.currentStreak}',
                        label: 'Streak',
                        emoji: '🔥',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeoCard(
                      rotation: 1.5,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      color: AppColors.primary,
                      child: _ProfileStat(
                        value: '${friends.length}',
                        label: 'Friends',
                        emoji: '👥',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: NeoCard(
                      rotation: -1,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      color: AppColors.accent,
                      child: const _ProfileStat(
                        value: '87%',
                        label: 'On-time',
                        emoji: '✅',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            // ── Edit Profile Button ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: NeoButton(
                color: AppColors.secondary,
                onTap: () {},
                child: Center(
                  child: Text(
                    '✏️  Edit Profile',
                    style: AppTheme.heading(
                      fontSize: 16,
                      color: AppColors.secondaryForeground,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            // ── Activity Section ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SectionHeader(title: 'Activity', emoji: '⚡'),
                  _ProfileActionItem(
                    emoji: '🔥',
                    title: 'Streak Center',
                    subtitle: 'View streaks & milestones',
                    onTap: () => context.push('/streak'),
                  ),
                  const SizedBox(height: 12),
                  _ProfileActionItem(
                    emoji: '✅',
                    title: 'Task History',
                    subtitle: 'View completed & failed tasks',
                    rotation: 1,
                    onTap: () {},
                  ),
                  const SizedBox(height: 28),
                  const SectionHeader(title: 'Account', emoji: '🔑'),
                  _ProfileActionItem(
                    emoji: '✏️',
                    title: 'Edit Profile',
                    subtitle: 'Name, avatar, bio...',
                    onTap: () {},
                  ),
                  const SizedBox(height: 12),
                  _ProfileActionItem(
                    emoji: '🚪',
                    title: 'Sign Out',
                    subtitle: 'Sign out of this device',
                    rotation: -1,
                    onTap: () {
                      ref.read(authProvider.notifier).logout();
                      context.go('/login');
                    },
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final String value;
  final String label;
  final String emoji;

  const _ProfileStat({
    required this.value,
    required this.label,
    required this.emoji,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.heading(
            fontSize: 20,
            color: AppColors.primaryForeground,
          ),
        ),
        Text(
          label,
          style: AppTheme.body(
            fontSize: 11,
            color: AppColors.primaryForeground.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

class _ProfileActionItem extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final double rotation;

  const _ProfileActionItem({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.rotation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        borderRadius: 24,
        shadow: AppShadows.medium(),
        rotation: rotation,
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTheme.heading(fontSize: 16)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      fontSize: 12,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            const Text('→', style: TextStyle(fontSize: 20)),
          ],
        ),
      ),
    );
  }
}


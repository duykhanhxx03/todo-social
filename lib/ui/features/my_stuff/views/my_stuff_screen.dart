import 'package:flutter/material.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class MyStuffScreen extends StatelessWidget {
  const MyStuffScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverToBoxAdapter(child: _MyStuffHeader()),
          // ── Body ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _LevelProgressCard(),
                const SizedBox(height: 32),
                const SectionHeader(title: 'Planned Fun', emoji: '📅'),
                _PlannedFunCard(),
                const SizedBox(height: 32),
                const SectionHeader(title: 'My Creations', emoji: '🖼️'),
              ]),
            ),
          ),
          // Creations carousel
          SliverToBoxAdapter(child: _CreationsCarousel()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const SectionHeader(title: 'Saved for Later', emoji: '💖'),
                _SavedForLaterList(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Header
// ═══════════════════════════════════════════════════════════════
class _MyStuffHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12,
        bottom: 24,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.border, width: 4),
        ),
        boxShadow: [BoxShadow(color: AppColors.border, offset: Offset(0, 4))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: 'My Backpack ',
                style: AppTheme.heading(fontSize: 28, color: AppColors.border),
              ),
              const TextSpan(text: '🎒', style: TextStyle(fontSize: 28)),
            ]),
          ),
          NeoIconButton(
            onTap: () {},
            child: const Text('⚙️', style: TextStyle(fontSize: 24)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Level Progress Card
// ═══════════════════════════════════════════════════════════════
class _LevelProgressCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: AppColors.primary,
      borderRadius: 32,
      shadow: AppShadows.large(),
      rotation: -1,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: 'Level Up Progress ',
                style: AppTheme.heading(
                  fontSize: 20,
                  color: AppColors.primaryForeground,
                ),
              ),
              const TextSpan(text: '📊', style: TextStyle(fontSize: 20)),
            ]),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Explorer Level 4',
                style: AppTheme.body(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryForeground,
                ),
              ),
              Text(
                '1,200 / 1,500 XP',
                style: AppTheme.body(
                  fontSize: 13,
                  color: AppColors.primaryForeground,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Progress bar
          Container(
            height: 24,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(100),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: 0.8,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.secondary,
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(color: AppColors.border, width: 2),
                  boxShadow: AppShadows.small(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              '300 XP to next level! You can do it!',
              style: AppTheme.body(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryForeground.withValues(alpha: 0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Planned Fun Card
// ═══════════════════════════════════════════════════════════════
class _PlannedFunCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      borderRadius: 24,
      shadow: AppShadows.medium(),
      rotation: 1,
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          // Date block
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 4),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'SAT',
                  style: AppTheme.body(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  '24',
                  style: AppTheme.heading(fontSize: 24),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Backyard Camping',
                  style: AppTheme.heading(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  'Tomorrow at 6:00 PM',
                  style: AppTheme.body(
                    fontSize: 14,
                    color: AppColors.mutedForeground,
                  ),
                ),
              ],
            ),
          ),
          const Text('⏰', style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// My Creations Carousel
// ═══════════════════════════════════════════════════════════════
class _CreationsCarousel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 320,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        clipBehavior: Clip.none,
        children: [
          // Existing creation
          NeoCard(
            borderRadius: 40,
            shadow: AppShadows.large(),
            rotation: -2,
            child: SizedBox(
              width: 240,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.input,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(36),
                          topRight: Radius.circular(36),
                        ),
                        border: const Border(
                          bottom: BorderSide(color: AppColors.border, width: 4),
                        ),
                      ),
                      child: Center(
                        child: Image.asset(
                          'assets/images/ZT0Ndxt7843.png',
                          fit: BoxFit.contain,
                          height: 160,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Robo-Friend 3000',
                          style: AppTheme.heading(
                            fontSize: 16,
                            color: AppColors.border,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Digital Drawing • 2 days ago',
                          style: AppTheme.body(
                            fontSize: 12,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Add new creation card
          NeoCard(
            borderRadius: 40,
            shadow: AppShadows.large(),
            rotation: 1,
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: 240,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.border,
                        width: 4,
                        strokeAlign: BorderSide.strokeAlignInside,
                      ),
                    ),
                    child: const Center(
                      child: Icon(Icons.add, size: 32, color: AppColors.mutedForeground),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'New Creation',
                    style: AppTheme.heading(
                      fontSize: 18,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Saved for Later
// ═══════════════════════════════════════════════════════════════
class _SavedForLaterList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SavedItem(
          title: 'Living Room Hike',
          subtitle: 'Indoor Adventure',
          emoji: '⛰️',
        ),
        const SizedBox(height: 12),
        _SavedItem(
          title: 'Balloon Tennis',
          subtitle: 'Game • Physics',
          emoji: '🎈',
          rotation: -1,
        ),
      ],
    );
  }
}

class _SavedItem extends StatelessWidget {
  final String title, subtitle, emoji;
  final double rotation;

  const _SavedItem({
    required this.title,
    required this.subtitle,
    required this.emoji,
    this.rotation = 0,
  });

  @override
  Widget build(BuildContext context) {
    return NeoCard(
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
                Text(
                  title,
                  style: AppTheme.heading(fontSize: 16),
                ),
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
          const Icon(
            Icons.chevron_right,
            size: 24,
            color: AppColors.foreground,
          ),
        ],
      ),
    );
  }
}

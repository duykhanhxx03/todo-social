import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class DiscoverScreen extends StatelessWidget {
  const DiscoverScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // ── Header ──
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.fromLTRB(
                  16, MediaQuery.of(context).padding.top + 12, 16, 14),
              decoration: const BoxDecoration(
                color: AppColors.card,
                border: Border(
                    bottom: BorderSide(color: AppColors.border, width: 4)),
              ),
              child: Text('Khám phá', style: AppTheme.heading(fontSize: 24)),
            ),
          ),
          // ── Search Bar ──
          SliverToBoxAdapter(child: _SearchHeader()),
          // ── Body ──
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _FilterChips(),
                const SizedBox(height: 32),
                // Hot Right Now
                SectionHeader(
                  title: 'Hot Right Now',
                  icon: PhosphorIcons.flame(),
                  trailing: Text(
                    'View all',
                    style: AppTheme.body(
                      fontSize: 14,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                _HotRightNowCard(),
                const SizedBox(height: 32),
                SectionHeader(title: 'Curated Mix', icon: PhosphorIcons.magicWand()),
              ]),
            ),
          ),
          // Curated Mix horizontal
          SliverToBoxAdapter(child: _CuratedMixCarousel()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 100),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                SectionHeader(title: 'Browse Everything', icon: PhosphorIcons.eye()),
                _BrowseGrid(),
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Search Header
// ═══════════════════════════════════════════════════════════════
class _SearchHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: const BoxDecoration(
        color: AppColors.card,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.input,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border, width: 4),
          boxShadow: AppShadows.medium(),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 16),
              child: PhosphorIcon(PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.bold), size: 24),
            ),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'What fun adventure today?',
                  hintStyle: AppTheme.body(
                    fontWeight: FontWeight.w700,
                    color: AppColors.border.withValues(alpha: 0.4),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 16,
                  ),
                ),
                style: AppTheme.body(
                  fontWeight: FontWeight.w700,
                  color: AppColors.border,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Filter Chips
// ═══════════════════════════════════════════════════════════════
class _FilterChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: const [
          NeoChip(label: 'Creative', color: AppColors.accent, rotation: 1),
          SizedBox(width: 12),
          NeoChip(
            label: 'Brain Teasers',
            color: AppColors.secondary,
            textColor: AppColors.secondaryForeground,
            rotation: -1,
          ),
          SizedBox(width: 12),
          NeoChip(label: 'Outdoor', color: AppColors.primary, rotation: 2),
          SizedBox(width: 12),
          NeoChip(label: 'Science', color: AppColors.accent, rotation: -2),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Hot Right Now
// ═══════════════════════════════════════════════════════════════
class _HotRightNowCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return NeoCard(
      borderRadius: 32,
      shadow: AppShadows.large(),
      padding: const EdgeInsets.all(4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.secondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border, width: 4),
              ),
              child: const Center(
                child: Text('🚀', style: TextStyle(fontSize: 36)),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Paper Rocket League',
                    style: AppTheme.heading(fontSize: 18, color: AppColors.border),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '4.2k explorers today',
                    style: AppTheme.body(
                      fontSize: 14,
                      color: AppColors.mutedForeground,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.border, width: 4),
                boxShadow: AppShadows.small(),
              ),
              child: Center(
                child: PhosphorIcon(PhosphorIcons.bookmarkSimple(PhosphorIconsStyle.bold), size: 26),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Curated Mix Carousel
// ═══════════════════════════════════════════════════════════════
class _CuratedMixCarousel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 280,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24),
        clipBehavior: Clip.none,
        children: [
          _CuratedMixCard(
            title: 'Sunny Day Fun',
            subtitle: '12 activities to enjoy outside',
            image: 'assets/images/v1TRZPkFkmQ.png',
            bgColor: AppColors.secondary,
            cardBgColor: AppColors.secondary.withValues(alpha: 0.2),
            rotation: 1,
          ),
          const SizedBox(width: 24),
          _CuratedMixCard(
            title: 'Rainy Day Giggles',
            subtitle: '8 cozy indoor adventures',
            image: 'assets/images/gpKCz0OabqB.png',
            bgColor: AppColors.primary,
            cardBgColor: AppColors.primary.withValues(alpha: 0.2),
            rotation: -1,
          ),
        ],
      ),
    );
  }
}

class _CuratedMixCard extends StatelessWidget {
  final String title, subtitle, image;
  final Color bgColor, cardBgColor;
  final double rotation;

  const _CuratedMixCard({
    required this.title,
    required this.subtitle,
    required this.image,
    required this.bgColor,
    required this.cardBgColor,
    required this.rotation,
  });

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: cardBgColor,
      borderRadius: 40,
      shadow: AppShadows.extraLarge(),
      rotation: rotation,
      child: SizedBox(
        width: 260,
        child: Column(
          children: [
            Container(
              height: 144,
              decoration: BoxDecoration(
                color: bgColor,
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
                  image,
                  fit: BoxFit.contain,
                  height: 120,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTheme.heading(fontSize: 18, color: AppColors.border),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTheme.body(
                      fontSize: 14,
                      color: AppColors.border.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Browse Everything Grid
// ═══════════════════════════════════════════════════════════════
class _BrowseGrid extends StatelessWidget {
  static const _items = [
    _BrowseItem('Night Owl Quizzes', '🦉', 0),
    _BrowseItem('Cookie Decorating', '🍪', -1),
    _BrowseItem('DIY Slime Lab', '🔬', 1),
    _BrowseItem('Home Movie Night', '🎬', 0),
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.85,
      ),
      itemCount: _items.length,
      itemBuilder: (_, i) => _BrowseCard(item: _items[i]),
    );
  }
}

class _BrowseItem {
  final String title, emoji;
  final double rotation;
  const _BrowseItem(this.title, this.emoji, this.rotation);
}

class _BrowseCard extends StatelessWidget {
  final _BrowseItem item;
  const _BrowseCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      borderRadius: 24,
      shadow: AppShadows.medium(),
      rotation: item.rotation,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(item.emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(height: 8),
          Text(
            item.title,
            style: AppTheme.heading(fontSize: 15),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.muted,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border, width: 2),
            ),
            child: Center(
              child: Text(
                'Save',
                style: AppTheme.body(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

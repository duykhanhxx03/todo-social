import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({super.key, required this.child});

  static int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/discover')) return 1;
    if (location.startsWith('/my-stuff')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/discover');
      case 3:
        context.go('/my-stuff');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: _NeoBottomBar(
        selectedIndex: selectedIndex,
        onTap: (index) => _onItemTapped(index, context),
        onFabTap: () => context.push('/task/create'),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════
// Neo Bottom Navigation Bar
// ═══════════════════════════════════════════════════════════════
class _NeoBottomBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;
  final VoidCallback onFabTap;

  const _NeoBottomBar({
    required this.selectedIndex,
    required this.onTap,
    required this.onFabTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          top: BorderSide(color: AppColors.border, width: 4),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                emoji: '🏠',
                label: 'Home',
                isSelected: selectedIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavItem(
                emoji: '🔍',
                label: 'Discover',
                isSelected: selectedIndex == 1,
                onTap: () => onTap(1),
              ),
              // Center FAB
              _CenterFab(onTap: onFabTap),
              _NavItem(
                emoji: '🎒',
                label: 'My Stuff',
                isSelected: selectedIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavItem(
                emoji: '😀',
                label: 'Profile',
                isSelected: selectedIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
              border: isSelected
                  ? Border.all(color: AppColors.border, width: 3)
                  : null,
              boxShadow: isSelected ? AppShadows.small() : null,
            ),
            child: Text(emoji, style: TextStyle(fontSize: isSelected ? 22 : 20)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: AppTheme.body(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
              color: isSelected ? AppColors.foreground : AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterFab extends StatelessWidget {
  final VoidCallback onTap;
  const _CenterFab({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.05,
      child: NeoIconButton(
        onTap: onTap,
        color: AppColors.accent,
        size: 56,
        child: const Text('➕', style: TextStyle(fontSize: 26)),
      ),
    );
  }
}

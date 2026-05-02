import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _prevIndex = 0;

  static int _calculateSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    if (location.startsWith('/home')) return 0;
    if (location.startsWith('/feed')) return 1;
    if (location.startsWith('/friends')) return 3;
    if (location.startsWith('/profile')) return 4;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    setState(() => _prevIndex = _calculateSelectedIndex(context));
    switch (index) {
      case 0:
        context.go('/home');
      case 1:
        context.go('/feed');
      case 3:
        context.go('/friends');
      case 4:
        context.go('/profile');
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = _calculateSelectedIndex(context);
    final goingRight = selectedIndex > _prevIndex;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: Offset(goingRight ? 0.05 : -0.05, 0),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey(selectedIndex),
          child: widget.child,
        ),
      ),
      bottomNavigationBar: _NeoBottomBar(
        selectedIndex: selectedIndex,
        onTap: (index) => _onItemTapped(index, context),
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

  const _NeoBottomBar({
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border, width: 4)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              _NavItem(
                index: 0,
                icon: PhosphorIcons.house(PhosphorIconsStyle.bold),
                iconSelected: PhosphorIcons.house(PhosphorIconsStyle.fill),
                selectedIndex: selectedIndex,
                onTap: onTap,
              ),
              _NavItem(
                index: 1,
                icon: PhosphorIcons.newspaper(PhosphorIconsStyle.bold),
                iconSelected: PhosphorIcons.newspaper(PhosphorIconsStyle.fill),
                selectedIndex: selectedIndex,
                onTap: onTap,
              ),
              _NavItem(
                index: 3,
                icon: PhosphorIcons.usersThree(PhosphorIconsStyle.bold),
                iconSelected: PhosphorIcons.usersThree(PhosphorIconsStyle.fill),
                selectedIndex: selectedIndex,
                onTap: onTap,
              ),
              _NavItem(
                index: 4,
                icon: PhosphorIcons.userCircle(PhosphorIconsStyle.bold),
                iconSelected: PhosphorIcons.userCircle(PhosphorIconsStyle.fill),
                selectedIndex: selectedIndex,
                onTap: onTap,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final int index;
  final PhosphorIconData icon;
  final PhosphorIconData iconSelected;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _NavItem({
    required this.index,
    required this.icon,
    required this.iconSelected,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = index == selectedIndex;

    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(index),
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            width: isSelected ? 58 : 46,
            height: isSelected ? 46 : 40,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primary : Colors.transparent,
              borderRadius: BorderRadius.circular(100),
              border: isSelected
                  ? Border.all(color: AppColors.border, width: 2.5)
                  : null,
              boxShadow: isSelected ? AppShadows.small() : null,
            ),
            child: Center(
              child: PhosphorIcon(
                isSelected ? iconSelected : icon,
                size: isSelected ? 28 : 24,
                color: isSelected
                    ? AppColors.primaryForeground
                    : AppColors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

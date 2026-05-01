import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  String _selectedGoal = '';
  String _selectedStyle = 'selected_friends';

  final _goals = [
    {'emoji': '💪', 'label': 'Sức khỏe', 'value': 'health'},
    {'emoji': '📚', 'label': 'Học tập', 'value': 'learning'},
    {'emoji': '💼', 'label': 'Công việc', 'value': 'work'},
    {'emoji': '📖', 'label': 'Đọc sách', 'value': 'reading'},
    {'emoji': '🏃', 'label': 'Thể dục', 'value': 'fitness'},
    {'emoji': '🎨', 'label': 'Sáng tạo', 'value': 'creative'},
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      ref.read(authProvider.notifier).completeOnboarding();
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: List.generate(3, (i) {
                  return Expanded(
                    child: Container(
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      decoration: BoxDecoration(
                        color: i <= _currentPage
                            ? AppColors.primary
                            : AppColors.muted,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(
                            color: AppColors.border, width: 2),
                      ),
                    ),
                  );
                }),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) =>
                    setState(() => _currentPage = page),
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildWelcomePage(context),
                  _buildGoalsPage(context),
                  _buildStylePage(context),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: NeoButton(
                      onTap: _nextPage,
                      child: Center(
                        child: Text(
                          _currentPage < 2 ? 'Tiếp tục' : 'Bắt đầu',
                          style: AppTheme.body(
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryForeground),
                        ),
                      ),
                    ),
                  ),
                  if (_currentPage > 0) ...[
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        _pageController.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeInOut,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text('Quay lại',
                            style: AppTheme.body(
                                color: AppColors.mutedForeground,
                                fontWeight: FontWeight.w800)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 100)),
          const SizedBox(height: 32),
          Text(
            'Chào mừng đến\nSocial Todo!',
            style: AppTheme.heading(fontSize: 32),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Đây không chỉ là một ứng dụng todo.\n'
            'Khi bạn fail task, bạn bè sẽ biết.\n'
            'Streak giữ bạn kỷ luật mỗi ngày.',
            style: AppTheme.body(
                color: AppColors.mutedForeground, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              NeoChip(label: 'Todo', emoji: '✅'),
              const SizedBox(width: 8),
              NeoChip(
                  label: 'Social',
                  emoji: '👥',
                  color: AppColors.secondary,
                  textColor: AppColors.secondaryForeground),
              const SizedBox(width: 8),
              NeoChip(
                  label: 'Streak',
                  emoji: '🔥',
                  color: AppColors.accent,
                  textColor: AppColors.primaryForeground),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildGoalsPage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text('Mục tiêu của bạn?',
              style: AppTheme.heading(fontSize: 28)),
          const SizedBox(height: 8),
          Text('Chọn lĩnh vực bạn muốn cải thiện',
              style:
                  AppTheme.body(color: AppColors.mutedForeground)),
          const SizedBox(height: 24),
          Expanded(
            child: GridView.builder(
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
              ),
              itemCount: _goals.length,
              itemBuilder: (context, i) {
                final goal = _goals[i];
                final isSelected =
                    _selectedGoal == goal['value'];
                return _GoalCard(
                  emoji: goal['emoji'] as String,
                  label: goal['label'] as String,
                  isSelected: isSelected,
                  onTap: () => setState(() =>
                      _selectedGoal = goal['value'] as String),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStylePage(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text('Chế độ accountability',
              style: AppTheme.heading(fontSize: 28)),
          const SizedBox(height: 8),
          Text('Ai sẽ thấy khi bạn fail task?',
              style:
                  AppTheme.body(color: AppColors.mutedForeground)),
          const SizedBox(height: 24),
          _StyleOption(
            emoji: '🔒',
            title: 'Riêng tư',
            subtitle:
                'Chỉ mình bạn thấy, không thông báo ai',
            isSelected: _selectedStyle == 'private',
            onTap: () =>
                setState(() => _selectedStyle = 'private'),
          ),
          const SizedBox(height: 12),
          _StyleOption(
            emoji: '👥',
            title: 'Bạn bè được chọn',
            subtitle:
                'Chỉ những bạn bè bạn chọn mới thấy khi bạn fail',
            isSelected: _selectedStyle == 'selected_friends',
            onTap: () => setState(
                () => _selectedStyle = 'selected_friends'),
            recommended: true,
          ),
          const SizedBox(height: 12),
          _StyleOption(
            emoji: '🌍',
            title: 'Tất cả bạn bè',
            subtitle:
                'Toàn bộ bạn bè sẽ thấy khi bạn fail',
            isSelected: _selectedStyle == 'all_friends',
            onTap: () => setState(
                () => _selectedStyle = 'all_friends'),
          ),
        ],
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  final String emoji;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _GoalCard({
    required this.emoji,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.15)
            : AppColors.card,
        borderWidth: isSelected ? 4 : 3,
        shadow: isSelected ? AppShadows.medium() : AppShadows.small(),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(height: 8),
            Text(
              label,
              style: AppTheme.body(
                fontWeight:
                    isSelected ? FontWeight.w800 : FontWeight.w700,
                color: isSelected
                    ? AppColors.primary
                    : AppColors.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyleOption extends StatelessWidget {
  final String emoji;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;
  final bool recommended;

  const _StyleOption({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
    this.recommended = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: NeoCard(
        padding: const EdgeInsets.all(16),
        color: isSelected
            ? AppColors.primary.withValues(alpha: 0.12)
            : AppColors.card,
        borderWidth: isSelected ? 4 : 3,
        shadow: isSelected ? AppShadows.medium() : AppShadows.small(),
        child: Row(
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(title,
                          style: AppTheme.body(
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.foreground)),
                      if (recommended) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(
                                AppRadius.full),
                            border: Border.all(
                                color: AppColors.border, width: 2),
                          ),
                          child: Text(
                            'Khuyến nghị',
                            style: AppTheme.body(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryForeground),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle,
                      style: AppTheme.body(
                          fontSize: 13,
                          color: AppColors.mutedForeground)),
                ],
              ),
            ),
            if (isSelected)
              const Text('✅', style: TextStyle(fontSize: 22)),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class SearchUsersScreen extends ConsumerStatefulWidget {
  const SearchUsersScreen({super.key});

  @override
  ConsumerState<SearchUsersScreen> createState() => _SearchUsersScreenState();
}

class _SearchUsersScreenState extends ConsumerState<SearchUsersScreen> {
  final _searchController = TextEditingController();
  List<_MockUser> _results = [];
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() => _results = []);
      return;
    }
    setState(() => _isSearching = true);
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      _isSearching = false;
      _results = _mockUsers
          .where((u) =>
              u.username.toLowerCase().contains(query.toLowerCase()) ||
              u.displayName.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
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
                  onTap: () => context.pop(),
                  child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.input,
                      borderRadius:
                          BorderRadius.circular(AppRadius.medium),
                      border:
                          Border.all(color: AppColors.border, width: 3),
                    ),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: AppTheme.body(fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: 'Tìm theo username...',
                        hintStyle: AppTheme.body(
                            color: AppColors.mutedForeground),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 12, right: 4),
                          child: PhosphorIcon(PhosphorIcons.magnifyingGlass(PhosphorIconsStyle.bold), size: 20),
                        ),
                        prefixIconConstraints:
                            const BoxConstraints(minWidth: 40),
                      ),
                      onChanged: _search,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isSearching
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _results.isEmpty
                    ? EmptyStateWidget(
                        icon: PhosphorIcons.magnifyingGlass(),
                        title: 'Tìm bạn bè',
                        subtitle: 'Nhập username để tìm kiếm',
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _results.length,
                        itemBuilder: (context, index) {
                          final user = _results[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: NeoCard(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                children: [
                                  AppAvatar(
                                      displayName: user.displayName),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(user.displayName,
                                            style: AppTheme.body(
                                                fontWeight:
                                                    FontWeight.w800)),
                                        Text('@${user.username}',
                                            style: AppTheme.body(
                                                fontSize: 13,
                                                color: AppColors
                                                    .mutedForeground)),
                                      ],
                                    ),
                                  ),
                                  NeoButton(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 8),
                                    color: AppColors.secondary,
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                              'Đã gửi lời mời kết bạn tới ${user.displayName}'),
                                        ),
                                      );
                                    },
                                    child: Text('Kết bạn',
                                        style: AppTheme.body(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors
                                                .secondaryForeground)),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _MockUser {
  final String id;
  final String username;
  final String displayName;
  const _MockUser(
      {required this.id,
      required this.username,
      required this.displayName});
}

const _mockUsers = [
  _MockUser(id: 'u10', username: 'anhvu', displayName: 'Anh Vũ'),
  _MockUser(id: 'u11', username: 'thanhdat', displayName: 'Thành Đạt'),
  _MockUser(id: 'u12', username: 'maily', displayName: 'Mai Ly'),
  _MockUser(id: 'u13', username: 'ducminh', displayName: 'Đức Minh'),
  _MockUser(id: 'u14', username: 'thuylinh', displayName: 'Thùy Linh'),
];

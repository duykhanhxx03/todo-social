import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          decoration: const InputDecoration(
            hintText: 'Tìm theo username...',
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
      ),
      body: _isSearching
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
              ? const EmptyStateWidget(
                  icon: Icons.search,
                  title: 'Tìm bạn bè',
                  subtitle: 'Nhập username để tìm kiếm',
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final user = _results[index];
                    return Card(
                      child: ListTile(
                        leading: AppAvatar(displayName: user.displayName),
                        title: Text(
                          user.displayName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text('@${user.username}'),
                        trailing: FilledButton.tonal(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Đã gửi lời mời kết bạn tới ${user.displayName}'),
                              ),
                            );
                          },
                          child: const Text('Kết bạn'),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}

class _MockUser {
  final String id;
  final String username;
  final String displayName;

  const _MockUser({
    required this.id,
    required this.username,
    required this.displayName,
  });
}

const _mockUsers = [
  _MockUser(id: 'u10', username: 'anhvu', displayName: 'Anh Vũ'),
  _MockUser(id: 'u11', username: 'thanhdat', displayName: 'Thành Đạt'),
  _MockUser(id: 'u12', username: 'maily', displayName: 'Mai Ly'),
  _MockUser(id: 'u13', username: 'ducminh', displayName: 'Đức Minh'),
  _MockUser(id: 'u14', username: 'thuylinh', displayName: 'Thùy Linh'),
];

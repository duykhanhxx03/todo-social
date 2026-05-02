import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../data/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _displayNameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _displayNameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await ref.read(authProvider.notifier).register(
          _emailController.text.trim(),
          _passwordController.text,
          _displayNameController.text.trim(),
          _usernameController.text.trim(),
        );
    if (success && mounted) {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(
                20, MediaQuery.of(context).padding.top + 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.card,
              border: Border(
                  bottom: BorderSide(color: AppColors.border, width: 4)),
            ),
            child: Row(
              children: [
                NeoIconButton(
                  size: 48,
                  onTap: () => context.go('/login'),
                  child: PhosphorIcon(PhosphorIcons.arrowLeft(PhosphorIconsStyle.bold), size: 24),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Tạo tài khoản',
                        style: AppTheme.heading(fontSize: 28)),
                    const SizedBox(height: 8),
                    Text('Bắt đầu hành trình kỷ luật cùng bạn bè',
                        style: AppTheme.body(
                            color: AppColors.mutedForeground)),
                    const SizedBox(height: 32),
                    NeoTextField(
                      controller: _displayNameController,
                      labelText: 'Tên hiển thị',
                      hintText: 'Nhập tên của bạn',
                      prefixIcon: SizedBox(
                        width: 48,
                        child: Center(child: PhosphorIcon(PhosphorIcons.user(PhosphorIconsStyle.bold), size: 22)),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Vui lòng nhập tên';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    NeoTextField(
                      controller: _usernameController,
                      labelText: 'Username',
                      hintText: 'Chọn username',
                      prefixIcon: const SizedBox(
                        width: 48,
                        child: Center(child: Text('@', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Vui lòng nhập username';
                        }
                        if (v.length < 3) {
                          return 'Username tối thiểu 3 ký tự';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    NeoTextField(
                      controller: _emailController,
                      labelText: 'Email',
                      hintText: 'Nhập email của bạn',
                      keyboardType: TextInputType.emailAddress,
                      prefixIcon: SizedBox(
                        width: 48,
                        child: Center(child: PhosphorIcon(PhosphorIcons.envelope(PhosphorIconsStyle.bold), size: 22)),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Vui lòng nhập email';
                        }
                        if (!v.contains('@')) {
                          return 'Email không hợp lệ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    NeoTextField(
                      controller: _passwordController,
                      labelText: 'Mật khẩu',
                      hintText: 'Tối thiểu 8 ký tự',
                      obscureText: _obscurePassword,
                      prefixIcon: SizedBox(
                        width: 48,
                        child: Center(child: PhosphorIcon(PhosphorIcons.key(PhosphorIconsStyle.bold), size: 22)),
                      ),
                      suffixIcon: GestureDetector(
                        onTap: () => setState(
                            () => _obscurePassword = !_obscurePassword),
                        child: Padding(
                          padding: const EdgeInsets.only(right: 12),
                          child: PhosphorIcon(
                            _obscurePassword
                                ? PhosphorIcons.eye(PhosphorIconsStyle.bold)
                                : PhosphorIcons.eyeSlash(PhosphorIconsStyle.bold),
                            size: 22,
                            color: AppColors.mutedForeground,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Vui lòng nhập mật khẩu';
                        }
                        if (v.length < 8) {
                          return 'Mật khẩu tối thiểu 8 ký tự';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    NeoTextField(
                      controller: _confirmPasswordController,
                      labelText: 'Xác nhận mật khẩu',
                      hintText: 'Nhập lại mật khẩu',
                      obscureText: _obscurePassword,
                      prefixIcon: SizedBox(
                        width: 48,
                        child: Center(child: PhosphorIcon(PhosphorIcons.keyReturn(PhosphorIconsStyle.bold), size: 22)),
                      ),
                      validator: (v) {
                        if (v != _passwordController.text) {
                          return 'Mật khẩu không khớp';
                        }
                        return null;
                      },
                    ),
                    if (authState.error != null) ...[
                      const SizedBox(height: 16),
                      NeoCard(
                        color: AppColors.destructive
                            .withValues(alpha: 0.1),
                        borderWidth: 3,
                        shadow: const [],
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          authState.error!,
                          style: AppTheme.body(
                              color: AppColors.destructive),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    NeoButton(
                      onTap: authState.isLoading
                          ? null
                          : _handleRegister,
                      child: Center(
                        child: authState.isLoading
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white),
                              )
                            : Text('Đăng ký',
                                style: AppTheme.body(
                                    fontWeight: FontWeight.w800,
                                    color:
                                        AppColors.primaryForeground)),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Đã có tài khoản? ',
                            style: AppTheme.body(
                                color: AppColors.mutedForeground)),
                        GestureDetector(
                          onTap: () => context.go('/login'),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Text('Đăng nhập',
                                style: AppTheme.body(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

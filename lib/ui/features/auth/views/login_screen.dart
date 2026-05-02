import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import '../../../../data/providers.dart';
import '../../../core/theme.dart';
import '../../../core/widgets.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) return;
    final success = await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );
    if (success && mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                PhosphorIcon(
                    PhosphorIcons.fire(PhosphorIconsStyle.fill),
                    size: 72,
                    color: AppColors.accent),
                const SizedBox(height: 16),
                Text(
                  'Social Todo',
                  style: AppTheme.heading(
                      fontSize: 36, color: AppColors.primary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Accountability với bạn bè',
                  style: AppTheme.body(color: AppColors.mutedForeground),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 48),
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
                    if (v == null || v.isEmpty) return 'Vui lòng nhập email';
                    if (!v.contains('@')) return 'Email không hợp lệ';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                NeoTextField(
                  controller: _passwordController,
                  labelText: 'Mật khẩu',
                  hintText: 'Nhập mật khẩu',
                  obscureText: _obscurePassword,
                  prefixIcon: SizedBox(
                    width: 48,
                    child: Center(child: PhosphorIcon(PhosphorIcons.key(PhosphorIconsStyle.bold), size: 22)),
                  ),
                  suffixIcon: GestureDetector(
                    onTap: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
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
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tính năng đặt lại mật khẩu sắp có!')),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text('Quên mật khẩu?',
                          style: AppTheme.body(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800)),
                    ),
                  ),
                ),
                if (authState.error != null) ...[
                  const SizedBox(height: 8),
                  NeoCard(
                    color: AppColors.destructive.withValues(alpha: 0.1),
                    borderWidth: 3,
                    shadow: const [],
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      authState.error!,
                      style:
                          AppTheme.body(color: AppColors.destructive),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                NeoButton(
                  onTap: authState.isLoading ? null : _handleLogin,
                  child: Center(
                    child: authState.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text('Đăng nhập',
                            style: AppTheme.body(
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryForeground)),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Chưa có tài khoản? ',
                        style: AppTheme.body(
                            color: AppColors.mutedForeground)),
                    GestureDetector(
                      onTap: () => context.go('/register'),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text('Đăng ký',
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
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_text_field.dart';
import 'signup_screen.dart';

/// Log in with email + password. Shown until a user is signed in.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    // Login is always light (white), even though the chat inside is dark.
    return Theme(
      data: AppTheme.light,
      child: Scaffold(
        backgroundColor: AppColors.light.background,
        body: AuthLayout(form: _LoginForm(auth: auth)),
      ),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({required this.auth});

  final AuthController auth;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Welcome back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Log in to your AI Chat Assistant',
                textAlign: TextAlign.center,
                style: TextStyle(color: colors.muted, fontSize: 15),
              ),
              const SizedBox(height: 28),
              AuthCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AuthTextField(
                      controller: auth.emailController,
                      hint: 'Email',
                      icon: Icons.email_outlined,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => AuthTextField(
                        controller: auth.passwordController,
                        hint: 'Password',
                        icon: Icons.lock_outline,
                        obscureText: auth.obscurePassword.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            auth.obscurePassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: colors.muted,
                          ),
                          onPressed: auth.togglePasswordVisibility,
                        ),
                        onSubmitted: (_) => auth.signIn(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(() {
                      final err = auth.errorMessage.value;
                      if (err == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Text(
                          err,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }),
                    Obx(
                      () => FilledButton(
                        onPressed: auth.isLoading.value
                            ? null
                            : () => auth.signIn(),
                        style: FilledButton.styleFrom(
                          backgroundColor: colors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: auth.isLoading.value
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Log in',
                                style: TextStyle(fontSize: 16),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: TextStyle(color: colors.muted),
                  ),
                  TextButton(
                    onPressed: () {
                      auth.clearError();
                      Get.to(() => const SignUpScreen());
                    },
                    child: Text(
                      'Sign up',
                      style: TextStyle(color: colors.accent),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 14, color: colors.muted),
                  const SizedBox(width: 6),
                  Text(
                    'Your chats are saved to your account',
                    style: TextStyle(color: colors.muted, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_card.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_text_field.dart';

/// Create an account with email + password. Logs in straight away.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    // Sign up is always light (white), even though the chat inside is dark.
    return Theme(
      data: AppTheme.light,
      child: Scaffold(
        backgroundColor: AppColors.light.background,
        body: AuthLayout(form: _SignUpForm(auth: auth)),
      ),
    );
  }
}

class _SignUpForm extends StatelessWidget {
  const _SignUpForm({required this.auth});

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
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: colors.muted),
                  onPressed: () {
                    auth.clearError();
                    Get.back();
                  },
                ),
              ),
              Text(
                'Create account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Start chatting with AI',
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
                      ),
                    ),
                    const SizedBox(height: 12),
                    Obx(
                      () => AuthTextField(
                        controller: auth.confirmPasswordController,
                        hint: 'Confirm password',
                        icon: Icons.lock_outline,
                        obscureText: auth.obscureConfirmPassword.value,
                        suffixIcon: IconButton(
                          icon: Icon(
                            auth.obscureConfirmPassword.value
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            color: colors.muted,
                          ),
                          onPressed:
                              auth.toggleConfirmPasswordVisibility,
                        ),
                        onSubmitted: (_) => auth.signUp(),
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
                            : () => auth.signUp(),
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
                                'Sign up',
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
                    'Already have an account? ',
                    style: TextStyle(color: colors.muted),
                  ),
                  TextButton(
                    onPressed: () {
                      auth.clearError();
                      Get.back();
                    },
                    child: Text(
                      'Log in',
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

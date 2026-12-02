import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_mark.dart';
import '../widgets/auth_round_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_waves.dart';

/// Create an account with email + password. Logs in straight away.
/// Same reference style as the login screen: white background,
/// orange wave on top, blue wave at the bottom, underlined fields,
/// round arrow button.
class SignUpScreen extends StatelessWidget {
  const SignUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    // Sign up is always light (white), even though the chat inside is dark.
    return Theme(
      data: AppTheme.light,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: AuthWaves(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 24,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: AuthGlassCard(child: _SignUpForm(auth: auth)),
                ),
              ),
            ),
          ),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AuthLogoMark()),
        const SizedBox(height: 16),
        Text(
          'Sign up',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.text,
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 28),
        AuthTextField(
          controller: auth.emailController,
          hint: 'Email',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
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
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: Obx(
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
                    onPressed: auth.toggleConfirmPasswordVisibility,
                  ),
                  onSubmitted: (_) => auth.signUp(),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Obx(
              () => AuthRoundButton(
                isLoading: auth.isLoading.value,
                onPressed: () => auth.signUp(),
              ),
            ),
          ],
        ),
        Obx(() {
          final err = auth.errorMessage.value;
          if (err == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 16),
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
        const SizedBox(height: 32),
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
              child: const Text(
                'Log in',
                style: TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

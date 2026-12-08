import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_glass_card.dart';
import '../widgets/auth_logo_mark.dart';
import '../widgets/auth_round_button.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/auth_waves.dart';
import 'signup_screen.dart';

/// Log in with email + password. Shown until a user is signed in.
/// Reference style: white background, orange wave on top, blue wave
/// at the bottom, underlined fields, round arrow button.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    // Login is always light (white), even though the chat inside is dark.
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
                  child: AuthGlassCard(child: _LoginForm(auth: auth)),
                ),
              ),
            ),
          ),
        ),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AuthLogoMark()),
        const SizedBox(height: 16),
        Text(
          'Login',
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
        Row(
          children: [
            Expanded(
              child: Obx(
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
            ),
            const SizedBox(width: 16),
            Obx(
              () => AuthRoundButton(
                isLoading: auth.isLoading.value,
                onPressed: () => auth.signIn(),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => auth.sendPasswordReset(),
            style: TextButton.styleFrom(
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
            ),
            child: Text(
              'Forgot ?',
              style: TextStyle(color: colors.muted),
            ),
          ),
        ),
        Obx(() {
          final err = auth.errorMessage.value;
          if (err == null) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 8),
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
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                "Don't have an account? ",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.muted),
              ),
            ),
            TextButton(
              onPressed: () {
                auth.clearError();
                Get.to(() => const SignUpScreen());
              },
              style: TextButton.styleFrom(
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
              ),
              child: const Text(
                'Register',
                style: TextStyle(
                  color: Color(0xFFFF6B35),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        OutlinedButton(
          onPressed: () => auth.continueAsGuest(),
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.accent,
            side: BorderSide(color: colors.accent),
            padding: const EdgeInsets.symmetric(vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text(
            'Continue as Guest',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Chats stay on this device only',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.muted, fontSize: 12),
        ),
      ],
    );
  }
}

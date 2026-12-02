import 'package:flutter/material.dart';

import 'auth_logo.dart';

/// The branded side of the login / sign up screens: a deep navy panel
/// with the app's name, tagline and what it does. On wide screens it
/// sits on the left; on phones [AuthBrandHeader] is used instead.
class AuthBrandPanel extends StatelessWidget {
  const AuthBrandPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0B0F19),
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          AuthLogo(),
          SizedBox(height: 24),
          Text(
            'AI Chat Assistant',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 10),
          Text(
            'Chat with Google Gemini.\nYour chats, saved to your account.',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          SizedBox(height: 36),
          _FeatureRow(
            icon: Icons.chat_bubble_outline,
            text: 'Chat with Gemini AI',
          ),
          SizedBox(height: 16),
          _FeatureRow(
            icon: Icons.cloud_done_outlined,
            text: 'Chats saved to your account',
          ),
          SizedBox(height: 16),
          _FeatureRow(
            icon: Icons.tune,
            text: 'Switch models anytime',
          ),
        ],
      ),
    );
  }
}

/// Compact branded band for phones: logo, name and tagline on navy.
class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0B0F19),
      padding: const EdgeInsets.fromLTRB(24, 36, 24, 28),
      child: Column(
        children: const [
          AuthLogo(),
          SizedBox(height: 14),
          Text(
            'AI Chat Assistant',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Chat with Google Gemini',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: const Color(0xFF3B82F6).withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: const Color(0xFF3B82F6), size: 20),
        ),
        const SizedBox(width: 12),
        Text(
          text,
          style: const TextStyle(color: Colors.white, fontSize: 15),
        ),
      ],
    );
  }
}

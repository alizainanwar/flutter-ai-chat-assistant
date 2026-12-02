import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The app's mark on the login / sign up screens: a sparkle in a tile.
/// On the blue brand panel, [inverse] makes the tile white with a blue icon.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key, this.inverse = false});

  final bool inverse;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final tileColor = inverse ? Colors.white : colors.accent;
    final iconColor =
        inverse ? const Color(0xFF3B82F6) : Colors.white;
    return Center(
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: tileColor.withValues(alpha: 0.35),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Icon(
          Icons.auto_awesome,
          color: iconColor,
          size: 36,
        ),
      ),
    );
  }
}

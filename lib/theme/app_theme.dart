import 'package:flutter/material.dart';

/// All colors of the app, in one light set (white). Widgets read them with
/// `AppColors.of(context)`. The app is light only — no dark theme.
/// No gradients anywhere.
class AppColors {
  const AppColors({
    required this.background,
    required this.surface,
    required this.field,
    required this.fieldBorder,
    required this.chip,
    required this.border,
    required this.cardBorder,
    required this.text,
    required this.muted,
    required this.hint,
    required this.aiBubble,
    required this.aiText,
    required this.aiTime,
    required this.userBubble,
    required this.userText,
    required this.accent,
    required this.accentSoft,
    required this.accentBright,
    required this.primary,
    required this.success,
    required this.selectedTile,
  });

  /// The app's colors. The app is light only, so this always returns the
  /// light set.
  static AppColors of(BuildContext context) => light;

  static const light = AppColors(
    background: Colors.white,
    surface: Color(0xFFF1F5F9),
    field: Colors.white,
    fieldBorder: Color(0xFFE2E8F0),
    chip: Color(0xFFF1F5F9),
    border: Color(0xFFE2E8F0),
    cardBorder: Color(0xFFE2E8F0),
    text: Color(0xFF0F172A),
    muted: Color(0xFF64748B),
    hint: Color(0xFF94A3B8),
    aiBubble: Color(0xFFF8FAFC),
    aiText: Color(0xFF0F172A),
    aiTime: Color(0xFF64748B),
    userBubble: Color(0xFF2563EB),
    userText: Colors.white,
    accent: Color(0xFF2563EB),
    accentSoft: Color(0xFF3B82F6),
    accentBright: Color(0xFF2563EB),
    primary: Color(0xFF2563EB),
    success: Color(0xFF22C55E),
    selectedTile: Color(0xFFF1F5F9),
  );

  /// Screen, AppBar and sidebar background.
  final Color background;

  /// Raised surfaces: AppBar buttons, selected chat.
  final Color surface;

  /// Message input field background.
  final Color field;

  /// Message input field border.
  final Color fieldBorder;

  /// Small chips: image preview, attach button.
  final Color chip;

  /// Dividers: AppBar bottom, sidebar edge, input top border.
  final Color border;

  /// Assistant bubble border.
  final Color cardBorder;

  /// Main text on the background.
  final Color text;

  /// Secondary text and icons.
  final Color muted;

  /// Input placeholder text.
  final Color hint;

  /// Assistant message bubble.
  final Color aiBubble;

  /// Text inside the assistant bubble.
  final Color aiText;

  /// Timestamp inside the assistant bubble.
  final Color aiTime;

  /// User message bubble.
  final Color userBubble;

  /// Text inside the user bubble.
  final Color userText;

  /// Buttons, send button, links.
  final Color accent;

  /// Light blue: avatar icon, typing dots, cursor.
  final Color accentSoft;

  /// Brighter blue: attach button icon.
  final Color accentBright;

  /// Primary blue: AppBar avatar tint.
  final Color primary;

  /// Green "online" dot.
  final Color success;

  /// Selected chat row in the sidebar.
  final Color selectedTile;
}

/// The Material theme for the app shell.
/// Widget colors come from [AppColors]; this covers dialogs, snackbars
/// and other framework widgets.
class AppTheme {
  static ThemeData get light => ThemeData(
        brightness: Brightness.light,
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2563EB),
          surface: Color(0xFFF1F5F9),
        ),
        scaffoldBackgroundColor: AppColors.light.background,
        useMaterial3: true,
      );
}

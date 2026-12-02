import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Suggested prompt chips shown above the input on a fresh chat.
/// Tapping one sends it as a message. Styled to the current theme,
/// no gradients.
class SuggestedPrompts extends StatelessWidget {
  const SuggestedPrompts({super.key, required this.onPrompt});

  /// Called with the tapped prompt text.
  final void Function(String prompt) onPrompt;

  static const _prompts = <(String, IconData)>[
    ('Write a poem', Icons.auto_stories_outlined),
    ('Explain Flutter', Icons.code_rounded),
    ('Give me a study plan', Icons.school_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (label, icon) in _prompts)
            _PromptChip(
              label: label,
              icon: icon,
              onTap: () => onPrompt(label),
            ),
        ],
      ),
    );
  }
}

/// One tappable prompt chip — chip background, accent icon, plain text.
class _PromptChip extends StatelessWidget {
  const _PromptChip({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: colors.chip,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: colors.accentSoft),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  color: colors.text,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

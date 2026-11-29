import 'package:flutter/material.dart';

/// Dialog to paste the free Gemini API key.
/// The key is saved on the device only — never in code or in Git.
class ApiKeyDialog extends StatefulWidget {
  const ApiKeyDialog({
    super.key,
    required this.onSave,
    this.currentKey = '',
  });

  final ValueChanged<String> onSave;
  final String currentKey;

  @override
  State<ApiKeyDialog> createState() => _ApiKeyDialogState();
}

class _ApiKeyDialogState extends State<ApiKeyDialog> {
  late final TextEditingController _keyController;
  bool _showKey = false;

  @override
  void initState() {
    super.initState();
    _keyController = TextEditingController(text: widget.currentKey);
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gemini API Key'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paste your free key from Google AI Studio '
            '(aistudio.google.com). It stays on your device only.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _keyController,
            obscureText: !_showKey,
            decoration: InputDecoration(
              hintText: 'Your Gemini API key',
              border: const OutlineInputBorder(),
              suffixIcon: IconButton(
                icon: Icon(
                  _showKey ? Icons.visibility_off : Icons.visibility,
                ),
                onPressed: () => setState(() => _showKey = !_showKey),
              ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _keyController.text.trim().isEmpty
              ? null
              : () {
                  widget.onSave(_keyController.text);
                  Navigator.of(context).pop();
                },
          child: const Text('Save'),
        ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// One chat bubble — the user's own design, theme-aware.
/// User messages on the right (solid blue), assistant messages on the left
/// (dark card in dark theme, light card in light theme).
/// Text is selectable; every bubble has a 3-dot menu with Copy and Reply.
/// Reply quotes that message above the input, and the reply carries
/// the quote with it.
class MessageBubble extends StatelessWidget {
  const MessageBubble(this.message, {super.key, this.onReply});

  final ChatMessage message;

  /// Called when the reply button on this bubble is tapped.
  final VoidCallback? onReply;

  String _time(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  /// Markdown styling for AI replies, in the chat's own theme colors —
  /// **bold** shows as bold, *italic* as italic, and so on.
  MarkdownStyleSheet _mdStyle(BuildContext context, AppColors colors) {
    final text = TextStyle(
      color: colors.aiText,
      fontSize: 15,
      height: 1.6,
    );
    return MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
      p: text,
      strong: text.copyWith(fontWeight: FontWeight.w700),
      em: text.copyWith(fontStyle: FontStyle.italic),
      a: text.copyWith(color: colors.accent),
      code: TextStyle(
        color: colors.aiText,
        backgroundColor: colors.chip,
        fontSize: 13,
      ),
      codeblockDecoration: BoxDecoration(
        color: colors.chip,
        borderRadius: BorderRadius.circular(10),
      ),
      h1: text.copyWith(fontSize: 20, fontWeight: FontWeight.w700),
      h2: text.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
      h3: text.copyWith(fontSize: 16, fontWeight: FontWeight.w700),
      listBullet: text,
      blockquote: text.copyWith(color: colors.muted),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: colors.accent, width: 3)),
      ),
    );
  }

  void _showImage(BuildContext context, AppColors colors) {
    Get.dialog(
      Dialog(
        backgroundColor: colors.background,
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: InteractiveViewer(
            child: Image.memory(
              message.imageBytes!,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isUser = message.isUser;
    final maxWidth = MediaQuery.of(context).size.width > 700
        ? 580.0
        : MediaQuery.of(context).size.width * 0.82;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 9,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment:
              isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isUser) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: Image.asset(
                  'assets/images/qyvero_mark.png',
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 10),
            ],
            Flexible(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: isUser ? colors.userBubble : colors.aiBubble,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(19),
                      topRight: const Radius.circular(19),
                      bottomLeft: Radius.circular(isUser ? 19 : 5),
                      bottomRight: Radius.circular(isUser ? 5 : 19),
                    ),
                    border: isUser
                        ? null
                        : Border.all(
                            color: colors.cardBorder,
                            width: 1,
                          ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.12),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (message.isReply)
                        Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding:
                              const EdgeInsets.fromLTRB(10, 7, 10, 7),
                          decoration: BoxDecoration(
                            color: isUser
                                ? Colors.white.withValues(alpha: 0.14)
                                : colors.chip,
                            borderRadius: BorderRadius.circular(10),
                            border: Border(
                              left: BorderSide(
                                color: colors.accent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                message.replyToIsUser
                                    ? 'You'
                                    : 'AI',
                                style: TextStyle(
                                  color: isUser
                                      ? Colors.white
                                      : colors.accentSoft,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                message.replyToText!,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: isUser
                                      ? Colors.white
                                          .withValues(alpha: 0.85)
                                      : colors.muted,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (message.hasPdf)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? Colors.white.withValues(alpha: 0.14)
                                : colors.chip,
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.picture_as_pdf_rounded,
                                color: Colors.redAccent,
                                size: 22,
                              ),
                              const SizedBox(width: 9),
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      message.pdfName ?? 'PDF',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                            : colors.text,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'PDF',
                                      style: TextStyle(
                                        color: isUser
                                            ? Colors.white
                                                .withValues(alpha: 0.7)
                                            : colors.muted,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (message.hasImage)
                        GestureDetector(
                          onTap: () => _showImage(context, colors),
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(13),
                              child: Image.memory(
                                message.imageBytes!,
                                width: 260,
                                height: 190,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      if (message.text.isNotEmpty)
                        isUser
                            ? SelectableText(
                                message.text,
                                style: TextStyle(
                                  color: colors.userText,
                                  fontSize: 15,
                                  height: 1.6,
                                  fontWeight: FontWeight.w400,
                                ),
                              )
                            : MarkdownBody(
                                data: message.text,
                                selectable: true,
                                styleSheet: _mdStyle(context, colors),
                              ),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          PopupMenuButton<String>(
                            icon: Icon(
                              Icons.more_vert_rounded,
                              size: 16,
                              color: isUser
                                  ? Colors.white.withValues(alpha: 0.75)
                                  : colors.muted,
                            ),
                            padding: EdgeInsets.zero,
                            onSelected: (value) {
                              if (value == 'copy') {
                                Clipboard.setData(
                                  ClipboardData(text: message.text),
                                );
                                Get.snackbar(
                                  'Copied',
                                  'Message copied to clipboard',
                                  snackPosition: SnackPosition.BOTTOM,
                                  backgroundColor: colors.aiBubble,
                                  colorText: colors.text,
                                  margin: const EdgeInsets.all(12),
                                  duration: const Duration(seconds: 2),
                                );
                              } else if (value == 'reply') {
                                onReply?.call();
                              }
                            },
                            itemBuilder: (context) => [
                              PopupMenuItem<String>(
                                value: 'copy',
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.copy_rounded,
                                      size: 16,
                                      color: colors.text,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Copy',
                                      style: TextStyle(
                                        color: colors.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (onReply != null)
                                PopupMenuItem<String>(
                                  value: 'reply',
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.reply_rounded,
                                        size: 16,
                                        color: colors.text,
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        'Reply',
                                        style: TextStyle(
                                          color: colors.text,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 5),
                          Text(
                            _time(message.time),
                            style: TextStyle(
                              color: isUser
                                  ? colors.userText.withValues(alpha: 0.58)
                                  : colors.aiTime,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isUser) const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }
}

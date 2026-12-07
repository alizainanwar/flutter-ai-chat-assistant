import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:get/get.dart';

import '../models/chat_message.dart';
import '../theme/app_theme.dart';

/// One chat bubble — the user's own design, theme-aware.
/// User messages on the right (solid blue), assistant messages on the left
/// (dark card in dark theme, light card in light theme).
/// Bubbles hug their content up to a cap (580px max, or 80% of the chat
/// column when narrower) — a short message gets a small bubble.
/// Text is selectable. The action row (copy, delete, reply, time) is
/// hidden until the message is tapped, then it appears below the bubble,
/// right-aligned under it, for user and AI messages alike.
/// Reply quotes that message above the input, and the reply carries
/// the quote with it.
class MessageBubble extends StatefulWidget {
  const MessageBubble(this.message, {super.key, this.onReply, this.onDelete});

  final ChatMessage message;

  /// Called when the reply button on this bubble is tapped.
  final VoidCallback? onReply;

  /// Called when this message is deleted (after confirming).
  final VoidCallback? onDelete;

  @override
  State<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<MessageBubble> {
  /// Actions stay hidden until the user taps the message.
  bool _showActions = false;

  /// Where the last pointer-down on the bubble happened. A plain
  /// GestureDetector onTap never fires here: the SelectableText /
  /// Markdown inside the bubble claims the tap in the gesture arena.
  /// So a tap is detected from raw pointer events instead — down and
  /// up close together in space. A scroll drag moves too far to count
  /// as a tap, and long-press/drag text selection still works.
  Offset? _tapDownPosition;

  String _time(DateTime time) =>
      '${time.hour.toString().padLeft(2, '0')}:'
      '${time.minute.toString().padLeft(2, '0')}';

  /// Markdown styling for AI replies, in the chat's own theme colors —
  /// **bold** shows as bold, *italic* as italic, and so on.
  MarkdownStyleSheet _mdStyle(BuildContext context, AppColors colors) {
    final text = TextStyle(color: colors.aiText, fontSize: 15, height: 1.6);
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

  /// Copies this message's text and shows the 'Copied' note.
  void _copyMessage(AppColors colors) {
    Clipboard.setData(ClipboardData(text: widget.message.text));
    Get.snackbar(
      'Copied',
      'Message copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: colors.aiBubble,
      colorText: colors.text,
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 2),
    );
  }

  /// Delete is one tap away now, so ask first — there is no undo,
  /// the message is removed and the chat re-saves.
  void _confirmDelete(BuildContext context, AppColors colors) {
    Get.dialog(
      AlertDialog(
        title: const Text('Delete this message?'),
        content: const Text('This message will be permanently deleted.'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              Get.back();
              widget.onDelete?.call();
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
  }

  void _showImage(BuildContext context, AppColors colors) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.black,
        insetPadding: EdgeInsets.zero,
        shape: const RoundedRectangleBorder(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ImageViewer(bytes: widget.message.imageBytes!),
            Positioned(
              top: 14,
              right: 14,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.close, color: Colors.white),
                style: IconButton.styleFrom(backgroundColor: Colors.black54),
              ),
            ),
            const Positioned(
              bottom: 22,
              left: 0,
              right: 0,
              child: Text(
                'Pinch or double-tap to zoom',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
          ],
        ),
      ),
      barrierColor: Colors.black,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final message = widget.message;
    final onReply = widget.onReply;
    final onDelete = widget.onDelete;
    final isUser = message.isUser;

    // Measure the chat column itself, not the screen: on desktop the
    // docked sidebar (~250px) makes the column narrower than the
    // screen, so a screen-width bubble filled the whole column and
    // the user message looked just like the reply. Bubbles hug their
    // content up to a cap (580px max, or 80% of the column when the
    // column is narrower): a short message gets a small bubble that
    // ends where the text ends, a long one wraps at the cap. User on
    // the right, AI on the left, with clear empty space on the
    // opposite side.
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = math.min(580.0, constraints.maxWidth * 0.8);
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
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: isUser
                  ? MainAxisAlignment.end
                  : MainAxisAlignment.start,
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
                    // Max width only — the bubble hugs its content:
                    // a short message makes a small bubble that ends
                    // where the text ends, and a long one wraps at
                    // the cap. (It used to be tightFor(width), so
                    // every bubble was the same full width and a
                    // short message sat in a mostly empty box.)
                    constraints: BoxConstraints(maxWidth: maxWidth),
                    // IntrinsicWidth sizes the column to its widest
                    // child (the bubble, or the action row when it is
                    // shown) instead of the full cap: without it the
                    // column's stretch alignment forces every child
                    // to the incoming max width, so the bubble would
                    // stay full-width. With it the bubble hugs its
                    // content and the action row still sits at the
                    // bubble's right edge.
                    child: IntrinsicWidth(
                      child: Column(
                        // stretch: the bubble fills the column width
                        // (its own content width, or the action row's
                        // width when that is wider), and the action
                        // row's end-alignment keeps its icons at the
                        // bubble's right edge.
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                      children: [
                        Listener(
                          onPointerDown: (event) =>
                              _tapDownPosition = event.position,
                          onPointerUp: (event) {
                            final down = _tapDownPosition;
                            _tapDownPosition = null;
                            if (down != null &&
                                (event.position - down).distance < 12) {
                              setState(() => _showActions = !_showActions);
                            }
                          },
                          onPointerCancel: (_) => _tapDownPosition = null,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                            decoration: BoxDecoration(
                              color: isUser
                                  ? colors.userBubble
                                  : colors.aiBubble,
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
                                    padding: const EdgeInsets.fromLTRB(
                                      10,
                                      7,
                                      10,
                                      7,
                                    ),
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          message.replyToIsUser ? 'You' : 'AI',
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
                                                ? Colors.white.withValues(
                                                    alpha: 0.85,
                                                  )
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
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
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
                                                      ? Colors.white.withValues(
                                                          alpha: 0.7,
                                                        )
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
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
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
                              ],
                            ),
                          ),
                        ),
                        // Actions below the bubble, shown only after the
                        // message is tapped: copy, delete, reply — and
                        // the time close to them.
                        if (_showActions) ...[
                          const SizedBox(height: 4),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              GestureDetector(
                                onTap: () => _copyMessage(colors),
                                child: Icon(
                                  Icons.copy_rounded,
                                  size: 16,
                                  color: colors.muted,
                                ),
                              ),
                              if (onDelete != null) ...[
                                const SizedBox(width: 10),
                                Tooltip(
                                  message: 'Delete',
                                  child: GestureDetector(
                                    onTap: () =>
                                        _confirmDelete(context, colors),
                                    child: Icon(
                                      Icons.delete_outline_rounded,
                                      size: 16,
                                      color: colors.muted,
                                    ),
                                  ),
                                ),
                              ],
                              if (onReply != null) ...[
                                const SizedBox(width: 10),
                                GestureDetector(
                                  onTap: onReply,
                                  child: Icon(
                                    Icons.reply_rounded,
                                    size: 16,
                                    color: colors.muted,
                                  ),
                                ),
                              ],
                              const SizedBox(width: 8),
                              Text(
                                _time(message.time),
                                style: TextStyle(
                                  color: colors.muted,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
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
      },
    );
  }
}

/// Full-screen image viewer: pinch to zoom in/out, pan around, and
/// double-tap to toggle between fit and 2.5x zoom (centred on the
/// screen). Pinch alone was not enough on phones — the dialog was
/// small and the zoom had no room — so the viewer is now full screen.
class _ImageViewer extends StatefulWidget {
  const _ImageViewer({required this.bytes});

  final Uint8List bytes;

  @override
  State<_ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<_ImageViewer> {
  final _controller = TransformationController();
  bool _zoomed = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Double-tap toggles between fit and 2.5x, zoomed into the
  /// centre of the screen.
  void _onDoubleTap() {
    final size = MediaQuery.of(context).size;
    if (_zoomed) {
      _controller.value = Matrix4.identity();
    } else {
      _controller.value = Matrix4.identity()
        ..translate(size.width / 2, size.height / 2)
        ..scale(2.5)
        ..translate(-size.width / 2, -size.height / 2);
    }
    setState(() => _zoomed = !_zoomed);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: _onDoubleTap,
      child: InteractiveViewer(
        transformationController: _controller,
        minScale: 0.5,
        maxScale: 4.0,
        panEnabled: true,
        scaleEnabled: true,
        child: Center(child: Image.memory(widget.bytes, fit: BoxFit.contain)),
      ),
    );
  }
}

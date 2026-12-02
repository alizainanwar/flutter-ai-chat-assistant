import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/chat_controller.dart';
import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/chat_drawer.dart';
import '../widgets/chat_input.dart';
import '../widgets/message_bubble.dart';
import '../widgets/suggested_prompts.dart';

/// Main chat screen — the user's own professional dark navy design,
/// theme-aware (dark / light).
/// Wide screens (desktop/web): the sidebar docks on the left, ChatGPT
/// style, and the chat adjusts beside it. Phones: slide-over drawer.
/// Stateless — all state lives in ChatController.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    final theme = Get.find<ThemeController>();
    final colors = AppColors.of(context);
    final isWide = MediaQuery.of(context).size.width >= 900;

    final bodyContent = SafeArea(
      key: const ValueKey('chatBody'),
      child: Column(
        children: [
          Expanded(
            child: Obx(
              () => ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(12, 18, 12, 16),
                itemCount: c.messages.length + (c.isTyping.value ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == c.messages.length) {
                    return const Padding(
                      padding: EdgeInsets.only(
                        left: 8,
                        top: 10,
                        bottom: 10,
                      ),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _TypingDots(),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: MessageBubble(
                      c.messages[index],
                      onReply: () => c.startReply(c.messages[index]),
                    ),
                  );
                },
              ),
            ),
          ),
          // Suggested prompts on a fresh chat — hidden once the user
          // has sent a message.
          Obx(
            () => c.messages.any((m) => m.isUser)
                ? const SizedBox.shrink()
                : SuggestedPrompts(onPrompt: c.sendSuggestedPrompt),
          ),
          Container(
            decoration: BoxDecoration(
              color: colors.background,
              border: Border(
                top: BorderSide(
                  color: colors.border,
                  width: 1,
                ),
              ),
            ),
            child: ChatInput(
              controller: c.inputController,
              onSend: c.sendMessage,
              onPickImage: c.pickImage,
              onClearImage: c.clearPendingImage,
              pendingImage: c.pendingImage,
              replyTarget: c.replyTarget,
              onCancelReply: c.cancelReply,
              onPickPdf: c.pickPdf,
              onClearPdf: c.clearPendingPdf,
              pendingPdf: c.pendingPdf,
              pendingPdfName: c.pendingPdfName,
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: colors.background,
      drawer: isWide ? null : const ChatDrawer(),
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: colors.background,
        foregroundColor: colors.text,
        centerTitle: false,
        shape: Border(
          bottom: BorderSide(color: colors.border, width: 1),
        ),
        leading: isWide
            ? IconButton(
                icon: const Icon(Icons.view_sidebar_outlined),
                tooltip: 'Toggle sidebar',
                onPressed: c.toggleSidebar,
              )
            : null,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: colors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: colors.primary.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(
                Icons.auto_awesome_rounded,
                color: colors.accentSoft,
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'AI Assistant',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: colors.text,
                    letterSpacing: 0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      Icons.circle,
                      size: 7,
                      color: colors.success,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Ready to help you',
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        actions: [
          _TopBarButton(
            icon: theme.isDark.value ? Icons.light_mode : Icons.dark_mode,
            tooltip: 'Switch theme',
            onPressed: theme.toggleTheme,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: _TopBarButton(
              icon: Icons.delete_outline_rounded,
              tooltip: 'Delete chat',
              onPressed: c.deleteCurrentChat,
            ),
          ),
        ],
      ),
      body: isWide
          ? Obx(
              () => Row(
                children: [
                  if (c.sidebarOpen.value) ...[
                    SizedBox(
                      key: const ValueKey('sidebar'),
                      width: c.sidebarWidth.value,
                      child: const ChatSidebar(closeOnSelect: false),
                    ),
                    const _SidebarResizeHandle(),
                  ],
                  Expanded(child: bodyContent),
                ],
              ),
            )
          : bodyContent,
    );
  }
}

/// Draggable right edge of the docked sidebar: drag left/right to resize
/// it, double-click to go back to the default width.
class _SidebarResizeHandle extends StatefulWidget {
  const _SidebarResizeHandle();

  @override
  State<_SidebarResizeHandle> createState() => _SidebarResizeHandleState();
}

class _SidebarResizeHandleState extends State<_SidebarResizeHandle> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    final colors = AppColors.of(context);
    return MouseRegion(
      cursor: SystemMouseCursors.resizeLeftRight,
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          c.setSidebarWidth(c.sidebarWidth.value + details.delta.dx);
        },
        onDoubleTap: c.resetSidebarWidth,
        child: Tooltip(
          message: 'Drag to resize, double-click to reset',
          child: Container(
            width: 10,
            color: Colors.transparent,
            alignment: Alignment.center,
            child: Container(
              width: 2,
              color: _hovering ? colors.accent : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}

/// Small rounded button in the AppBar (theme toggle, sidebar toggle,
/// delete) — matches the app's container style.
class _TopBarButton extends StatelessWidget {
  const _TopBarButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.border),
        ),
        child: IconButton(
          icon: Icon(icon, color: colors.muted, size: 21),
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// Modern animated typing indicator.
class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _dot(double delay) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = (_controller.value + delay) % 1.0;
        final dy = -5 * math.sin(progress * math.pi);
        return Transform.translate(
          offset: Offset(0, dy),
          child: child,
        );
      },
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: AppColors.of(context).accentSoft,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 17,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.cardBorder,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dot(0.0),
          const SizedBox(width: 6),
          _dot(0.2),
          const SizedBox(width: 6),
          _dot(0.4),
        ],
      ),
    );
  }
}

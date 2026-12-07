import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../controllers/chat_controller.dart';
import '../controllers/model_controller.dart';
import '../models/chat_session.dart';
import '../theme/app_theme.dart';

/// Sidebar with all chats, ChatGPT style: New chat button + chat list.
/// Tap a chat to open it; the 3-dot menu on a chat renames or deletes it.
/// Custom reusable widget; all state lives in ChatController.
///
/// Used two ways: as a slide-over [ChatDrawer] on phones, and docked on
/// the left on wide screens (desktop/web). When docked, selecting a chat
/// must NOT close anything, so [closeOnSelect] is false there.
class ChatSidebar extends StatelessWidget {
  const ChatSidebar({super.key, this.closeOnSelect = true});

  final bool closeOnSelect;

  @override
  Widget build(BuildContext context) {
    final c = Get.find<ChatController>();
    final colors = AppColors.of(context);
    return Container(
      decoration: BoxDecoration(
        color: colors.background,
        border: Border(right: BorderSide(color: colors.border, width: 1)),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: FilledButton.icon(
                onPressed: () {
                  c.newChat();
                  if (closeOnSelect) Get.back();
                },
                icon: const Icon(Icons.add, size: 20),
                label: const Text('New chat'),
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                'Chats',
                style: TextStyle(
                  color: colors.muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Expanded(
              child: Obx(() {
                // Read observables here, in the Obx builder — not inside
                // the ListView itemBuilder below (GetX tracking gotcha).
                final list = c.sessions.toList();
                final activeId = c.activeSessionId.value;
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final session = list[index];
                    final isActive = session.id == activeId;
                    // Material wrapper: the sidebar's outer Container
                    // paints an opaque background (DecoratedBox), which
                    // hides the ListTile's selected color and tap ripple
                    // painted on the Material above it. This Material
                    // sits below the tile, so both show on top.
                    return Material(
                      color: Colors.transparent,
                      child: ListTile(
                        leading: Icon(
                          Icons.chat_bubble_outline,
                          size: 20,
                          color: colors.muted,
                        ),
                        title: Text(
                          session.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.text, fontSize: 14),
                        ),
                        selected: isActive,
                        selectedTileColor: colors.selectedTile,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        trailing: PopupMenuButton<String>(
                          icon: Icon(
                            Icons.more_vert,
                            size: 19,
                            color: colors.muted,
                          ),
                          tooltip: 'Chat options',
                          color: colors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: colors.border),
                          ),
                          onSelected: (value) {
                            if (value == 'rename') {
                              _showRenameDialog(context, c, session);
                            } else if (value == 'delete') {
                              c.deleteChat(session.id);
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'rename',
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.edit_outlined,
                                    size: 18,
                                    color: colors.muted,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Rename',
                                    style: TextStyle(color: colors.text),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.delete_outline,
                                    size: 19,
                                    color: Colors.redAccent,
                                  ),
                                  const SizedBox(width: 10),
                                  const Text(
                                    'Delete',
                                    style: TextStyle(color: Colors.redAccent),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        onTap: () {
                          c.switchChat(session.id);
                          if (closeOnSelect) Get.back();
                        },
                      ),
                    );
                  },
                );
              }),
            ),
            Divider(height: 1, color: colors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Model',
                    style: TextStyle(
                      color: colors.muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Obx(() {
                    final mc = Get.find<ModelController>();
                    return DropdownButtonFormField<String>(
                      value: mc.selectedModel.value,
                      isExpanded: true,
                      dropdownColor: colors.surface,
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: colors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: BorderSide(color: colors.border),
                        ),
                      ),
                      style: TextStyle(color: colors.text, fontSize: 14),
                      icon: Icon(Icons.arrow_drop_down, color: colors.muted),
                      items: ModelController.models.entries
                          .map(
                            (e) => DropdownMenuItem<String>(
                              value: e.key,
                              child: Text(e.value),
                            ),
                          )
                          .toList(),
                      onChanged: (id) {
                        if (id != null) mc.selectModel(id);
                      },
                    );
                  }),
                ],
              ),
            ),
            Divider(height: 1, color: colors.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Obx(() {
                final auth = Get.find<AuthController>();
                final isGuest = auth.isGuest.value;
                final email = auth.user.value?.email ?? '';
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isGuest)
                      Text(
                        'Guest',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.muted, fontSize: 12),
                      )
                    else if (email.isNotEmpty)
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.muted, fontSize: 12),
                      ),
                    TextButton.icon(
                      onPressed: () =>
                          isGuest ? auth.exitGuest() : auth.signOut(),
                      icon: Icon(
                        isGuest ? Icons.login : Icons.logout,
                        size: 18,
                      ),
                      label: Text(isGuest ? 'Log in' : 'Log out'),
                      style: TextButton.styleFrom(
                        foregroundColor: colors.muted,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

/// Slide-over sidebar for phones (narrow screens).
class ChatDrawer extends StatelessWidget {
  const ChatDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.of(context).background,
      child: const ChatSidebar(),
    );
  }
}

/// Rename dialog: the old name is selected, so the user can type
/// over it straight away. Saving calls [ChatController.renameChat].
void _showRenameDialog(
  BuildContext context,
  ChatController c,
  ChatSession session,
) {
  final colors = AppColors.of(context);
  final textController = TextEditingController(text: session.title);
  textController.selection = TextSelection(
    baseOffset: 0,
    extentOffset: textController.text.length,
  );

  void save() {
    c.renameChat(session.id, textController.text);
    Get.back();
  }

  Get.dialog(
    AlertDialog(
      backgroundColor: colors.background,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.border),
      ),
      title: Text(
        'Rename chat',
        style: TextStyle(color: colors.text),
      ),
      content: TextField(
        controller: textController,
        autofocus: true,
        style: TextStyle(color: colors.text),
        cursorColor: colors.accent,
        decoration: InputDecoration(
          hintText: 'Chat name',
          hintStyle: TextStyle(color: colors.muted),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: colors.border),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: colors.accent),
          ),
        ),
        onSubmitted: (_) => save(),
      ),
      actions: [
        TextButton(
          onPressed: () => Get.back(),
          child: Text('Cancel', style: TextStyle(color: colors.muted)),
        ),
        FilledButton(
          onPressed: save,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accent,
            foregroundColor: Colors.white,
          ),
          child: const Text('Save'),
        ),
      ],
    ),
  ).then((_) => textController.dispose());
}

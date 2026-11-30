import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/gemini_service.dart';

/// Holds the chat state.
/// Day 2: real replies from the Gemini API service.
/// Day 3: chat history saved with GetStorage, so messages survive restarts.
/// Sidebar (30 Nov): many chats, ChatGPT style — each chat has its own
/// title and messages, all saved separately in GetStorage.
class ChatController extends GetxController {
  final _gemini = Get.find<GeminiService>();
  final _storage = GetStorage();

  static const _sessionsKey = 'chat_sessions';
  static const _oldHistoryKey = 'chat_history';

  /// All chats, newest first. The screen only watches [messages].
  final sessions = <ChatSession>[].obs;
  final activeSessionId = ''.obs;

  /// Messages of the active chat — what the screen shows.
  final messages = <ChatMessage>[].obs;
  final inputController = TextEditingController();
  final isTyping = false.obs;

  /// Image picked for the next message, shown as a preview above the
  /// input until it is sent or removed.
  final pendingImage = Rxn<Uint8List>();
  String pendingImageMime = 'image/jpeg';

  /// Message the next reply answers — shown as a quote above the input
  /// until it is sent or cancelled. Cleared when the chat changes.
  final replyTarget = Rxn<ChatMessage>();

  /// Reply to a message: the input shows its quote until sent.
  void startReply(ChatMessage message) => replyTarget.value = message;

  /// Stop replying to the message (the X on the reply bar).
  void cancelReply() => replyTarget.value = null;

  /// Sidebar docked open on wide screens (desktop/web).
  /// Phones use the slide-over drawer instead.
  final sidebarOpen = true.obs;

  /// Shows or hides the docked sidebar on wide screens.
  void toggleSidebar() => sidebarOpen.value = !sidebarOpen.value;

  /// Docked sidebar width on wide screens — drag its right edge to resize.
  /// Saved, so it stays the way the customer left it.
  static const double defaultSidebarWidth = 280;
  static const double minSidebarWidth = 220;
  static const double maxSidebarWidth = 420;
  static const _sidebarWidthKey = 'sidebar_width';

  final sidebarWidth = defaultSidebarWidth.obs;

  /// Sets the sidebar width, clamped to the allowed range, and saves it.
  void setSidebarWidth(double width) {
    sidebarWidth.value = width.clamp(minSidebarWidth, maxSidebarWidth);
    _storage.write(_sidebarWidthKey, sidebarWidth.value);
  }

  /// Back to the default width (double-click the resize edge).
  void resetSidebarWidth() => setSidebarWidth(defaultSidebarWidth);

  @override
  void onInit() {
    super.onInit();
    final savedWidth = _storage.read(_sidebarWidthKey);
    if (savedWidth is num) {
      sidebarWidth.value =
          savedWidth.toDouble().clamp(minSidebarWidth, maxSidebarWidth);
    }
    if (!_loadSessions()) {
      sessions.add(_freshSession());
    }
    final active = sessions.first;
    activeSessionId.value = active.id;
    messages.assignAll(active.messages);
    _saveSessions();
  }

  ChatSession _freshSession() => ChatSession(
        id: _newId(),
        title: 'New chat',
        messages: [_welcomeMessage()],
      );

  ChatMessage _welcomeMessage() => ChatMessage(
        text: 'Hello! I am your AI assistant. Ask me anything.',
        isUser: false,
      );

  String _newId() => DateTime.now().millisecondsSinceEpoch.toString();

  /// Title from the first user message, one line, max 30 chars.
  String _titleFrom(String? text) {
    final clean = (text ?? '').replaceAll('\n', ' ').trim();
    if (clean.isEmpty) return 'New chat';
    return clean.length <= 30 ? clean : '${clean.substring(0, 30)}…';
  }

  ChatSession? _findSession(String id) {
    for (final s in sessions) {
      if (s.id == id) return s;
    }
    return null;
  }

  ChatSession? _activeSession() => _findSession(activeSessionId.value);

  /// Loads saved chats. Returns true if any were found.
  /// Migrates the old Day 3 single history into one chat.
  bool _loadSessions() {
    try {
      final saved = _storage.read<List>(_sessionsKey);
      if (saved != null && saved.isNotEmpty) {
        final loaded = saved
            .map(
              (e) => ChatSession.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            )
            .toList();
        if (loaded.isEmpty) return false;
        sessions.assignAll(loaded);
        return true;
      }
    } catch (_) {
      // Fall through to the Day 3 migration below.
    }
    try {
      final old = _storage.read<List>(_oldHistoryKey);
      if (old == null || old.isEmpty) return false;
      final oldMessages = old
          .map(
            (e) => ChatMessage.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList();
      if (oldMessages.isEmpty) return false;
      String? firstUserText;
      for (final m in oldMessages) {
        if (m.isUser) {
          firstUserText = m.text;
          break;
        }
      }
      sessions.add(
        ChatSession(
          id: _newId(),
          title: _titleFrom(firstUserText),
          messages: oldMessages,
        ),
      );
      _storage.remove(_oldHistoryKey);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Copies the active chat's messages into its session, then saves all.
  void _saveSessions() {
    final active = _activeSession();
    if (active != null) {
      active.messages
        ..clear()
        ..addAll(messages);
    }
    _storage.write(
      _sessionsKey,
      sessions.map((s) => s.toMap()).toList(),
    );
  }

  /// Starts a fresh chat and makes it active.
  void newChat() {
    _saveSessions();
    replyTarget.value = null;
    final session = _freshSession();
    sessions.insert(0, session);
    activeSessionId.value = session.id;
    messages.assignAll(session.messages);
    _saveSessions();
  }

  /// Switches to another chat from the sidebar.
  void switchChat(String id) {
    if (id == activeSessionId.value) return;
    final target = _findSession(id);
    if (target == null) return;
    _saveSessions();
    replyTarget.value = null;
    activeSessionId.value = id;
    messages.assignAll(target.messages);
  }

  /// Deletes one chat. Deleting the last chat starts a fresh one.
  void deleteChat(String id) {
    if (id == activeSessionId.value) replyTarget.value = null;
    sessions.removeWhere((s) => s.id == id);
    if (sessions.isEmpty) {
      final session = _freshSession();
      sessions.add(session);
      activeSessionId.value = session.id;
      messages.assignAll(session.messages);
    } else if (id == activeSessionId.value) {
      final next = sessions.first;
      activeSessionId.value = next.id;
      messages.assignAll(next.messages);
    }
    _saveSessions();
  }

  /// Deletes the chat that is open right now.
  void deleteCurrentChat() => deleteChat(activeSessionId.value);

  /// Renames a chat from the sidebar. Empty names are ignored.
  /// The new name sticks — the first-message auto-title only applies
  /// while the title is still 'New chat'.
  void renameChat(String id, String newTitle) {
    final session = _findSession(id);
    if (session == null) return;
    final clean = newTitle.trim();
    if (clean.isEmpty) return;
    session.title = clean;
    sessions.refresh();
    _saveSessions();
  }

  /// Picks an image from the gallery for the next message.
  /// Kept small (max 1024px, quality 75) so it stays light in storage.
  /// One attachment at a time: picking an image clears a pending PDF.
  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 75,
    );
    if (picked == null) return;
    pendingPdf.value = null;
    pendingPdfName.value = '';
    pendingImageMime = picked.mimeType ?? 'image/jpeg';
    pendingImage.value = await picked.readAsBytes();
  }

  /// Removes the picked image without sending it.
  void clearPendingImage() => pendingImage.value = null;

  /// PDF picked for the next message, shown as a preview above the input
  /// until it is sent or removed. Kept to 10 MB so it stays light in
  /// storage. One attachment at a time: picking a PDF clears a pending
  /// image.
  final pendingPdf = Rxn<Uint8List>();
  final pendingPdfName = ''.obs;

  Future<void> pickPdf() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );
    if (files.isEmpty) return;
    final file = files.first;
    final size = await file.length();
    if (size != null && size > 10 * 1024 * 1024) {
      Get.snackbar(
        'PDF too large',
        'Please pick a PDF under 10 MB.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
      return;
    }
    final bytes = await file.readAsBytes();
    pendingImage.value = null;
    pendingPdfName.value = file.name;
    pendingPdf.value = bytes;
  }

  /// Removes the picked PDF without sending it.
  void clearPendingPdf() {
    pendingPdf.value = null;
    pendingPdfName.value = '';
  }

  void sendMessage() {
    final text = inputController.text.trim();
    final image = pendingImage.value;
    final imageMime = pendingImageMime;
    final pdf = pendingPdf.value;
    final pdfName = pendingPdfName.value;
    if (text.isEmpty && image == null && pdf == null) return;
    inputController.clear();
    pendingImage.value = null;
    pendingPdf.value = null;
    pendingPdfName.value = '';
    // Attachment without a question: ask Gemini to describe it.
    var prompt = text;
    if (text.isEmpty && image != null) {
      prompt = 'Describe this image in detail.';
    } else if (text.isEmpty && pdf != null) {
      prompt = 'Summarize this PDF in detail.';
    }
    final reply = replyTarget.value;
    replyTarget.value = null;
    // Replying: tell Gemini which message this answers, so the reply
    // makes sense. The visible message stays just the user's text.
    if (reply != null) {
      prompt = 'In reply to ${reply.isUser ? 'my earlier message' : 'your message'}: '
          '"${reply.text}"\n\n$prompt';
    }
    final active = _activeSession();
    // First user message in this chat becomes its sidebar title.
    if (active != null &&
        active.title == 'New chat' &&
        !messages.any((m) => m.isUser)) {
      active.title = _titleFrom(
        text.isEmpty ? (pdf != null ? pdfName : 'Image') : text,
      );
    }
    final history = List<ChatMessage>.from(messages);
    messages.add(
      ChatMessage(
        text: text,
        isUser: true,
        imageBase64: image == null ? null : base64Encode(image),
        imageMime: imageMime,
        pdfBase64: pdf == null ? null : base64Encode(pdf),
        pdfName: pdf == null ? null : pdfName,
        replyToText: reply?.text,
        replyToIsUser: reply?.isUser ?? false,
      ),
    );
    _saveSessions();
    _askGemini(prompt, history, image, imageMime, pdf);
  }

  /// Asks Gemini for a reply. Typing indicator stays on until done.
  Future<void> _askGemini(
    String text,
    List<ChatMessage> history,
    Uint8List? image,
    String imageMime,
    Uint8List? pdf,
  ) async {
    isTyping.value = true;
    try {
      final reply = await _gemini.sendMessage(
        text,
        history,
        imageBytes: image,
        imageMime: imageMime,
        pdfBytes: pdf,
      );
      messages.add(ChatMessage(text: reply, isUser: false));
    } catch (_) {
      messages.add(
        ChatMessage(
          text:
              'Sorry, I could not reach Gemini right now. Please check your API key and internet connection, then try again.',
          isUser: false,
        ),
      );
    } finally {
      isTyping.value = false;
      _saveSessions();
    }
  }

  @override
  void onClose() {
    inputController.dispose();
    super.onClose();
  }
}

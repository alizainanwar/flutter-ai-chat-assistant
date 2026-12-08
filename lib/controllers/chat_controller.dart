import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';

import '../controllers/model_controller.dart';
import '../models/chat_message.dart';
import '../models/chat_session.dart';
import '../services/ai_fallback.dart';
import '../services/gemini_service.dart';
import '../services/groq_service.dart';

/// Holds the chat state.
/// Day 2: real replies from the Gemini API service.
/// Day 3: chat history saved with GetStorage, so messages survive restarts.
/// Sidebar (30 Nov): many chats, ChatGPT style — each chat has its own
/// title and messages, all saved separately in GetStorage.
class ChatController extends GetxController {
  final _gemini = Get.find<GeminiService>();
  final _groq = Get.find<GroqService>();
  final _storage = GetStorage();

  static const _sessionsKey = 'chat_sessions';
  static const _oldHistoryKey = 'chat_history';

  /// Local key for guest chats. Guest chats never leave this device:
  /// they are stored separately from account chats and never synced.
  static const _guestSessionsKey = 'chat_sessions_guest';

  /// Which account the local cache belongs to.
  static const _sessionsUidKey = 'chat_sessions_uid';

  /// Firestore, or null when Firebase is not initialised (tests, or a
  /// failed init) — cloud sync is best-effort, the local copy is the truth.
  FirebaseFirestore? get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  /// True while chatting as a guest (no account). Set by
  /// [enterGuestMode]/[exitGuestMode], which AuthController calls when
  /// the user continues as a guest or goes back to log in.
  final isGuestMode = false.obs;

  /// True when saved chats existed but could not be read (corrupt).
  /// While true, the app never saves over them — a fresh empty chat
  /// must not wipe the saved data just because the load failed.
  bool _localLoadCorrupt = false;

  /// The signed-in user's id, null when logged out.
  String? get _uid {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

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
    final loaded = _loadSessions();
    if (!loaded) {
      sessions.add(_freshSession());
    }
    final active = sessions.first;
    activeSessionId.value = active.id;
    messages.assignAll(active.messages);
    // Only save when the cache was genuinely empty — never overwrite
    // another account's saved chats on this device, and never save a
    // fresh empty chat over saved data the load could not read.
    if (!_localLoadCorrupt &&
        (loaded || _storage.read<String>(_sessionsUidKey) == null)) {
      _saveSessions();
    }
    // Per-account cloud sync: load this account's chats from Firestore,
    // and keep them fresh when the user logs in or out.
    _listenToAuth();
    _refreshFromCloud();
  }

  /// Reacts to log in / log out while the app is open.
  void _listenToAuth() {
    try {
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user == null) {
          _onLoggedOut();
        } else {
          _refreshFromCloud();
        }
      });
    } catch (_) {}
  }

  /// Logged out: clear the chats from the screen. The account's chats
  /// stay in Firestore and in the local cache — nothing is deleted.
  void _onLoggedOut() {
    replyTarget.value = null;
    sessions.clear();
    final fresh = _freshSession();
    sessions.add(fresh);
    activeSessionId.value = fresh.id;
    messages.assignAll(fresh.messages);
  }

  ChatSession _freshSession() => ChatSession(
        id: _newId(),
        title: 'New chat',
        messages: [_welcomeMessage()],
      );

  ChatMessage _welcomeMessage() => ChatMessage(
        text: 'Hello! I am QYVERO. Ask me anything.',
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
  /// One corrupt chat is skipped, the rest are kept. If saved data
  /// existed but nothing could be read, [_localLoadCorrupt] is set
  /// so the fresh session never overwrites it.
  /// [guest] picks the store: guest chats live under their own key
  /// and are never mixed with account chats. Defaults to the current
  /// mode ([isGuestMode]).
  bool _loadSessions({bool? guest}) {
    final useGuest = guest ?? isGuestMode.value;
    final key = useGuest ? _guestSessionsKey : _sessionsKey;
    try {
      final saved = _storage.read<List>(key);
      if (saved != null && saved.isNotEmpty) {
        // The local cache belongs to one account — never show another
        // account's chats from this device. Guests have no account.
        if (!useGuest) {
          final cachedUid = _storage.read<String>(_sessionsUidKey);
          final uid = _uid;
          if (cachedUid != null && uid != null && cachedUid != uid) {
            return false;
          }
        }
        final loaded = <ChatSession>[];
        for (final e in saved) {
          try {
            loaded.add(
              ChatSession.fromMap(
                Map<String, dynamic>.from(e as Map),
              ),
            );
          } catch (_) {
            // Skip one corrupt chat, keep the rest.
          }
        }
        if (loaded.isEmpty) {
          _localLoadCorrupt = true;
          return false;
        }
        sessions.assignAll(loaded);
        return true;
      }
    } catch (_) {
      // The saved list itself is unreadable — do not overwrite it.
      _localLoadCorrupt = true;
    }
    // Old single-history migration — account chats only; guest chats
    // start fresh and never pull in old account data.
    if (useGuest) return false;
    try {
      final old = _storage.read<List>(_oldHistoryKey);
      if (old == null || old.isEmpty) return false;
      final oldMessages = <ChatMessage>[];
      for (final e in old) {
        try {
          oldMessages.add(
            ChatMessage.fromMap(
              Map<String, dynamic>.from(e as Map),
            ),
          );
        } catch (_) {
          // Skip one corrupt message, keep the rest.
        }
      }
      if (oldMessages.isEmpty) {
        _localLoadCorrupt = true;
        return false;
      }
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
      _localLoadCorrupt = true;
      return false;
    }
  }

  /// Copies the active chat's messages into its session, then saves all —
  /// on this device and, when logged in, in the account's Firestore.
  /// Guest chats save locally only, under their own key.
  /// [guest] picks the store; defaults to the current mode.
  void _saveSessions({bool? guest}) {
    final useGuest = guest ?? isGuestMode.value;
    final active = _activeSession();
    if (active != null) {
      active.messages
        ..clear()
        ..addAll(messages);
    }
    _saveSessionsLocal(guest: useGuest);
    if (!useGuest) _saveSessionsToCloud();
  }

  /// Local copy (this device), tagged with the account it belongs to.
  /// Guest chats go under their own key and get no account tag.
  void _saveSessionsLocal({bool? guest}) {
    final useGuest = guest ?? isGuestMode.value;
    _storage.write(
      useGuest ? _guestSessionsKey : _sessionsKey,
      sessions.map((s) => s.toMap()).toList(),
    );
    if (!useGuest) {
      final uid = _uid;
      if (uid != null) _storage.write(_sessionsUidKey, uid);
    }
  }

  /// Cloud copy (the account): every chat as one Firestore document.
  /// Attachments are stripped — Firestore caps a document at 1 MB.
  /// Fire-and-forget: if it fails, the local copy still has the chats.
  /// Guests never reach here — they have no account to sync to.
  Future<void> _saveSessionsToCloud() async {
    if (isGuestMode.value) return;
    final uid = _uid;
    if (uid == null) return;
    final fs = _firestore;
    if (fs == null) return;
    try {
      final col = fs.collection('users').doc(uid).collection('chats');
      final batch = fs.batch();
      for (final s in sessions) {
        batch.set(col.doc(s.id), s.toCloudMap());
      }
      await batch.commit();
    } catch (_) {}
  }

  /// Loads this account's chats from Firestore and shows them.
  /// If the account has no chats yet, the chats on this device are
  /// uploaded instead, so nothing made before logging in is lost.
  /// Guests never sync: their chats live only on this device.
  Future<void> _refreshFromCloud() async {
    if (isGuestMode.value) return;
    final uid = _uid;
    if (uid == null) return;
    final fs = _firestore;
    if (fs == null) return;
    try {
      final snap = await fs
          .collection('users')
          .doc(uid)
          .collection('chats')
          .get();
      final loaded = <ChatSession>[];
      for (final doc in snap.docs) {
        try {
          loaded.add(ChatSession.fromMap(doc.data()));
        } catch (_) {
          // Skip one bad chat, keep the rest.
        }
      }
      if (loaded.isEmpty) {
        await _saveSessionsToCloud();
        return;
      }
      sessions.assignAll(loaded);
      final active = sessions.first;
      activeSessionId.value = active.id;
      messages.assignAll(active.messages);
      _saveSessionsLocal();
    } catch (_) {
      // Offline or Firestore not set up yet — local chats stay.
    }
  }

  /// Removes one chat from the account's Firestore as well.
  /// Guests have no cloud copy, so there is nothing to remove there.
  Future<void> _deleteSessionFromCloud(String id) async {
    if (isGuestMode.value) return;
    final uid = _uid;
    if (uid == null) return;
    final fs = _firestore;
    if (fs == null) return;
    try {
      await fs.collection('users').doc(uid).collection('chats').doc(id).delete();
    } catch (_) {}
  }

  /// Enters guest mode: the account chats are saved to their key,
  /// then the guest chats are loaded from their own local key
  /// (or a fresh chat). Guest chats never touch Firestore.
  void enterGuestMode() {
    _saveSessions(guest: false);
    isGuestMode.value = true;
    _reloadModeSessions();
  }

  /// Leaves guest mode: the guest chats are saved to their key,
  /// then the account chats are loaded back from their local key.
  /// Logging in afterwards refreshes them from Firestore as usual.
  void exitGuestMode() {
    _saveSessions(guest: true);
    isGuestMode.value = false;
    _reloadModeSessions();
  }

  /// Reloads the sessions for the current mode ([isGuestMode]):
  /// the store's saved chats, or a fresh chat when there are none.
  void _reloadModeSessions() {
    sessions.clear();
    _localLoadCorrupt = false;
    final loaded = _loadSessions();
    if (!loaded) sessions.add(_freshSession());
    final active = sessions.first;
    activeSessionId.value = active.id;
    messages.assignAll(active.messages);
    if (!_localLoadCorrupt) _saveSessions();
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
    _deleteSessionFromCloud(id);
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

  /// Deletes one message from the active chat (not the whole chat).
  /// Called from the message's 3-dot menu.
  void deleteMessage(ChatMessage message) {
    messages.remove(message);
    _saveSessions();
  }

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
    try {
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
    } catch (e) {
      Get.snackbar(
        'Image pick nahi hua',
        'App band kar ke dobara flutter run karo (hot restart nahi). Error: $e',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 5),
      );
    }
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
    try {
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
    } catch (e) {
      Get.snackbar(
        'PDF pick nahi hua',
        'App band kar ke dobara flutter run karo (hot restart nahi). Error: $e',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 5),
      );
    }
  }

  /// Removes the picked PDF without sending it.
  void clearPendingPdf() {
    pendingPdf.value = null;
    pendingPdfName.value = '';
  }

  /// Sends a suggested prompt chip as a message.
  void sendSuggestedPrompt(String prompt) {
    inputController.text = prompt;
    sendMessage();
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
    // Attachment without a question: ask the AI to describe it.
    var prompt = text;
    if (text.isEmpty && image != null) {
      prompt = 'Describe this image in detail.';
    } else if (text.isEmpty && pdf != null) {
      prompt = 'Summarize this PDF in detail.';
    }
    final reply = replyTarget.value;
    replyTarget.value = null;
    // Replying: tell the AI which message this answers, so the reply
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
    _askAi(prompt, history, image, imageMime, pdf);
  }

  /// Asks the selected AI for a reply — Groq when the sidebar model
  /// is a Groq model, Gemini otherwise. If the selected provider hits
  /// its limit (429) or is overloaded (503), the same request is
  /// retried with the next provider in the chain, at most twice:
  /// a limited Groq model retries with the other Groq model, then
  /// the default Gemini lite model; a limited Gemini model retries
  /// with Groq 120B, then Groq 20B (see [askWithFallback]).
  /// The note below never names a provider — the app must not mention
  /// Gemini (or any provider) in the user-visible UI.
  /// Image/PDF context goes through the same send function, so the
  /// fallback covers it too (Groq answers from the text only).
  static const fallbackNote =
      'Switched to the backup model — the first one hit its limit.';

  Future<void> _askAi(
    String text,
    List<ChatMessage> history,
    Uint8List? image,
    String imageMime,
    Uint8List? pdf,
  ) async {
    isTyping.value = true;
    try {
      // The model comes from the sidebar picker (ModelController).
      // Fall back to Gemini when it is not registered.
      final selectedId = Get.isRegistered<ModelController>()
          ? Get.find<ModelController>().selectedModel.value
          : ModelController.defaultModel;
      final isGroq = ModelController.isGroqModel(selectedId);
      final reply = await askWithFallback([
        () => isGroq
            ? _groq.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
              )
            : _gemini.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
              ),
        // Second try: the other Groq model when Groq was selected,
        // the Groq 120B model when Gemini was selected.
        () => isGroq
            ? _groq.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
                modelId: ModelController.otherGroqModel(selectedId),
              )
            : _groq.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
                modelId: ModelController.groqModel,
              ),
        // Last try: the default Gemini lite model when Groq was
        // selected, the Groq 20B model when Gemini was selected.
        () => isGroq
            ? _gemini.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
                modelId: ModelController.defaultModel,
              )
            : _groq.sendMessage(
                text,
                history,
                imageBytes: image,
                imageMime: imageMime,
                pdfBytes: pdf,
                modelId: ModelController.groqModelFast,
              ),
      ]);
      final replyText = reply.usedFallback
          ? '$fallbackNote\n\n${reply.text}'
          : reply.text;
      messages.add(ChatMessage(text: replyText, isUser: false));
    } catch (_) {
      messages.add(
        ChatMessage(
          text:
              'Sorry, I could not reach the AI right now. Please check your internet connection, then try again.',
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

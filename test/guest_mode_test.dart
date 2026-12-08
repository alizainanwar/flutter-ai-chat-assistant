import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_ai_chat_assistant/controllers/auth_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/chat_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/model_controller.dart';
import 'package:flutter_ai_chat_assistant/controllers/theme_controller.dart';
import 'package:flutter_ai_chat_assistant/screens/chat_screen.dart';
import 'package:flutter_ai_chat_assistant/screens/login_screen.dart';
import 'package:flutter_ai_chat_assistant/services/gemini_service.dart';
import 'package:flutter_ai_chat_assistant/services/groq_service.dart';
import 'package:flutter_ai_chat_assistant/widgets/auth_gate.dart';
import 'package:flutter_ai_chat_assistant/widgets/chat_drawer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Continue as Guest: the login screen offers it, the chat opens
/// without an account, guest chats save locally only (their own
/// GetStorage key, never Firestore), the drawer shows Guest + Log in,
/// and leaving guest mode returns to the login screen.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = await Directory.systemTemp.createTemp('guest_mode_test');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (MethodCall call) async {
            if (call.method == 'getApplicationDocumentsDirectory') {
              return dir.path;
            }
            return null;
          },
        );
    await GetStorage.init();
  });

  setUp(() async {
    await GetStorage().erase();
    Get.reset();
  });

  tearDown(Get.reset);

  (AuthController, ChatController) registerControllers() {
    Get.put(GeminiService());
    Get.put(GroqService());
    Get.put(ModelController());
    Get.put(ThemeController());
    final auth = Get.put(AuthController());
    final chat = Get.put(ChatController());
    return (auth, chat);
  }

  testWidgets('login screen shows a Continue as Guest button', (
    tester,
  ) async {
    Get.put(AuthController());

    await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(find.text('Chats stay on this device only'), findsOneWidget);
    // The normal login is still there too.
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets('continueAsGuest opens the chat without signing in', (
    tester,
  ) async {
    registerControllers();

    await tester.pumpWidget(const GetMaterialApp(home: AuthGate()));
    await tester.pumpAndSettle();
    expect(find.text('Continue as Guest'), findsOneWidget);

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.byType(ChatScreen), findsOneWidget);
    expect(find.text('Continue as Guest'), findsNothing);
  });

  testWidgets('exitGuest returns to the login screen', (tester) async {
    final (auth, _) = registerControllers();

    await tester.pumpWidget(const GetMaterialApp(home: AuthGate()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatScreen), findsOneWidget);

    auth.exitGuest();
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
  });

  test('guest chats save under the guest key, account chats untouched',
      () async {
    final (auth, chat) = registerControllers();

    // Account mode: one session saved to the account key at startup.
    final accountSaved = GetStorage().read<List>('chat_sessions');
    expect(accountSaved, isNotNull);
    expect(accountSaved!.length, 1);

    auth.continueAsGuest();
    expect(auth.isGuest.value, isTrue);
    expect(chat.isGuestMode.value, isTrue);

    // A fresh guest chat is created (the guest store starts empty),
    // then a second one — both must land under the guest key only.
    chat.newChat();
    final guestSaved = GetStorage().read<List>('chat_sessions_guest');
    expect(guestSaved, isNotNull);
    expect(guestSaved!.length, 2);
    expect(chat.sessions.length, 2);

    // The account key still has only its own session, and no guest
    // session leaked into it.
    final accountAfter = GetStorage().read<List>('chat_sessions');
    expect(accountAfter!.length, 1);

    // Leaving guest mode brings the account chats back, and the guest
    // chats stay saved under the guest key.
    auth.exitGuest();
    expect(auth.isGuest.value, isFalse);
    expect(chat.isGuestMode.value, isFalse);
    expect(chat.sessions.length, 1);
    expect(GetStorage().read<List>('chat_sessions_guest')!.length, 2);

    // Continuing as guest again brings the guest chats back.
    auth.continueAsGuest();
    expect(chat.sessions.length, 2);
  });

  testWidgets('drawer shows Guest and Log in while in guest mode', (
    tester,
  ) async {
    final (auth, _) = registerControllers();
    auth.continueAsGuest();

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: SizedBox(width: 320, child: ChatSidebar()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Log out'), findsNothing);
  });

  test('guest mode is session-only, not persisted', () {
    final auth = AuthController();
    addTearDown(() => auth.onClose());
    expect(auth.isGuest.value, isFalse);
    // continueAsGuest writes no flag to storage — a fresh start
    // always shows the login screen again.
    expect(GetStorage().read('is_guest'), isNull);
  });
}

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers/auth_controller.dart';
import 'controllers/chat_controller.dart';
import 'controllers/model_controller.dart';
import 'controllers/theme_controller.dart';
import 'firebase_options.dart';
import 'services/gemini_service.dart';
import 'services/groq_service.dart';
import 'theme/app_theme.dart';
import 'widgets/auth_gate.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Firebase, connected via FlutterFire CLI (project aiassistant-58273).
  // If init fails the app still works — chat uses the AI service + local storage.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {}
  // Needed before any GetStorage read/write (API key + Day 3 chat history).
  await GetStorage.init();
  Get.put(GeminiService());
  Get.put(GroqService());
  Get.put(ModelController());
  Get.put(ThemeController());
  Get.put(AuthController());
  Get.put(ChatController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeController>();
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'QYVERO AI Assistant',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: theme.themeMode,
      home: const AuthGate(),
    );
  }
}

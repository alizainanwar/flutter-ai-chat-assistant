import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'controllers/chat_controller.dart';
import 'screens/chat_screen.dart';
import 'services/gemini_service.dart';

void main() {
  Get.put(GeminiService());
  Get.put(ChatController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Chat Assistant',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const ChatScreen(),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';
import '../screens/chat_screen.dart';
import '../screens/login_screen.dart';

/// Shows the chat when a user is signed in (or is chatting as a
/// guest), the login screen otherwise.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    return Obx(() {
      if (auth.user.value != null || auth.isGuest.value) {
        return const ChatScreen();
      }
      return const LoginScreen();
    });
  }
}

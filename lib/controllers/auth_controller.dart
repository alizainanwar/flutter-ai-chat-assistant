import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'chat_controller.dart';

/// Real login / sign up with Firebase Auth (email + password).
/// The app shows the login screen until this says a user is signed in —
/// or the user continues as a guest (see [isGuest]).
class AuthController extends GetxController {
  /// Firebase Auth, or null when Firebase is not initialised (tests, or
  /// a failed init) — login then reports a friendly error instead of
  /// crashing on construction.
  FirebaseAuth? get _auth {
    try {
      return FirebaseAuth.instance;
    } catch (_) {
      return null;
    }
  }

  /// The signed-in user, null when logged out.
  final user = Rxn<User>();
  final isLoading = false.obs;
  final errorMessage = Rxn<String>();

  /// True while chatting as a guest (no account). Session-only: a fresh
  /// app start shows the login screen again. The guest's chats are
  /// saved locally and never synced to an account.
  final isGuest = false.obs;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  /// Password fields start hidden; the eye icon toggles them.
  final obscurePassword = true.obs;
  final obscureConfirmPassword = true.obs;

  void togglePasswordVisibility() =>
      obscurePassword.value = !obscurePassword.value;
  void toggleConfirmPasswordVisibility() =>
      obscureConfirmPassword.value = !obscureConfirmPassword.value;

  @override
  void onInit() {
    super.onInit();
    try {
      _auth?.authStateChanges().listen((u) {
        user.value = u;
        // A real sign-in ends guest mode.
        if (u != null) isGuest.value = false;
      });
    } catch (_) {
      // Firebase not initialised — stay logged out.
    }
  }

  /// Enters the chat without an account. No Firebase call.
  void continueAsGuest() {
    isGuest.value = true;
    if (Get.isRegistered<ChatController>()) {
      Get.find<ChatController>().enterGuestMode();
    }
  }

  /// Leaves guest mode and shows the login screen again. The guest
  /// chats stay saved on this device and come back next time.
  void exitGuest() {
    if (Get.isRegistered<ChatController>()) {
      Get.find<ChatController>().exitGuestMode();
    }
    isGuest.value = false;
  }

  String _friendlyError(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No account with this email. Please sign up first.';
      case 'wrong-password':
        return 'Wrong password. Try again.';
      case 'invalid-email':
        return 'That email does not look right.';
      case 'email-already-in-use':
        return 'An account with this email already exists. Please log in.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many tries. Please wait a little and try again.';
      case 'network-request-failed':
        return 'No internet connection. Check it and try again.';
      default:
        return e.message ?? 'Something went wrong. Try again.';
    }
  }

  bool _fieldsOk({bool needConfirm = false}) {
    final email = emailController.text.trim();
    final password = passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      errorMessage.value = 'Email and password are both needed.';
      return false;
    }
    if (needConfirm && password != confirmPasswordController.text) {
      errorMessage.value = 'The two passwords do not match.';
      return false;
    }
    return true;
  }

  /// Logs in. On success the auth gate opens the chat.
  Future<void> signIn() async {
    if (!_fieldsOk()) return;
    errorMessage.value = null;
    final auth = _auth;
    if (auth == null) {
      errorMessage.value = 'Something went wrong. Try again.';
      return;
    }
    isLoading.value = true;
    try {
      await auth.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      clearFields();
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Creates the account and logs in straight away.
  Future<void> signUp() async {
    if (!_fieldsOk(needConfirm: true)) return;
    errorMessage.value = null;
    final auth = _auth;
    if (auth == null) {
      errorMessage.value = 'Something went wrong. Try again.';
      return;
    }
    isLoading.value = true;
    try {
      await auth.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );
      clearFields();
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  /// Sends a password-reset email to the address in the email field.
  Future<void> sendPasswordReset() async {
    final email = emailController.text.trim();
    if (email.isEmpty) {
      errorMessage.value = 'Enter your email first.';
      return;
    }
    errorMessage.value = null;
    final auth = _auth;
    if (auth == null) {
      errorMessage.value = 'Something went wrong. Try again.';
      return;
    }
    isLoading.value = true;
    try {
      await auth.sendPasswordResetEmail(email: email);
      Get.snackbar(
        'Reset link sent',
        'Check $email for the reset link.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } on FirebaseAuthException catch (e) {
      errorMessage.value = _friendlyError(e);
    } catch (_) {
      errorMessage.value = 'Something went wrong. Try again.';
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth?.signOut();
    } catch (_) {}
    isGuest.value = false;
  }

  void clearError() => errorMessage.value = null;

  void clearFields() {
    emailController.clear();
    passwordController.clear();
    confirmPasswordController.clear();
    errorMessage.value = null;
  }

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.onClose();
  }
}

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_ai_chat_assistant/controllers/auth_controller.dart';
import 'package:flutter_ai_chat_assistant/screens/login_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// The Register row must sit close under "Forgot?" — the owner
/// reported a large empty gap (~78px) between them on the login
/// screen. The gap is the "Forgot ?" / "Register" TextButtons'
/// default 48px tap targets plus the spacer between the rows.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dir = await Directory.systemTemp.createTemp('login_layout_test');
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

  Future<double> forgotRegisterGap(WidgetTester tester) async {
    Get.put(AuthController());
    await tester.pumpWidget(const GetMaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    final forgot = tester.getRect(find.text('Forgot ?'));
    final register = tester.getRect(find.text("Don't have an account? "));
    return register.top - forgot.bottom;
  }

  testWidgets('Forgot and Register rows are close on desktop width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final gap = await forgotRegisterGap(tester);
    expect(gap, lessThanOrEqualTo(24));
  });

  testWidgets('Forgot and Register rows are close on phone width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final gap = await forgotRegisterGap(tester);
    expect(gap, lessThanOrEqualTo(24));
    // No overflow on a narrow phone.
    expect(tester.takeException(), isNull);
  });
}

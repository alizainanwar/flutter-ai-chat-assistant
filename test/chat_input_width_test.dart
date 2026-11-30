import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_ai_chat_assistant/models/chat_message.dart';
import 'package:flutter_ai_chat_assistant/widgets/chat_input.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Replicates the real parent chain from ChatScreen's body:
/// Column (default center alignment) > Container > ChatInput.
/// Prints the measured widths so we can see whether the input really
/// stretches full width on a 1600px-wide screen, or stops at ~850px.
void main() {
  testWidgets('ChatInput fills the chat width in the real Column chain',
      (tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    final inputController = TextEditingController();
    addTearDown(inputController.dispose);

    await tester.pumpWidget(
      GetMaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              const Expanded(child: SizedBox()),
              Container(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(width: 1)),
                ),
                child: ChatInput(
                  controller: inputController,
                  onSend: () {},
                  onPickImage: () {},
                  onClearImage: () {},
                  pendingImage: Rxn<Uint8List>(),
                  replyTarget: Rxn<ChatMessage>(),
                  onCancelReply: () {},
                  onPickPdf: () {},
                  onClearPdf: () {},
                  pendingPdf: Rxn<Uint8List>(),
                  pendingPdfName: ''.obs,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final inputSize = tester.getSize(find.byType(ChatInput));
    final fieldSize = tester.getSize(find.byType(TextField));
    // ignore: avoid_print
    print('ChatInput size: $inputSize, TextField size: $fieldSize');
    expect(inputSize.width, greaterThan(1500));
  });
}

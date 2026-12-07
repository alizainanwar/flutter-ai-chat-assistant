import 'package:flutter/material.dart';
import 'package:flutter_ai_chat_assistant/models/chat_message.dart';
import 'package:flutter_ai_chat_assistant/widgets/message_bubble.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Tap-to-show message actions: the row (copy, delete, reply, time)
/// is hidden until the message is tapped, the 3-dots menu is gone,
/// and delete asks for confirmation first.
void main() {
  Widget wrap(MessageBubble bubble) => GetMaterialApp(
    home: Scaffold(body: SingleChildScrollView(child: bubble)),
  );

  MessageBubble userBubble({VoidCallback? onReply, VoidCallback? onDelete}) =>
      MessageBubble(
        ChatMessage(
          text: 'Hello',
          isUser: true,
          time: DateTime(2026, 12, 7, 20, 37),
        ),
        onReply: onReply,
        onDelete: onDelete,
      );

  MessageBubble aiBubble({VoidCallback? onReply, VoidCallback? onDelete}) =>
      MessageBubble(
        ChatMessage(
          text: 'Hello there',
          isUser: false,
          time: DateTime(2026, 12, 7, 20, 37),
        ),
        onReply: onReply,
        onDelete: onDelete,
      );

  Future<void> showActions(WidgetTester tester) async {
    await tester.tap(find.text('Hello'));
    await tester.pump();
  }

  testWidgets('actions are hidden by default', (tester) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    expect(find.text('Hello'), findsOneWidget);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    expect(find.byIcon(Icons.copy_rounded), findsNothing);
    expect(find.byIcon(Icons.reply_rounded), findsNothing);
    expect(find.text('20:37'), findsNothing);
  });

  testWidgets('tapping the message shows the actions', (tester) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    await showActions(tester);

    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    expect(find.byIcon(Icons.reply_rounded), findsOneWidget);
    expect(find.text('20:37'), findsOneWidget);
  });

  testWidgets('tapping again hides the actions', (tester) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    await showActions(tester);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);

    await showActions(tester);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    expect(find.byIcon(Icons.copy_rounded), findsNothing);
    expect(find.text('20:37'), findsNothing);
  });

  testWidgets('action row order is copy, delete, reply, then time', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    await showActions(tester);

    final copyX = tester.getCenter(find.byIcon(Icons.copy_rounded)).dx;
    final deleteX = tester
        .getCenter(find.byIcon(Icons.delete_outline_rounded))
        .dx;
    final replyX = tester.getCenter(find.byIcon(Icons.reply_rounded)).dx;
    final timeX = tester.getCenter(find.text('20:37')).dx;

    expect(copyX, lessThan(deleteX));
    expect(deleteX, lessThan(replyX));
    expect(replyX, lessThan(timeX));
  });

  testWidgets('no 3-dots menu anywhere, even with actions shown', (
    tester,
  ) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    await showActions(tester);
    expect(find.byIcon(Icons.more_vert_rounded), findsNothing);
    expect(find.byType(PopupMenuButton<String>), findsNothing);
  });

  testWidgets('AI bubble actions also appear on tap', (tester) async {
    await tester.pumpWidget(wrap(aiBubble(onReply: () {}, onDelete: () {})));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    await tester.tap(find.text('Hello there'));
    await tester.pump();

    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
    expect(find.text('20:37'), findsOneWidget);
  });

  testWidgets('delete asks for confirmation; Cancel does not delete', (
    tester,
  ) async {
    var deleted = false;
    await tester.pumpWidget(
      wrap(userBubble(onReply: () {}, onDelete: () => deleted = true)),
    );
    await tester.pumpAndSettle();

    await showActions(tester);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Delete this message?'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(deleted, isFalse);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(deleted, isFalse);
    expect(find.text('Delete this message?'), findsNothing);
  });

  testWidgets('confirming Delete calls onDelete', (tester) async {
    var deleted = false;
    await tester.pumpWidget(
      wrap(userBubble(onReply: () {}, onDelete: () => deleted = true)),
    );
    await tester.pumpAndSettle();

    await showActions(tester);
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(find.text('Delete this message?'), findsNothing);
  });

  testWidgets('no delete icon when onDelete is null', (tester) async {
    await tester.pumpWidget(wrap(userBubble(onReply: () {})));
    await tester.pumpAndSettle();

    await showActions(tester);
    expect(find.byIcon(Icons.delete_outline_rounded), findsNothing);
    expect(find.byIcon(Icons.copy_rounded), findsOneWidget);
  });

  testWidgets('no reply icon when onReply is null', (tester) async {
    await tester.pumpWidget(wrap(userBubble(onDelete: () {})));
    await tester.pumpAndSettle();

    await showActions(tester);
    expect(find.byIcon(Icons.reply_rounded), findsNothing);
    expect(find.byIcon(Icons.delete_outline_rounded), findsOneWidget);
  });
}

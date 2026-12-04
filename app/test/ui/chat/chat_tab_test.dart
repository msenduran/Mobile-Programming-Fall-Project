import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../data/repositories/chat/fake_chat_repository.dart';
import '../test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  late FakeChatRepository chat;

  setUp(() => chat = FakeChatRepository());

  /// Opens the Chat tab in a house with Ayşe (m1, signed in) and Mehmet (m2).
  Future<TestWorld> pumpChat(WidgetTester tester) async {
    final world = await pumpTestApp(tester, setUp: ayseAndMehmet, chat: chat);
    await tester.tap(find.text('Sohbet'));
    await tester.pumpAndSettle();
    return world;
  }

  IconButton sendButton(WidgetTester tester) => tester.widget<IconButton>(
    find.ancestor(
      of: find.byIcon(Icons.send),
      matching: find.byType(IconButton),
    ),
  );

  testWidgets('shows the empty state when there are no messages', (
    tester,
  ) async {
    await pumpChat(tester);

    expect(find.text('Ev sohbeti'), findsOneWidget);
    expect(find.text('Ev arkadaşlarına ilk mesajı sen yaz.'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('own messages are on the right, others on the left with name', (
    tester,
  ) async {
    chat.messages.addAll([
      testMessage(id: 'a', memberId: 'm2', text: 'Selam!'),
      testMessage(
        id: 'b',
        memberId: 'm1',
        text: 'Merhaba',
        sentAt: DateTime.utc(2026, 12, 1, 9, 5),
      ),
    ]);
    await pumpChat(tester);

    final middle = tester.getSize(find.byType(Scaffold).first).width / 2;
    expect(tester.getCenter(find.text('Selam!')).dx, lessThan(middle));
    expect(tester.getCenter(find.text('Merhaba')).dx, greaterThan(middle));

    // Mehmet's name is on his message; Ayşe's own message has no name.
    expect(find.text('Mehmet'), findsOneWidget);
    expect(find.text('Ayşe'), findsNothing);

    // The newest message is at the bottom.
    expect(
      tester.getCenter(find.text('Merhaba')).dy,
      greaterThan(tester.getCenter(find.text('Selam!')).dy),
    );
  });

  testWidgets('sending a message', (tester) async {
    await pumpChat(tester);

    await tester.enterText(find.byType(TextField), '  Su faturası geldi  ');
    await tester.pump();
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();

    expect(chat.messages, hasLength(1));
    final sent = chat.messages.single;
    expect(sent.text, 'Su faturası geldi');
    expect(sent.memberId, 'm1');
    expect(sent.houseId, 'h1');

    expect(find.text('Su faturası geldi'), findsOneWidget);
    expect(find.text('Ev sohbeti'), findsNothing);
    // The field is empty again.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('does not send empty text', (tester) async {
    await pumpChat(tester);
    expect(sendButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '    ');
    await tester.pump();

    expect(sendButton(tester).onPressed, isNull);
    expect(chat.messages, isEmpty);
  });

  testWidgets('a message from another phone shows up without reloading', (
    tester,
  ) async {
    await pumpChat(tester);
    expect(find.text('Ev sohbeti'), findsOneWidget);

    chat.receive(testMessage(memberId: 'm2', text: 'Ben de ödedim'));
    await tester.pumpAndSettle();

    expect(find.text('Ben de ödedim'), findsOneWidget);
    expect(find.text('Mehmet'), findsOneWidget);
  });

  testWidgets('shows an error when the messages cannot be loaded', (
    tester,
  ) async {
    chat.error = Exception('permission-denied');
    await pumpChat(tester);

    expect(find.text('Mesajlar yüklenemedi'), findsOneWidget);
  });
}

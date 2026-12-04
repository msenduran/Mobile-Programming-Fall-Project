import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/chat/chat_repository.dart';
import 'package:ogrenci_evim/ui/chat/view_models/chat_view_model.dart';

import '../../data/repositories/chat/fake_chat_repository.dart';

void main() {
  late FakeChatRepository chat;
  final now = DateTime.utc(2026, 12, 3, 14, 30);

  ChatViewModel makeViewModel() =>
      ChatViewModel(chat, houseId: 'h1', memberId: 'm1', clock: () => now);

  /// Lets the stream deliver its events.
  Future<void> flush() => Future<void>.delayed(Duration.zero);

  setUp(() => chat = FakeChatRepository());

  test('loads the messages of its house, oldest first', () async {
    chat.messages.addAll([
      testMessage(id: 'b', text: 'İkinci', sentAt: DateTime.utc(2026, 12, 2)),
      testMessage(id: 'a', text: 'Birinci', sentAt: DateTime.utc(2026, 12, 1)),
      testMessage(id: 'c', houseId: 'h2', text: 'Başka ev'),
    ]);
    final viewModel = makeViewModel();
    expect(viewModel.isLoading, isTrue);

    await flush();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.messages.map((m) => m.text), ['Birinci', 'İkinci']);
    viewModel.dispose();
  });

  test('keeps only the last messages', () async {
    for (var i = 0; i < ChatRepository.messageLimit + 5; i++) {
      chat.messages.add(
        testMessage(
          id: 'msg$i',
          text: '$i',
          sentAt: DateTime.utc(2026, 12, 1).add(Duration(minutes: i)),
        ),
      );
    }
    final viewModel = makeViewModel();
    await flush();

    expect(viewModel.messages, hasLength(ChatRepository.messageLimit));
    expect(viewModel.messages.first.text, '5');
    expect(viewModel.messages.last.text, '104');
    viewModel.dispose();
  });

  test('send trims the text and fills in the sender and time', () async {
    final viewModel = makeViewModel();
    await viewModel.send('  Kira yarın  ');
    await flush();

    final sent = chat.messages.single;
    expect(sent.text, 'Kira yarın');
    expect(sent.houseId, 'h1');
    expect(sent.memberId, 'm1');
    expect(sent.sentAt, now);
    expect(sent.id, isNotEmpty);
    expect(viewModel.messages.single.text, 'Kira yarın');
    expect(viewModel.isMine(sent), isTrue);
    viewModel.dispose();
  });

  test('empty text is not sent', () async {
    final viewModel = makeViewModel();
    await viewModel.send('');
    await viewModel.send('   \n ');
    expect(chat.messages, isEmpty);
    viewModel.dispose();
  });

  test('a message from a housemate is not mine', () async {
    final viewModel = makeViewModel();
    expect(viewModel.isMine(testMessage(memberId: 'm2')), isFalse);
    viewModel.dispose();
  });

  test('an error stops loading and sets hasError', () async {
    chat.error = Exception('permission-denied');
    final viewModel = makeViewModel();
    await flush();

    expect(viewModel.isLoading, isFalse);
    expect(viewModel.hasError, isTrue);
    viewModel.dispose();
  });
}

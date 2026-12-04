import 'dart:async';

import 'package:ogrenci_evim/data/repositories/chat/chat_repository.dart';
import 'package:ogrenci_evim/domain/models/message.dart';

/// A [ChatRepository] that keeps messages in memory, for ViewModel and widget
/// tests. Like Firestore, [watchMessages] gives the list again after every
/// new message.
class FakeChatRepository implements ChatRepository {
  final messages = <Message>[];
  final _changes = StreamController<void>.broadcast();

  /// Test helper: makes [watchMessages] fail, like Firestore does without
  /// permission.
  Object? error;

  @override
  Stream<List<Message>> watchMessages(String houseId) async* {
    if (error case final error?) throw error;
    yield _lastMessages(houseId);
    await for (final _ in _changes.stream) {
      yield _lastMessages(houseId);
    }
  }

  @override
  Future<void> sendMessage(Message message) async {
    messages.add(message);
    _changes.add(null);
  }

  /// Test helper: a housemate sent [message] from their phone.
  void receive(Message message) => sendMessage(message);

  List<Message> _lastMessages(String houseId) {
    final inHouse = messages.where((m) => m.houseId == houseId).toList()
      ..sort((a, b) => a.sentAt.compareTo(b.sentAt));
    final skip = inHouse.length - ChatRepository.messageLimit;
    return skip > 0 ? inHouse.sublist(skip) : inHouse;
  }
}

/// A message for tests; only the fields a test cares about need to be given.
Message testMessage({
  String id = 'msg1',
  String houseId = 'h1',
  String memberId = 'm2',
  String text = 'Selam!',
  DateTime? sentAt,
}) => Message(
  id: id,
  houseId: houseId,
  memberId: memberId,
  text: text,
  sentAt: sentAt ?? DateTime.utc(2026, 12, 1, 9),
);

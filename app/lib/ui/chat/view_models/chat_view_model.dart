import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/chat/chat_repository.dart';
import '../../../domain/models/message.dart';
import '../../../utils/id.dart';

/// State of the Chat tab: the messages of the current house.
///
/// The messages come from a stream, so a message sent on another phone shows
/// up here without loading again.
class ChatViewModel extends ChangeNotifier {
  /// [clock] is only given in tests, to know the time a message is sent.
  ChatViewModel(
    this._repository, {
    required this.houseId,
    required this.memberId,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _subscription = _repository
        .watchMessages(houseId)
        .listen(_onMessages, onError: _onError);
  }

  final ChatRepository _repository;
  final String houseId;

  /// The member using the app. Their messages are shown on the right.
  final String memberId;
  final DateTime Function() _clock;
  late final StreamSubscription<List<Message>> _subscription;

  bool _isLoading = true;
  bool _hasError = false;
  List<Message> _messages = [];

  bool get isLoading => _isLoading;

  /// True if the messages could not be loaded, e.g. no permission.
  bool get hasError => _hasError;

  /// The last messages of the house, oldest first.
  List<Message> get messages => _messages;

  /// True if [message] was sent by the member using the app.
  bool isMine(Message message) => message.memberId == memberId;

  /// Sends [text] as a new message. Spaces around it are removed; empty text
  /// is not sent.
  Future<void> send(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    await _repository.sendMessage(
      Message(
        id: newId(),
        houseId: houseId,
        memberId: memberId,
        text: trimmed,
        sentAt: _clock().toUtc(),
      ),
    );
  }

  void _onMessages(List<Message> messages) {
    _messages = messages;
    _isLoading = false;
    _hasError = false;
    notifyListeners();
  }

  void _onError(Object error) {
    debugPrint('Chat error: $error');
    _isLoading = false;
    _hasError = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

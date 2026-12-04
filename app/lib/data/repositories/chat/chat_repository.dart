import '../../../domain/models/message.dart';

/// The chat of a house: members send messages to each other.
///
/// Screens and ViewModels use this abstract class. The Firebase version is
/// [ChatRepositoryFirebase].
abstract class ChatRepository {
  /// How many messages [watchMessages] gives at most.
  static const messageLimit = 100;

  /// The last [messageLimit] messages of the house, oldest first.
  ///
  /// Gives a new list every time a message is sent, from this phone or
  /// another one, so the chat updates without loading again.
  Stream<List<Message>> watchMessages(String houseId);

  /// Sends [message] to everyone in its house.
  Future<void> sendMessage(Message message);
}

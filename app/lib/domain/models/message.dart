/// A chat message one member of a house sent to the others.
///
/// Messages live only in Firestore, at `houses/{houseId}/messages/{id}`.
/// [sentAt] is the time on the sender's phone, in UTC.
class Message {
  const Message({
    required this.id,
    required this.houseId,
    required this.memberId,
    required this.text,
    required this.sentAt,
  });

  /// The longest message that can be sent. `firestore.rules` checks the
  /// same limit.
  static const maxTextLength = 1000;

  final String id;
  final String houseId;

  /// The member who wrote the message.
  final String memberId;
  final String text;
  final DateTime sentAt;

  /// Converts the message to a Firestore document.
  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'member_id': memberId,
    'text': text,
    'sent_at': sentAt.millisecondsSinceEpoch,
  };

  /// Creates a message from a Firestore document.
  factory Message.fromMap(Map<String, Object?> map) => Message(
    id: map['id'] as String,
    houseId: map['house_id'] as String,
    memberId: map['member_id'] as String,
    text: map['text'] as String,
    sentAt: DateTime.fromMillisecondsSinceEpoch(
      map['sent_at'] as int,
      isUtc: true,
    ),
  );
}

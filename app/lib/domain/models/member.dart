/// A student living in a house.
///
/// A member is linked to the Firebase user who joined the house with
/// [userId]. Every member uses the app on their own phone.
class Member {
  const Member({
    required this.id,
    required this.houseId,
    required this.name,
    required this.createdAt,
    this.userId,
  });

  final String id;
  final String houseId;
  final String name;
  final DateTime createdAt;

  /// Firebase user id of the person who is this member. Null only for
  /// members made before accounts were added (database version 1).
  final String? userId;

  /// Converts the member to a row of the `members` table.
  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'name': name,
    'created_at': createdAt.millisecondsSinceEpoch,
    'user_id': userId,
  };

  /// Creates a member from a row of the `members` table.
  factory Member.fromMap(Map<String, Object?> map) => Member(
    id: map['id'] as String,
    houseId: map['house_id'] as String,
    name: map['name'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      map['created_at'] as int,
      isUtc: true,
    ),
    userId: map['user_id'] as String?,
  );
}

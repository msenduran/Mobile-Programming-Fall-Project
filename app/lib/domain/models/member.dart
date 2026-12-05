/// A student living in a house.
///
/// A member is linked to the Firebase user who joined the house with
/// [userId]. Every member uses the app on their own phone.
///
/// A member who leaves the house is not deleted: old bills still need their
/// name. They get a [leftAt] date instead and are no longer shown as a
/// housemate.
class Member {
  const Member({
    required this.id,
    required this.houseId,
    required this.name,
    required this.createdAt,
    this.userId,
    this.leftAt,
  });

  final String id;
  final String houseId;
  final String name;
  final DateTime createdAt;

  /// Firebase user id of the person who is this member. Null only for
  /// members made before accounts were added (database version 1).
  final String? userId;

  /// When the member left the house, or null while they live there.
  final DateTime? leftAt;

  bool get hasLeft => leftAt != null;

  /// Converts the member to a row of the `members` table.
  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'name': name,
    'created_at': createdAt.millisecondsSinceEpoch,
    'user_id': userId,
    'left_at': leftAt?.millisecondsSinceEpoch,
  };

  /// Creates a member from a row of the `members` table.
  factory Member.fromMap(Map<String, Object?> map) {
    final leftAt = map['left_at'] as int?;
    return Member(
      id: map['id'] as String,
      houseId: map['house_id'] as String,
      name: map['name'] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        map['created_at'] as int,
        isUtc: true,
      ),
      userId: map['user_id'] as String?,
      // Missing in members saved before leaving a house was possible.
      leftAt: leftAt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(leftAt, isUtc: true),
    );
  }
}

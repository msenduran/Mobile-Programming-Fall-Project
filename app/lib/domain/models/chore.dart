class Chore {
  const Chore({
    required this.id,
    required this.houseId,
    required this.name,
    required this.memberOrder,
    required this.startDate,
    this.lastDoneBy,
    this.lastDoneAt,
  });

  static const maxNameLength = 120;
  final String id;
  final String houseId;
  final String name;
  final List<String> memberOrder;
  final DateTime startDate;
  final String? lastDoneBy;
  final DateTime? lastDoneAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'name': name,
    'member_order': memberOrder,
    'start_date': startDate.millisecondsSinceEpoch,
    'last_done_by': lastDoneBy,
    'last_done_at': lastDoneAt?.millisecondsSinceEpoch,
  };

  factory Chore.fromMap(Map<String, Object?> map) => Chore(
    id: map['id'] as String,
    houseId: map['house_id'] as String,
    name: map['name'] as String,
    memberOrder: List<String>.from(map['member_order'] as List),
    startDate: DateTime.fromMillisecondsSinceEpoch(
      map['start_date'] as int,
      isUtc: true,
    ),
    lastDoneBy: map['last_done_by'] as String?,
    lastDoneAt: map['last_done_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(
            map['last_done_at'] as int,
            isUtc: true,
          ),
  );
}

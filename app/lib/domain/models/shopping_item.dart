class ShoppingItem {
  const ShoppingItem({
    required this.id,
    required this.houseId,
    required this.name,
    required this.addedBy,
    this.boughtBy,
    required this.createdAt,
  });

  static const maxNameLength = 120;
  final String id;
  final String houseId;
  final String name;
  final String addedBy;
  final String? boughtBy;
  final DateTime createdAt;

  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'name': name,
    'added_by': addedBy,
    'bought_by': boughtBy,
    'created_at': createdAt.millisecondsSinceEpoch,
  };

  factory ShoppingItem.fromMap(Map<String, Object?> map) => ShoppingItem(
    id: map['id'] as String,
    houseId: map['house_id'] as String,
    name: map['name'] as String,
    addedBy: map['added_by'] as String,
    boughtBy: map['bought_by'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      map['created_at'] as int,
      isUtc: true,
    ),
  );
}

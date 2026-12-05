/// What a bill is for. Stored in the database by its [name], e.g. `'rent'`.
enum BillCategory { rent, electricity, water, gas, internet, other }

/// A rent payment or utility bill of a house.
///
/// The amount is split between members as [BillShare]s. [paidBy] is the
/// member who paid the whole bill to the landlord or the company; until they
/// do, it is null. The other members then owe their share to [paidBy].
///
/// A bill with a [repeatDay] (e.g. rent) comes back every month: when its
/// due day has passed, next month's copy is added (see
/// `domain/monthly_repeat.dart`).
class Bill {
  const Bill({
    required this.id,
    required this.houseId,
    required this.title,
    required this.category,
    required this.amountKurus,
    required this.dueDate,
    required this.createdBy,
    required this.createdAt,
    this.paidBy,
    this.repeatDay,
  });

  final String id;
  final String houseId;
  final String title;
  final BillCategory category;

  /// Total amount in kuruş: 1250.50 TL is stored as 125050.
  final int amountKurus;
  final DateTime dueDate;
  final String? paidBy;
  final String createdBy;
  final DateTime createdAt;

  /// The day of the month (1-31) the bill comes back on, or null if it
  /// doesn't repeat. In shorter months the last day of the month is used,
  /// so a bill on the 31st is due on 28 February and on 31 March again.
  final int? repeatDay;

  bool get isPaid => paidBy != null;

  bool get repeatsMonthly => repeatDay != null;

  /// Converts the bill to a row of the `bills` table.
  Map<String, Object?> toMap() => {
    'id': id,
    'house_id': houseId,
    'title': title,
    'category': category.name,
    'amount_kurus': amountKurus,
    'due_date': dueDate.millisecondsSinceEpoch,
    'paid_by': paidBy,
    'created_by': createdBy,
    'created_at': createdAt.millisecondsSinceEpoch,
    'repeat_day': repeatDay,
  };

  /// Creates a bill from a row of the `bills` table.
  factory Bill.fromMap(Map<String, Object?> map) => Bill(
    id: map['id'] as String,
    houseId: map['house_id'] as String,
    title: map['title'] as String,
    category: BillCategory.values.byName(map['category'] as String),
    amountKurus: map['amount_kurus'] as int,
    dueDate: DateTime.fromMillisecondsSinceEpoch(
      map['due_date'] as int,
      isUtc: true,
    ),
    paidBy: map['paid_by'] as String?,
    createdBy: map['created_by'] as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(
      map['created_at'] as int,
      isUtc: true,
    ),
    // Missing in bills saved before monthly bills existed.
    repeatDay: map['repeat_day'] as int?,
  );
}

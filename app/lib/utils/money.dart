/// Splits [totalKurus] into [count] equal shares that add up to the total.
///
/// When the total doesn't divide evenly, the first shares get one kuruş more:
/// `splitEvenly(10000, 3)` returns `[3334, 3333, 3333]`.
List<int> splitEvenly(int totalKurus, int count) {
  if (count <= 0) {
    throw ArgumentError.value(count, 'count', 'must be at least 1');
  }
  final base = totalKurus ~/ count;
  final remainder = totalKurus % count;
  return [for (var i = 0; i < count; i++) i < remainder ? base + 1 : base];
}

/// The share amounts of a bill of [totalKurus] split between [count] members.
///
/// Without [customKurus] the bill is split with [splitEvenly]. With it, the
/// members pay the amounts given (e.g. the bigger room pays more rent), so
/// they are checked: one positive amount per member, adding up to the total.
/// Throws [ArgumentError] if they don't.
List<int> splitBill(int totalKurus, int count, {List<int>? customKurus}) {
  if (customKurus == null) return splitEvenly(totalKurus, count);
  if (customKurus.length != count) {
    throw ArgumentError.value(
      customKurus,
      'customKurus',
      'needs $count amounts',
    );
  }
  if (customKurus.any((amount) => amount <= 0)) {
    throw ArgumentError.value(customKurus, 'customKurus', 'must be positive');
  }
  if (sumKurus(customKurus) != totalKurus) {
    throw ArgumentError.value(
      customKurus,
      'customKurus',
      'must add up to $totalKurus',
    );
  }
  return customKurus;
}

/// The sum of [amounts] in kuruş; 0 for an empty list.
int sumKurus(Iterable<int> amounts) => amounts.fold(0, (sum, a) => sum + a);

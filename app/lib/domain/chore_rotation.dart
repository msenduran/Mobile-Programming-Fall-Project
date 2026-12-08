import 'models/chore.dart';

/// The rota uses UTC calendar weeks, starting on Monday, so two devices
/// compute the same turn even if their local time zones differ.
DateTime choreWeekStart(DateTime date) {
  final utc = date.toUtc();
  final midnight = DateTime.utc(utc.year, utc.month, utc.day);
  return midnight.subtract(Duration(days: utc.weekday - DateTime.monday));
}

int? choreWeekIndex(Chore chore, DateTime date) {
  final days = choreWeekStart(date)
      .difference(choreWeekStart(chore.startDate))
      .inDays;
  return days < 0 ? null : days ~/ 7;
}

String? choreMemberOnDuty(Chore chore, DateTime date) {
  final week = choreWeekIndex(chore, date);
  if (week == null || chore.memberOrder.isEmpty) return null;
  return chore.memberOrder[week % chore.memberOrder.length];
}

bool choreDoneThisWeek(Chore chore, DateTime date) {
  final doneAt = chore.lastDoneAt;
  final week = choreWeekIndex(chore, date);
  return doneAt != null &&
      week != null &&
      choreWeekIndex(chore, doneAt) == week;
}

/// [chore] with its rota matched to the house's current members, or null if
/// the rota already has exactly these members.
///
/// [memberIds] are the members still in the house, in the order they joined.
/// The new rota starts this week and keeps this week's turn: it begins with
/// the member on duty now, members who left are taken out and new members
/// are added at the end. If the member on duty left, the next one takes over.
///
/// Every phone computes the same result, so it doesn't matter which one
/// saves it.
Chore? choreWithMembers(Chore chore, List<String> memberIds, DateTime now) {
  final current = chore.memberOrder.toSet();
  final wanted = memberIds.toSet();
  if (wanted.isEmpty ||
      (current.length == wanted.length && current.containsAll(wanted))) {
    return null;
  }

  // Rotate so that this week's member comes first.
  final onDuty = choreMemberOnDuty(chore, now);
  final start = onDuty == null ? 0 : chore.memberOrder.indexOf(onDuty);
  final rotated = [
    ...chore.memberOrder.sublist(start),
    ...chore.memberOrder.sublist(0, start),
  ];

  return Chore(
    id: chore.id,
    houseId: chore.houseId,
    name: chore.name,
    memberOrder: [
      ...rotated.where(wanted.contains),
      ...memberIds.where((id) => !current.contains(id)),
    ],
    startDate: choreWeekStart(now),
    lastDoneBy: chore.lastDoneBy,
    lastDoneAt: chore.lastDoneAt,
  );
}

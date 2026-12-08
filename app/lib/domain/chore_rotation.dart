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

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/monthly_repeat.dart';

/// Noon local time on that day, saved as UTC like the add bill form does.
DateTime day(int year, int month, int day) =>
    DateTime(year, month, day, 12).toUtc();

Bill rent({
  String id = 'rent',
  required DateTime dueDate,
  int? repeatDay,
  String? paidBy,
}) => Bill(
  id: id,
  houseId: 'h1',
  title: 'Kira',
  category: BillCategory.rent,
  amountKurus: 900000,
  dueDate: dueDate,
  createdBy: 'ayse',
  createdAt: DateTime.utc(2026, 1, 1),
  paidBy: paidBy,
  repeatDay: repeatDay,
);

void main() {
  group('nextMonthlyDueDate', () {
    test('is the same day of the next month', () {
      expect(nextMonthlyDueDate(day(2026, 11, 5), 5), day(2026, 12, 5));
    });

    test('goes from December to January of the next year', () {
      expect(nextMonthlyDueDate(day(2026, 12, 5), 5), day(2027, 1, 5));
    });

    test('uses the last day of a shorter month', () {
      expect(nextMonthlyDueDate(day(2027, 1, 31), 31), day(2027, 2, 28));
      expect(nextMonthlyDueDate(day(2026, 10, 31), 31), day(2026, 11, 30));
      // 2028 is a leap year.
      expect(nextMonthlyDueDate(day(2028, 1, 30), 30), day(2028, 2, 29));
    });

    test('goes back to the repeat day after February', () {
      expect(nextMonthlyDueDate(day(2027, 2, 28), 31), day(2027, 3, 31));
    });
  });

  group('monthlyRepeatsDue', () {
    test('nothing to do before the due day has passed', () {
      final bills = [rent(dueDate: day(2026, 12, 5), repeatDay: 5)];

      expect(monthlyRepeatsDue(bills, DateTime(2026, 12, 4, 23)), isEmpty);
      // A bill due today has not passed yet.
      expect(monthlyRepeatsDue(bills, DateTime(2026, 12, 5, 23)), isEmpty);
    });

    test('bills that do not repeat are left alone', () {
      final bills = [rent(dueDate: day(2026, 11, 5))];

      expect(monthlyRepeatsDue(bills, DateTime(2026, 12, 20)), isEmpty);
    });

    test('makes next month\'s copy once the due day has passed', () {
      final bill = rent(dueDate: day(2026, 11, 5), repeatDay: 5, paidBy: 'm1');
      final now = DateTime(2026, 11, 6, 9);

      final repeats = monthlyRepeatsDue([bill], now);

      expect(repeats, hasLength(1));
      expect(repeats.single.from, same(bill));
      final next = repeats.single.next!;
      expect(next.dueDate, day(2026, 12, 5));
      expect(next.title, 'Kira');
      expect(next.amountKurus, 900000);
      expect(next.repeatDay, 5);
      expect(next.isPaid, isFalse);
      expect(next.createdAt, now.toUtc());
      expect(next.id, isNot(bill.id));
    });

    test('every phone makes the copy with the same id', () {
      final bill = rent(dueDate: day(2026, 11, 5), repeatDay: 5);

      final onMyPhone = monthlyRepeatsDue([bill], DateTime(2026, 11, 6));
      final onTheirs = monthlyRepeatsDue([bill], DateTime(2026, 11, 20));

      expect(onMyPhone.single.next!.id, onTheirs.single.next!.id);
    });

    test('a copy that already exists is not made again', () {
      final bill = rent(dueDate: day(2026, 11, 5), repeatDay: 5);
      final copy = monthlyRepeatsDue([bill], DateTime(2026, 11, 6)).single;
      final synced = copy.next!;

      final repeats = monthlyRepeatsDue([bill, synced], DateTime(2026, 11, 6));

      // The old bill only stops repeating; the copy repeats on its own.
      expect(repeats.single.from, same(bill));
      expect(repeats.single.next, isNull);
    });

    test('makes one copy for every missed month, each from the one before', () {
      final bill = rent(dueDate: day(2026, 10, 31), repeatDay: 31);

      final repeats = monthlyRepeatsDue([bill], DateTime(2027, 1, 2));

      // 30 November and 31 December have passed too; 31 January has not.
      expect(repeats.map((r) => r.next!.dueDate), [
        day(2026, 11, 30),
        day(2026, 12, 31),
        day(2027, 1, 31),
      ]);
      expect(repeats[1].from, same(repeats[0].next));
      // The newest one is due in the future; it will repeat next time.
      expect(repeats.last.next!.repeatDay, 31);
    });
  });
}

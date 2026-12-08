import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/domain/chore_rotation.dart';
import 'package:ogrenci_evim/domain/models/chore.dart';

void main() {
  final start = DateTime.utc(2026, 12, 7);
  Chore chore(List<String> members, {DateTime? doneAt}) => Chore(
    id: 'c1',
    houseId: 'h1',
    name: 'Bathroom',
    memberOrder: members,
    startDate: start,
    lastDoneAt: doneAt,
    lastDoneBy: doneAt == null ? null : 'm1',
  );

  test('first week, Monday boundary and wrap around', () {
    final rota = chore(['m1', 'm2']);
    expect(choreMemberOnDuty(rota, start), 'm1');
    expect(
      choreMemberOnDuty(rota, start.add(const Duration(days: 6, hours: 23))),
      'm1',
    );
    expect(choreMemberOnDuty(rota, start.add(const Duration(days: 7))), 'm2');
    expect(choreMemberOnDuty(rota, start.add(const Duration(days: 14))), 'm1');
  });

  test('single member, empty list and date before start', () {
    expect(
      choreMemberOnDuty(chore(['m1']), start.add(const Duration(days: 70))),
      'm1',
    );
    expect(choreMemberOnDuty(chore([]), start), isNull);
    expect(
      choreMemberOnDuty(
        chore(['m1']),
        start.subtract(const Duration(seconds: 1)),
      ),
      isNull,
    );
  });

  test('completion belongs to one week only', () {
    final rota = chore(['m1'], doneAt: start);
    expect(choreDoneThisWeek(rota, start.add(const Duration(days: 6))), isTrue);
    expect(
      choreDoneThisWeek(rota, start.add(const Duration(days: 7))),
      isFalse,
    );
  });

  group('choreWithMembers', () {
    // Third week of a rota of three: m3 is on duty.
    final now = start.add(const Duration(days: 15));

    test('returns null when the members did not change', () {
      expect(choreWithMembers(chore(['m1', 'm2']), ['m2', 'm1'], now), isNull);
    });

    test('a new member is added at the end, the turn stays', () {
      final rota = chore(['m1', 'm2', 'm3']);
      expect(choreMemberOnDuty(rota, now), 'm3');
      final updated = choreWithMembers(rota, ['m1', 'm2', 'm3', 'm4'], now)!;
      expect(updated.memberOrder, ['m3', 'm1', 'm2', 'm4']);
      expect(updated.startDate, choreWeekStart(now));
      expect(choreMemberOnDuty(updated, now), 'm3');
      expect(
        choreMemberOnDuty(updated, now.add(const Duration(days: 7))),
        'm1',
      );
    });

    test('a member who left is taken out', () {
      final updated = choreWithMembers(chore(['m1', 'm2', 'm3']), [
        'm1',
        'm3',
      ], now)!;
      expect(updated.memberOrder, ['m3', 'm1']);
      expect(choreMemberOnDuty(updated, now), 'm3');
    });

    test('if the member on duty left, the next one takes over', () {
      final updated = choreWithMembers(chore(['m1', 'm2', 'm3']), [
        'm1',
        'm2',
      ], now)!;
      expect(updated.memberOrder, ['m1', 'm2']);
      expect(choreMemberOnDuty(updated, now), 'm1');
    });

    test('a chore done this week stays done', () {
      final doneNow = chore(['m1', 'm2', 'm3'], doneAt: now);
      final updated = choreWithMembers(doneNow, ['m1', 'm2', 'm3', 'm4'], now)!;
      expect(choreDoneThisWeek(updated, now), isTrue);
    });

    test('nobody left in the house: no change', () {
      expect(choreWithMembers(chore(['m1']), [], now), isNull);
    });
  });
}

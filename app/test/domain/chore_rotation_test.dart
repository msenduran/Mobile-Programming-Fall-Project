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
}

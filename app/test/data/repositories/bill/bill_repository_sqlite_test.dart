import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository.dart';
import 'package:ogrenci_evim/data/repositories/bill/bill_repository_sqlite.dart';
import 'package:ogrenci_evim/data/services/database/app_database.dart';
import 'package:ogrenci_evim/domain/debt_calculator.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/models/debt.dart';
import 'package:ogrenci_evim/domain/monthly_repeat.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../services/fake_notification_service.dart';

void main() {
  // Same setup as app_database_test.dart: desktop sqflite with a fresh
  // in-memory database for each test.
  setUpAll(() => databaseFactory = databaseFactoryFfiNoIsolate);

  final now = DateTime.utc(2026, 11, 17, 18);
  const members = ['ayse', 'mehmet', 'samet'];

  late AppDatabase appDatabase;
  late FakeNotificationService notifications;
  late BillRepository repository;

  setUp(() async {
    appDatabase = AppDatabase(path: inMemoryDatabasePath);
    notifications = FakeNotificationService();
    repository = BillRepositorySqlite(
      appDatabase,
      notifications,
      clock: () => now,
    );

    // Bills need a house and members because of the foreign keys.
    final db = await appDatabase.database;
    await db.insert('houses', {
      'id': 'h1',
      'name': 'Avcılar Evi',
      'invite_code': 'K7Q2XM',
      'created_at': 0,
    });
    for (final id in members) {
      await db.insert('members', {
        'id': id,
        'house_id': 'h1',
        'name': id,
        'created_at': 0,
      });
    }
  });

  tearDown(() async => (await appDatabase.database).close());

  Bill bill(
    String id, {
    int amountKurus = 10000,
    DateTime? dueDate,
    String? paidBy,
  }) => Bill(
    id: id,
    houseId: 'h1',
    title: 'Elektrik',
    category: BillCategory.electricity,
    amountKurus: amountKurus,
    dueDate: dueDate ?? DateTime.utc(2026, 11, 28),
    paidBy: paidBy,
    createdBy: 'ayse',
    createdAt: now,
  );

  group('addBill', () {
    test('creates one share per member that add up to the bill', () async {
      await repository.addBill(bill('b1', amountKurus: 10000), members);

      final shares = await repository.getShares('b1');
      expect(shares.map((s) => s.memberId), members);
      expect(shares.map((s) => s.amountKurus), [3334, 3333, 3333]);
      expect(shares.every((s) => !s.isPaid), isTrue);
    });

    test(
      'marks the payer\'s share as paid if the bill is already paid',
      () async {
        await repository.addBill(bill('b1', paidBy: 'mehmet'), members);

        final shares = await repository.getShares('b1');
        final paid = shares.where((s) => s.isPaid).map((s) => s.memberId);
        expect(paid, ['mehmet']);
      },
    );

    test('rejects an empty or repeated member list', () async {
      expect(() => repository.addBill(bill('b1'), []), throwsArgumentError);
      expect(
        () => repository.addBill(bill('b1'), ['ayse', 'ayse']),
        throwsArgumentError,
      );
      expect(await repository.getBills('h1'), isEmpty);
    });

    test('saves nothing if a share cannot be saved', () async {
      final add = repository.addBill(bill('b1'), ['ayse', 'no-such-member']);

      await expectLater(add, throwsA(isA<DatabaseException>()));
      expect(await repository.getBills('h1'), isEmpty);
      expect(await repository.getShares('b1'), isEmpty);
      expect(notifications.scheduled, isEmpty);
    });
  });

  group('custom split', () {
    // The bigger room (Ayşe) pays more of the 9000 TL rent.
    const amounts = [400000, 250000, 250000];

    test('saves the amount each member pays', () async {
      await repository.addBill(
        bill('rent', amountKurus: 900000),
        members,
        amountsKurus: amounts,
      );

      final shares = await repository.getShares('rent');
      expect(shares.map((s) => s.memberId), members);
      expect(shares.map((s) => s.amountKurus), amounts);
    });

    test('rejects amounts that do not add up and saves nothing', () async {
      final add = repository.addBill(
        bill('rent', amountKurus: 900000),
        members,
        amountsKurus: [400000, 250000, 200000],
      );

      await expectLater(add, throwsArgumentError);
      expect(await repository.getBills('h1'), isEmpty);
      expect(await repository.getShares('rent'), isEmpty);
      expect(notifications.scheduled, isEmpty);
    });

    test('debts follow the uneven shares', () async {
      await repository.addBill(
        bill('rent', amountKurus: 900000, paidBy: 'mehmet'),
        members,
        amountsKurus: amounts,
      );

      final debts = calculateDebts(
        await repository.getBills('h1'),
        await repository.getShares('rent'),
      );
      expect(debts, [
        const Debt(
          fromMemberId: 'ayse',
          toMemberId: 'mehmet',
          amountKurus: 400000,
        ),
        const Debt(
          fromMemberId: 'samet',
          toMemberId: 'mehmet',
          amountKurus: 250000,
        ),
      ]);
    });

    test('editing can switch between an even and a custom split', () async {
      await repository.addBill(bill('rent', amountKurus: 900000), members);
      await repository.updateBill(
        bill('rent', amountKurus: 900000),
        members,
        amountsKurus: amounts,
      );
      expect(
        (await repository.getShares('rent')).map((s) => s.amountKurus),
        amounts,
      );

      await repository.updateBill(bill('rent', amountKurus: 900000), members);
      expect((await repository.getShares('rent')).map((s) => s.amountKurus), [
        300000,
        300000,
        300000,
      ]);
    });

    test('a wrong edit keeps the old shares', () async {
      await repository.addBill(
        bill('rent', amountKurus: 900000),
        members,
        amountsKurus: amounts,
      );

      final update = repository.updateBill(
        bill('rent', amountKurus: 1000000),
        members,
        amountsKurus: amounts,
      );

      await expectLater(update, throwsArgumentError);
      expect((await repository.getBills('h1')).single.amountKurus, 900000);
      expect(
        (await repository.getShares('rent')).map((s) => s.amountKurus),
        amounts,
      );
    });
  });

  group('monthly bills', () {
    // The clock says 17 November; this rent was due on 5 November.
    final rent = Bill(
      id: 'rent',
      houseId: 'h1',
      title: 'Kira',
      category: BillCategory.rent,
      amountKurus: 900000,
      dueDate: DateTime(2026, 11, 5, 12).toUtc(),
      createdBy: 'ayse',
      createdAt: now,
      repeatDay: 5,
    );
    final copyId = nextMonthCopy(rent, now).id;

    test('next month\'s copy is split like the bill, and unpaid', () async {
      await repository.addBill(
        rent,
        members,
        amountsKurus: [400000, 250000, 250000],
      );
      await repository.markBillPaid('rent', 'mehmet');

      await repository.createMonthlyCopies('h1');

      final bills = await repository.getBills('h1');
      expect(bills.map((b) => b.id), ['rent', copyId]);
      final copy = bills.last;
      expect(copy.dueDate, DateTime(2026, 12, 5, 12).toUtc());
      expect(copy.isPaid, isFalse);
      expect(copy.repeatDay, 5);
      // Only the newest bill of the series repeats.
      expect(bills.first.repeatDay, isNull);

      final shares = await repository.getShares(copyId);
      expect(shares.map((s) => s.memberId), members);
      expect(shares.map((s) => s.amountKurus), [400000, 250000, 250000]);
      expect(shares.any((s) => s.isPaid), isFalse);
      expect(notifications.scheduled, contains(copyId));
    });

    test('calling it again makes no second copy', () async {
      await repository.addBill(rent, members);

      await repository.createMonthlyCopies('h1');
      await repository.createMonthlyCopies('h1');

      expect(await repository.getBills('h1'), hasLength(2));
    });

    test('a copy that was deleted is not made again', () async {
      await repository.addBill(rent, members);
      await repository.createMonthlyCopies('h1');

      await repository.deleteBill(copyId);
      await repository.createMonthlyCopies('h1');

      expect((await repository.getBills('h1')).map((b) => b.id), ['rent']);
    });

    test('a bill that stopped repeating makes no copy', () async {
      await repository.addBill(rent, members);

      await repository.stopRepeating('rent');
      await repository.createMonthlyCopies('h1');

      final bills = await repository.getBills('h1');
      expect(bills.single.repeatDay, isNull);
    });
  });

  group('updateBill', () {
    test('saves the new details and splits the amount again', () async {
      await repository.addBill(bill('b1'), members);
      await repository.addBill(bill('b2'), members);

      final newDate = DateTime.utc(2026, 12, 5);
      await repository.updateBill(
        bill('b1', amountKurus: 5001, dueDate: newDate),
        ['ayse', 'samet'],
      );

      final saved = (await repository.getBills('h1')).last;
      expect(saved.id, 'b1');
      expect(saved.amountKurus, 5001);
      expect(saved.dueDate, newDate);
      final shares = await repository.getShares('b1');
      expect(shares.map((s) => s.memberId), ['ayse', 'samet']);
      expect(shares.map((s) => s.amountKurus), [2501, 2500]);
      expect((await repository.getShares('b2')).length, 3);
    });

    test('does not change a bill that is already paid', () async {
      await repository.addBill(bill('b1'), members);
      await repository.markBillPaid('b1', 'mehmet');

      // The form still has the old, unpaid bill.
      final update = repository.updateBill(bill('b1', amountKurus: 1), [
        'ayse',
      ]);

      await expectLater(update, throwsStateError);
      final saved = (await repository.getBills('h1')).single;
      expect(saved.amountKurus, 10000);
      expect(saved.paidBy, 'mehmet');
      expect((await repository.getShares('b1')).length, 3);
      expect(notifications.scheduled, isEmpty);
    });

    test('does not change a bill when a share is already paid', () async {
      await repository.addBill(bill('b1'), members);
      await repository.markSharePaid('b1', 'mehmet');

      final update = repository.updateBill(bill('b1', amountKurus: 1), [
        'ayse',
      ]);

      await expectLater(update, throwsStateError);
      expect((await repository.getBills('h1')).single.amountKurus, 10000);
      final shares = await repository.getShares('b1');
      expect(shares.length, 3);
      expect(shares.where((s) => s.isPaid).single.memberId, 'mehmet');
    });

    test('keeps the old bill if a new share cannot be saved', () async {
      await repository.addBill(bill('b1'), members);

      final update = repository.updateBill(bill('b1', amountKurus: 1), [
        'no-such-member',
      ]);

      await expectLater(update, throwsA(isA<DatabaseException>()));
      expect((await repository.getBills('h1')).single.amountKurus, 10000);
      expect((await repository.getShares('b1')).length, 3);
    });

    test('rejects an empty member list', () async {
      await repository.addBill(bill('b1'), members);
      expect(() => repository.updateBill(bill('b1'), []), throwsArgumentError);
    });
  });

  group('reminders', () {
    test('editing the bill schedules its reminder again', () async {
      await repository.addBill(bill('b1'), members);
      notifications.scheduled.clear();

      await repository.updateBill(bill('b1'), members);

      expect(notifications.scheduled, {'b1'});
    });

    test('adding an unpaid bill schedules its reminder', () async {
      await repository.addBill(bill('b1'), members);

      expect(notifications.scheduled, {'b1'});
    });

    test('adding a bill that is already paid schedules nothing', () async {
      await repository.addBill(bill('b1', paidBy: 'ayse'), members);

      expect(notifications.scheduled, isEmpty);
    });

    test('paying the bill cancels its reminder', () async {
      await repository.addBill(bill('b1'), members);
      await repository.addBill(bill('b2'), members);

      await repository.markBillPaid('b1', 'mehmet');

      expect(notifications.scheduled, {'b2'});
    });

    test('paying only a share keeps the reminder', () async {
      await repository.addBill(bill('b1'), members);

      await repository.markSharePaid('b1', 'mehmet');

      expect(notifications.scheduled, {'b1'});
    });

    test(
      'the last share paid on an unpaid bill cancels the reminder',
      () async {
        await repository.addBill(bill('b1'), members);

        for (final member in members) {
          expect(notifications.scheduled, {'b1'});
          await repository.markSharePaid('b1', member);
        }

        expect(notifications.scheduled, isEmpty);
        expect((await repository.getBills('h1')).single.paidBy, isNull);
      },
    );

    test('deleting the bill cancels its reminder', () async {
      await repository.addBill(bill('b1'), members);

      await repository.deleteBill('b1');

      expect(notifications.scheduled, isEmpty);
    });
  });

  test('getBills returns the bill due first at the top', () async {
    await repository.addBill(
      bill('later', dueDate: DateTime.utc(2026, 12, 5)),
      members,
    );
    await repository.addBill(
      bill('sooner', dueDate: DateTime.utc(2026, 11, 20)),
      members,
    );

    final bills = await repository.getBills('h1');
    expect(bills.map((b) => b.id), ['sooner', 'later']);
    expect(await repository.getBills('other-house'), isEmpty);
  });

  test('markBillPaid sets the payer and marks only their share', () async {
    await repository.addBill(bill('b1'), members);

    await repository.markBillPaid('b1', 'samet');

    final saved = (await repository.getBills('h1')).single;
    expect(saved.paidBy, 'samet');
    final shares = await repository.getShares('b1');
    final paid = shares.where((s) => s.isPaid).toList();
    expect(paid.single.memberId, 'samet');
    expect(paid.single.paidAt, now);
  });

  test('markSharePaid sets paid_at for one member only', () async {
    await repository.addBill(bill('b1'), members);
    await repository.markBillPaid('b1', 'ayse');

    await repository.markSharePaid('b1', 'mehmet');

    final shares = {
      for (final s in await repository.getShares('b1')) s.memberId: s,
    };
    expect(shares['mehmet']!.paidAt, now);
    expect(shares['samet']!.isPaid, isFalse);
  });

  test('markSharePaid works before anyone paid the whole bill', () async {
    await repository.addBill(bill('b1'), members);

    await repository.markSharePaid('b1', 'samet');

    final saved = (await repository.getBills('h1')).single;
    expect(saved.paidBy, isNull);
    final shares = {
      for (final s in await repository.getShares('b1')) s.memberId: s,
    };
    expect(shares['samet']!.paidAt, now);
    expect(shares['ayse']!.isPaid, isFalse);
    expect(shares['mehmet']!.isPaid, isFalse);
  });

  test('deleteBill deletes the bill and its shares', () async {
    await repository.addBill(bill('b1'), members);
    await repository.addBill(bill('b2'), members);

    await repository.deleteBill('b1');

    expect((await repository.getBills('h1')).map((b) => b.id), ['b2']);
    expect(await repository.getShares('b1'), isEmpty);
    expect((await repository.getShares('b2')).length, 3);
  });
}

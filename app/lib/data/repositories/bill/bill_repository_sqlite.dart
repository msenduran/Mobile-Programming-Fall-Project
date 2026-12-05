import 'package:sqflite/sqflite.dart';

import '../../../domain/bill_status.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';
import '../../../domain/monthly_repeat.dart';
import '../../../utils/money.dart';
import '../../services/database/app_database.dart';
import '../../services/notification_service.dart';
import 'bill_repository.dart';

/// [BillRepository] that stores bills and shares in SQLite, on this phone.
/// [BillRepositoryFirebase] uses it for the local copy.
///
/// It also keeps the due date reminders in sync: a reminder is scheduled when
/// a bill is added or edited and cancelled when the bill is paid (by one
/// member, or share by share by everyone) or deleted.
class BillRepositorySqlite implements BillRepository {
  /// [clock] is only given in tests, to control the time saved in `paid_at`.
  BillRepositorySqlite(
    this._appDatabase,
    this._notifications, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _appDatabase;
  final NotificationService _notifications;
  final DateTime Function() _clock;

  int get _nowMillis => _clock().toUtc().millisecondsSinceEpoch;

  @override
  Future<void> addBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    _checkMemberIds(memberIds);
    // Checked before the transaction, so a wrong split saves nothing.
    final amounts = splitBill(
      bill.amountKurus,
      memberIds.length,
      customKurus: amountsKurus,
    );
    final db = await _appDatabase.database;

    // A bill is never saved without its shares: if one insert fails,
    // nothing is saved.
    await db.transaction((txn) async {
      await txn.insert('bills', bill.toMap());
      await _insertShares(txn, bill, memberIds, amounts);
      if (bill.paidBy != null) {
        await _markShareAsPaid(txn, bill.id, bill.paidBy!);
      }
    });
    // Only after the bill is saved; it does nothing for a paid bill.
    await _notifications.scheduleBillReminder(bill);
  }

  @override
  Future<void> updateBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  }) async {
    _checkMemberIds(memberIds);
    final amounts = splitBill(
      bill.amountKurus,
      memberIds.length,
      customKurus: amountsKurus,
    );
    final db = await _appDatabase.database;

    await db.transaction((txn) async {
      // A bill is only changed while nobody has paid anything: not the whole
      // bill (paid_by) and not a share, because the shares are split again.
      // Checked here too, in case a housemate paid while the form was open.
      final updated = await txn.update(
        'bills',
        bill.toMap(),
        where:
            'id = ? AND paid_by IS NULL AND NOT EXISTS '
            '(SELECT 1 FROM bill_shares WHERE bill_id = ? AND paid_at IS NOT NULL)',
        whereArgs: [bill.id, bill.id],
      );
      if (updated == 0) throw StateError('Bill is paid or deleted');

      // Nobody has paid yet, so the old shares can simply be replaced.
      await txn.delete(
        'bill_shares',
        where: 'bill_id = ?',
        whereArgs: [bill.id],
      );
      await _insertShares(txn, bill, memberIds, amounts);
    });
    // Replaces the reminder of the old due date.
    await _notifications.scheduleBillReminder(bill);
  }

  void _checkMemberIds(List<String> memberIds) {
    if (memberIds.isEmpty) {
      throw ArgumentError.value(memberIds, 'memberIds', 'must not be empty');
    }
    if (memberIds.toSet().length != memberIds.length) {
      throw ArgumentError.value(memberIds, 'memberIds', 'has duplicates');
    }
  }

  /// Saves one share per member: `memberIds[i]` pays `amounts[i]`.
  Future<void> _insertShares(
    DatabaseExecutor db,
    Bill bill,
    List<String> memberIds,
    List<int> amounts,
  ) async {
    for (var i = 0; i < memberIds.length; i++) {
      final share = BillShare(
        billId: bill.id,
        memberId: memberIds[i],
        amountKurus: amounts[i],
      );
      await db.insert('bill_shares', share.toMap());
    }
  }

  @override
  Future<List<Bill>> getBills(String houseId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'bills',
      where: 'house_id = ?',
      whereArgs: [houseId],
      orderBy: 'due_date, created_at',
    );
    return rows.map(Bill.fromMap).toList();
  }

  /// The bill with [billId], or null. Not part of [BillRepository]: only
  /// [BillRepositoryFirebase] needs it, to find the house of a bill.
  Future<Bill?> getBill(String billId) async {
    final db = await _appDatabase.database;
    final rows = await db.query('bills', where: 'id = ?', whereArgs: [billId]);
    return rows.isEmpty ? null : Bill.fromMap(rows.first);
  }

  @override
  Future<List<BillShare>> getShares(String billId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'bill_shares',
      where: 'bill_id = ?',
      whereArgs: [billId],
      orderBy: 'rowid',
    );
    return rows.map(BillShare.fromMap).toList();
  }

  @override
  Future<void> markBillPaid(String billId, String memberId) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await txn.update(
        'bills',
        {'paid_by': memberId},
        where: 'id = ?',
        whereArgs: [billId],
      );
      await _markShareAsPaid(txn, billId, memberId);
    });
    await _notifications.cancelBillReminder(billId);
  }

  /// Works before and after someone paid the whole bill. If this was the
  /// last unpaid share, the bill is settled and its reminder is cancelled.
  @override
  Future<void> markSharePaid(String billId, String memberId) async {
    final db = await _appDatabase.database;
    await _markShareAsPaid(db, billId, memberId);
    final bill = await getBill(billId);
    if (bill != null && isBillSettled(bill, await getShares(billId))) {
      await _notifications.cancelBillReminder(billId);
    }
  }

  /// Sets `paid_at` of one share to now. A share that is already paid keeps
  /// its first payment time.
  Future<void> _markShareAsPaid(
    DatabaseExecutor db,
    String billId,
    String memberId,
  ) {
    return db.update(
      'bill_shares',
      {'paid_at': _nowMillis},
      where: 'bill_id = ? AND member_id = ? AND paid_at IS NULL',
      whereArgs: [billId, memberId],
    );
  }

  @override
  Future<void> deleteBill(String billId) async {
    final db = await _appDatabase.database;
    // Its shares are deleted by ON DELETE CASCADE (see app_database.dart).
    await db.delete('bills', where: 'id = ?', whereArgs: [billId]);
    await _notifications.cancelBillReminder(billId);
  }

  /// Also returns what was done, so [BillRepositoryFirebase] can send the
  /// same changes to Firestore.
  @override
  Future<List<MonthlyRepeat>> createMonthlyCopies(String houseId) async {
    final repeats = monthlyRepeatsDue(await getBills(houseId), _clock());
    if (repeats.isEmpty) return repeats;

    final db = await _appDatabase.database;
    final created = <Bill>[];
    await db.transaction((txn) async {
      for (final (:from, :next) in repeats) {
        // Skipped if this phone already made it, e.g. when the bills were
        // loaded twice at the same time.
        if (next != null && !await _billExists(txn, next.id)) {
          await txn.insert('bills', next.toMap());
          // Split like the bill it comes from (equally or not). Read in the
          // transaction: [from] can be a copy made a moment ago.
          final shares = await txn.query(
            'bill_shares',
            where: 'bill_id = ?',
            whereArgs: [from.id],
            orderBy: 'rowid',
          );
          for (final row in shares) {
            final share = BillShare.fromMap(row);
            await txn.insert(
              'bill_shares',
              BillShare(
                billId: next.id,
                memberId: share.memberId,
                amountKurus: share.amountKurus,
              ).toMap(),
            );
          }
          created.add(next);
        }
        // Only the newest bill of a series repeats.
        await txn.update(
          'bills',
          {'repeat_day': null},
          where: 'id = ?',
          whereArgs: [from.id],
        );
      }
    });
    for (final bill in created) {
      await _notifications.scheduleBillReminder(bill);
    }
    return repeats;
  }

  Future<bool> _billExists(DatabaseExecutor db, String billId) async {
    final rows = await db.query(
      'bills',
      columns: ['id'],
      where: 'id = ?',
      whereArgs: [billId],
    );
    return rows.isNotEmpty;
  }

  @override
  Future<void> stopRepeating(String billId) async {
    final db = await _appDatabase.database;
    await db.update(
      'bills',
      {'repeat_day': null},
      where: 'id = ?',
      whereArgs: [billId],
    );
  }

  // Everything is on this phone, so nothing changes elsewhere.
  @override
  Stream<void> get changes => const Stream.empty();
}

import 'package:sqflite/sqflite.dart';

import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';
import '../../../domain/models/house.dart';
import '../../../domain/models/member.dart';
import 'app_database.dart';

/// Writes rows that came from Firestore into SQLite.
///
/// The screens always read from SQLite, so the app works without internet.
/// [HouseSyncService] and the `_firebase` repositories use this class to copy
/// what is in Firestore into the local tables.
///
/// "Save" means insert the row, or update it if a row with the same id is
/// already there. We don't use `INSERT OR REPLACE`: SQLite does a replace by
/// deleting the old row first, and ON DELETE CASCADE would then delete the
/// house's members and bills too.
class LocalCache {
  LocalCache(this._appDatabase);

  final AppDatabase _appDatabase;

  Future<void> saveHouse(House house) async {
    final db = await _appDatabase.database;
    await _save(db, 'houses', house.toMap(), 'id = ?', [house.id]);
  }

  Future<void> saveMember(Member member) async {
    final db = await _appDatabase.database;
    await _save(db, 'members', member.toMap(), 'id = ?', [member.id]);
  }

  /// Saves a bill together with all of its shares. Shares that are not in
  /// [shares] are deleted: the bill was edited and no longer includes them.
  Future<void> saveBill(Bill bill, List<BillShare> shares) async {
    final db = await _appDatabase.database;
    await db.transaction((txn) async {
      await _save(txn, 'bills', bill.toMap(), 'id = ?', [bill.id]);
      final memberIds = [for (final share in shares) share.memberId];
      final marks = List.filled(memberIds.length, '?').join(', ');
      await txn.delete(
        'bill_shares',
        where: 'bill_id = ? AND member_id NOT IN ($marks)',
        whereArgs: [bill.id, ...memberIds],
      );
      for (final share in shares) {
        await _save(
          txn,
          'bill_shares',
          share.toMap(),
          'bill_id = ? AND member_id = ?',
          [share.billId, share.memberId],
        );
      }
    });
  }

  /// Deletes a bill that was deleted on another phone. Its shares are
  /// deleted by ON DELETE CASCADE.
  Future<void> deleteBill(String billId) async {
    final db = await _appDatabase.database;
    await db.delete('bills', where: 'id = ?', whereArgs: [billId]);
  }

  /// Deletes the whole local copy, e.g. when the user signs out.
  Future<void> clear() => _appDatabase.clear();

  /// Ids of the bills of a house that are in SQLite right now.
  Future<Set<String>> billIds(String houseId) async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      'bills',
      columns: ['id'],
      where: 'house_id = ?',
      whereArgs: [houseId],
    );
    return {for (final row in rows) row['id'] as String};
  }

  /// Update the row; if no row was updated, it is new, so insert it.
  Future<void> _save(
    DatabaseExecutor db,
    String table,
    Map<String, Object?> row,
    String where,
    List<Object?> whereArgs,
  ) async {
    final updated = await db.update(
      table,
      row,
      where: where,
      whereArgs: whereArgs,
    );
    if (updated == 0) await db.insert(table, row);
  }
}

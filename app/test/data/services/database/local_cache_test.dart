import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/services/database/app_database.dart';
import 'package:ogrenci_evim/data/services/database/local_cache.dart';
import 'package:ogrenci_evim/domain/models/bill.dart';
import 'package:ogrenci_evim/domain/models/bill_share.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() => databaseFactory = databaseFactoryFfiNoIsolate);

  test('saveBill deletes the share of a member who was taken off', () async {
    final appDatabase = AppDatabase(path: inMemoryDatabasePath);
    final db = await appDatabase.database;
    addTearDown(db.close);
    await db.insert('houses', {
      'id': 'h1',
      'name': 'Avcılar Evi',
      'invite_code': 'K7Q2XM',
      'created_at': 0,
    });
    for (final id in ['ayse', 'mehmet']) {
      await db.insert('members', {
        'id': id,
        'house_id': 'h1',
        'name': id,
        'created_at': 0,
      });
    }
    final bill = Bill(
      id: 'b1',
      houseId: 'h1',
      title: 'Elektrik',
      category: BillCategory.electricity,
      amountKurus: 100,
      dueDate: DateTime.utc(2026, 12, 10),
      createdBy: 'ayse',
      createdAt: DateTime.utc(2026, 12),
    );
    BillShare share(String memberId, int amountKurus) =>
        BillShare(billId: 'b1', memberId: memberId, amountKurus: amountKurus);
    final cache = LocalCache(appDatabase);
    await cache.saveBill(bill, [share('ayse', 50), share('mehmet', 50)]);

    // A housemate edited the bill on their phone.
    await cache.saveBill(bill, [share('ayse', 100)]);

    final rows = await db.query('bill_shares');
    expect(rows.single['member_id'], 'ayse');
    expect(rows.single['amount_kurus'], 100);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ogrenci_evim/data/services/database/app_database.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  // Tests run on the computer, not on Android, so we use the desktop
  // (FFI) version of sqflite with a fresh in-memory database for each test.
  setUpAll(() => databaseFactory = databaseFactoryFfiNoIsolate);

  late Database db;

  setUp(() async {
    db = await AppDatabase(path: inMemoryDatabasePath).database;
    await db.insert('houses', {
      'id': 'h1',
      'name': 'Avcılar Evi',
      'invite_code': 'K7Q2XM',
      'created_at': 0,
    });
    for (final id in ['m1', 'm2']) {
      await db.insert('members', {
        'id': id,
        'house_id': 'h1',
        'name': id,
        'created_at': 0,
      });
    }
    await db.insert('bills', {
      'id': 'b1',
      'house_id': 'h1',
      'title': 'Kira',
      'category': 'rent',
      'amount_kurus': 1000000,
      'due_date': 0,
      'created_by': 'm1',
      'created_at': 0,
    });
    for (final id in ['m1', 'm2']) {
      await db.insert('bill_shares', {
        'bill_id': 'b1',
        'member_id': id,
        'amount_kurus': 500000,
      });
    }
  });

  tearDown(() => db.close());

  Future<int> count(String table) async =>
      Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM $table'))!;

  test('creates all tables', () async {
    expect(await count('houses'), 1);
    expect(await count('members'), 2);
    expect(await count('bills'), 1);
    expect(await count('bill_shares'), 2);
  });

  test('deleting a house deletes its members, bills and shares', () async {
    await db.delete('houses', where: 'id = ?', whereArgs: ['h1']);

    expect(await count('members'), 0);
    expect(await count('bills'), 0);
    expect(await count('bill_shares'), 0);
  });

  test('a bill cannot belong to a house that does not exist', () async {
    final insert = db.insert('bills', {
      'id': 'b2',
      'house_id': 'no-such-house',
      'title': 'Su',
      'category': 'water',
      'amount_kurus': 30000,
      'due_date': 0,
      'created_by': 'm1',
      'created_at': 0,
    });

    await expectLater(insert, throwsA(isA<DatabaseException>()));
  });

  test('a member has only one share per bill', () async {
    final insert = db.insert('bill_shares', {
      'bill_id': 'b1',
      'member_id': 'm1',
      'amount_kurus': 1,
    });

    await expectLater(insert, throwsA(isA<DatabaseException>()));
  });

  test('invite codes are unique', () async {
    final insert = db.insert('houses', {
      'id': 'h2',
      'name': 'Başka Ev',
      'invite_code': 'K7Q2XM',
      'created_at': 0,
    });

    await expectLater(insert, throwsA(isA<DatabaseException>()));
  });

  test('clear deletes everything', () async {
    // A database of its own, so clear() runs on the AppDatabase we fill.
    await db.close();
    final path = '${Directory.systemTemp.createTempSync().path}/clear.db';
    final appDatabase = AppDatabase(path: path);
    db = await appDatabase.database;
    await db.insert('houses', {
      'id': 'h1',
      'name': 'Avcılar Evi',
      'invite_code': 'K7Q2XM',
      'created_at': 0,
    });
    await db.insert('members', {
      'id': 'm1',
      'house_id': 'h1',
      'name': 'Ayşe',
      'created_at': 0,
    });

    await appDatabase.clear();
    expect(await count('houses'), 0);
    expect(await count('members'), 0);
  });

  test('version 1 databases get the user_id column', () async {
    // A file database, because an in-memory one is gone after closing it.
    final path = '${Directory.systemTemp.createTempSync().path}/v1.db';
    final v1 = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE members (id TEXT PRIMARY KEY, house_id TEXT NOT NULL, '
          'name TEXT NOT NULL, created_at INTEGER NOT NULL)',
        );
        // Later migrations change the bills table too.
        await db.execute(_billsTableV2);
      },
    );
    await v1.insert('members', {
      'id': 'm1',
      'house_id': 'h1',
      'name': 'Ayşe',
      'created_at': 0,
    });
    await v1.close();

    final upgraded = await AppDatabase(path: path).database;
    final rows = await upgraded.query('members');
    expect(rows.single['name'], 'Ayşe');
    expect(rows.single.containsKey('user_id'), isTrue);
    expect(rows.single['user_id'], isNull);
    await upgraded.close();
  });

  test('version 2 databases get the repeat_day column', () async {
    final path = '${Directory.systemTemp.createTempSync().path}/v2.db';
    final v2 = await openDatabase(
      path,
      version: 2,
      onCreate: (db, _) async {
        await db.execute(_billsTableV2);
        // Version 4 changes the members table.
        await db.execute(
          'CREATE TABLE members (id TEXT PRIMARY KEY, house_id TEXT NOT NULL, '
          'name TEXT NOT NULL, created_at INTEGER NOT NULL, user_id TEXT)',
        );
      },
    );
    await v2.insert('bills', {
      'id': 'b1',
      'house_id': 'h1',
      'title': 'Kira',
      'category': 'rent',
      'amount_kurus': 900000,
      'due_date': 0,
      'created_by': 'm1',
      'created_at': 0,
    });
    await v2.close();

    final upgraded = await AppDatabase(path: path).database;
    final rows = await upgraded.query('bills');
    expect(rows.single['title'], 'Kira');
    // Bills from before don't repeat.
    expect(rows.single.containsKey('repeat_day'), isTrue);
    expect(rows.single['repeat_day'], isNull);
    await upgraded.close();
  });

  test('version 3 databases get the left_at column', () async {
    final path = '${Directory.systemTemp.createTempSync().path}/v3.db';
    final v3 = await openDatabase(
      path,
      version: 3,
      onCreate: (db, _) async {
        await db.execute(
          'CREATE TABLE members (id TEXT PRIMARY KEY, house_id TEXT NOT NULL, '
          'name TEXT NOT NULL, created_at INTEGER NOT NULL, user_id TEXT)',
        );
        await db.execute(_billsTableV2);
      },
    );
    await v3.insert('members', {
      'id': 'm1',
      'house_id': 'h1',
      'name': 'Ayşe',
      'created_at': 0,
    });
    await v3.close();

    final upgraded = await AppDatabase(path: path).database;
    final rows = await upgraded.query('members');
    expect(rows.single['name'], 'Ayşe');
    // Everyone still lives in the house.
    expect(rows.single.containsKey('left_at'), isTrue);
    expect(rows.single['left_at'], isNull);
    await upgraded.close();
  });
}

/// The bills table as versions 1 and 2 created it.
const _billsTableV2 =
    'CREATE TABLE bills (id TEXT PRIMARY KEY, house_id TEXT NOT NULL, '
    'title TEXT NOT NULL, category TEXT NOT NULL, '
    'amount_kurus INTEGER NOT NULL, due_date INTEGER NOT NULL, paid_by TEXT, '
    'created_by TEXT NOT NULL, created_at INTEGER NOT NULL)';

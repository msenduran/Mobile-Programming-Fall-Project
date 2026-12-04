import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../../domain/bill_status.dart';
import '../../../domain/models/house.dart';
import '../../../domain/models/member.dart';
import '../database/local_cache.dart';
import '../notification_service.dart';
import 'firestore_docs.dart';

/// Keeps the SQLite copy of the current house in step with Firestore.
///
/// How the data moves:
///
/// 1. A change made on this phone is written to SQLite and to Firestore
///    (see the `_firebase` repositories). Firestore keeps the write in a
///    queue while there is no internet and sends it later.
/// 2. This service listens to the house's documents in Firestore. Every
///    change, from this phone or another one, is saved into SQLite with
///    [LocalCache], and [changes] fires so the screens load again.
///
/// If two phones change the same thing, the one Firestore got last wins.
class HouseSyncService {
  HouseSyncService(this._firestore, this._cache, this._notifications);

  final FirebaseFirestore _firestore;
  final LocalCache _cache;
  final NotificationService _notifications;

  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  String? _houseId;

  /// Fires after something from Firestore was saved into SQLite.
  Stream<void> get changes => _changes.stream;

  /// Downloads the house, its members and bills once. Used right after
  /// joining a house, before the screens read SQLite.
  Future<void> pull(String houseId) async {
    final house = await FirestoreDocs.house(_firestore, houseId).get();
    if (!house.exists) return;
    await _cache.saveHouse(House.fromMap(house.data()!));
    final members = await FirestoreDocs.members(_firestore, houseId).get();
    for (final doc in members.docs) {
      await _cache.saveMember(Member.fromMap(doc.data()));
    }
    final bills = await FirestoreDocs.bills(_firestore, houseId).get();
    await _applyBills(houseId, bills);
  }

  /// Starts listening to [houseId]. Listening to another house stops the
  /// old one first.
  void start(String houseId) {
    if (_houseId == houseId) return;
    stop();
    _houseId = houseId;

    // Order matters because of the foreign keys in SQLite: a member needs
    // its house, a bill needs its members. So each listener starts after the
    // first snapshot of the one before it has been saved.
    var membersStarted = false;
    var billsStarted = false;

    void listenBills() {
      _listen(FirestoreDocs.bills(_firestore, houseId).snapshots(), (s) async {
        await _applyBills(houseId, s);
      });
    }

    void listenMembers() {
      _listen(FirestoreDocs.members(_firestore, houseId).snapshots(), (
        snapshot,
      ) async {
        for (final doc in snapshot.docs) {
          await _cache.saveMember(Member.fromMap(doc.data()));
        }
        if (!billsStarted) {
          billsStarted = true;
          listenBills();
        }
      });
    }

    _listen(FirestoreDocs.house(_firestore, houseId).snapshots(), (
      snapshot,
    ) async {
      if (!snapshot.exists) return;
      await _cache.saveHouse(House.fromMap(snapshot.data()!));
      if (!membersStarted) {
        membersStarted = true;
        listenMembers();
      }
    });
  }

  /// Stops listening, e.g. when the user signs out.
  void stop() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    _subscriptions.clear();
    _houseId = null;
  }

  void _listen<T>(Stream<T> stream, Future<void> Function(T) onData) {
    _subscriptions.add(
      stream.listen(
        (data) async {
          await onData(data);
          _changes.add(null);
        },
        // E.g. permission denied right after signing out. The data in SQLite
        // stays as it is; there is nothing the user can do about it.
        onError: (Object error) => debugPrint('Sync error: $error'),
      ),
    );
  }

  /// Saves every bill in [snapshot] and deletes the local bills that are no
  /// longer in Firestore (deleted on another phone, maybe while this one was
  /// off). Reminders follow the bills: scheduled for unpaid ones, cancelled
  /// for paid or deleted ones.
  Future<void> _applyBills(
    String houseId,
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    final remoteIds = <String>{};
    for (final doc in snapshot.docs) {
      final (bill, shares) = FirestoreDocs.billFromDoc(doc.data());
      remoteIds.add(bill.id);
      await _cache.saveBill(bill, shares);
      isBillSettled(bill, shares)
          ? await _notifications.cancelBillReminder(bill.id)
          : await _notifications.scheduleBillReminder(bill);
    }
    for (final id in await _cache.billIds(houseId)) {
      if (remoteIds.contains(id)) continue;
      await _cache.deleteBill(id);
      await _notifications.cancelBillReminder(id);
    }
  }
}

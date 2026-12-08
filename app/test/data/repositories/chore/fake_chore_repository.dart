import 'dart:async';

import 'package:ogrenci_evim/data/repositories/chore/chore_repository.dart';
import 'package:ogrenci_evim/domain/chore_rotation.dart';
import 'package:ogrenci_evim/domain/models/chore.dart';

class FakeChoreRepository implements ChoreRepository {
  final _chores = <Chore>[];
  final _changes = StreamController<void>.broadcast();

  /// How many times [updateRota] was called, to check that a rota is not
  /// saved again and again.
  int rotaUpdates = 0;

  List<Chore> get chores => List.unmodifiable(_chores);

  @override
  Stream<List<Chore>> watchChores(String houseId) async* {
    yield _chores.where((c) => c.houseId == houseId).toList();
    yield* _changes.stream.map(
      (_) => _chores.where((c) => c.houseId == houseId).toList(),
    );
  }

  @override
  Future<void> addChore(Chore chore) async {
    _chores.add(chore);
    _changes.add(null);
  }

  @override
  Future<void> markDone(Chore chore, String memberId, DateTime now) async {
    final index = _chores.indexWhere((c) => c.id == chore.id);
    if (index < 0) return;
    final c = _chores[index];
    if (choreMemberOnDuty(c, now) != memberId || choreDoneThisWeek(c, now)) {
      return;
    }
    _chores[index] = Chore(
      id: c.id,
      houseId: c.houseId,
      name: c.name,
      memberOrder: c.memberOrder,
      startDate: c.startDate,
      lastDoneBy: memberId,
      lastDoneAt: now,
    );
    _changes.add(null);
  }

  @override
  Future<void> updateRota(Chore chore) async {
    final index = _chores.indexWhere((c) => c.id == chore.id);
    if (index < 0) return;
    rotaUpdates++;
    _chores[index] = chore;
    _changes.add(null);
  }

  @override
  Future<void> deleteChore(String houseId, String choreId) async {
    _chores.removeWhere((c) => c.houseId == houseId && c.id == choreId);
    _changes.add(null);
  }
}

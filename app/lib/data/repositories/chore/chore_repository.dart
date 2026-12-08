import '../../../domain/models/chore.dart';

/// The chore rota of a house.
abstract class ChoreRepository {
  /// The chores of the house, updated live.
  Stream<List<Chore>> watchChores(String houseId);

  Future<void> addChore(Chore chore);

  /// Saves that [memberId] did [chore] this week. Does nothing if it isn't
  /// their turn or the chore is already done this week.
  Future<void> markDone(Chore chore, String memberId, DateTime now);

  /// Saves a new member order and start week (see `choreWithMembers`).
  Future<void> updateRota(Chore chore);

  Future<void> deleteChore(String houseId, String choreId);
}

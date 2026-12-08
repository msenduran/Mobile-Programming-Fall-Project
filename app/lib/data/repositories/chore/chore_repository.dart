import '../../../domain/models/chore.dart';

abstract class ChoreRepository {
  Stream<List<Chore>> watchChores(String houseId);
  Future<void> addChore(Chore chore);
  Future<void> markDone(
    String houseId,
    String choreId,
    String memberId,
    DateTime now,
  );
}

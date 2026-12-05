import '../../../domain/models/house.dart';
import '../../../domain/models/member.dart';

/// Houses and their members.
///
/// Screens and ViewModels use this abstract class. [HouseRepositorySqlite]
/// keeps everything on this phone; [HouseRepositoryFirebase] shares the
/// house with the other members' phones and keeps a copy in SQLite.
abstract class HouseRepository {
  /// Creates a house with a new invite code and makes [memberName] its first
  /// member, linked to the signed in user. Returns the house and that member.
  ///
  /// Throws [OfflineException] if the house can't be created without
  /// internet.
  Future<(House, Member)> createHouse(String houseName, String memberName);

  /// Adds [memberName] to the house with [inviteCode], linked to the signed
  /// in user. If this user is already a member, returns that member; if
  /// they had left the house, they live there again.
  ///
  /// The code is not case sensitive and spaces are ignored. Throws
  /// [InviteCodeNotFoundException] if no house has this code and
  /// [OfflineException] if there is no internet.
  Future<Member> joinHouse(String inviteCode, String memberName);

  /// Returns the house with [houseId], or `null` if it doesn't exist.
  Future<House?> getHouse(String houseId);

  /// Returns the members of the house, oldest first, including the ones who
  /// left (their names are still needed for old bills).
  Future<List<Member>> getMembers(String houseId);

  /// The signed in user's member [memberId] leaves [houseId]. The member is
  /// marked as left, not deleted, and the user can no longer see the house.
  /// The copy of the house on this phone is deleted.
  ///
  /// Whether they may leave (no open debts...) is checked before, with
  /// `checkLeaving`. Throws [OfflineException] if there is no internet.
  Future<void> leaveHouse(String houseId, String memberId);

  /// Returns the id of a house that [userId] is a member of, or null. Used
  /// after signing in on a phone that doesn't know the house yet.
  Future<String?> houseIdOfUser(String userId);

  /// Starts copying changes to [houseId] made on other phones into this
  /// phone. Does nothing when everything is on one phone.
  void startSync(String houseId);

  /// Stops [startSync] when the user signs out, and forgets the copy of the
  /// house on this phone so the next user of the phone doesn't see it.
  Future<void> stopSync();

  /// Fires when the house, its members or its bills changed on another phone.
  Stream<void> get changes;
}

/// Thrown when something needs the internet and there is none.
class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'No internet connection';
}

/// Thrown by [HouseRepository.joinHouse] when the invite code is wrong.
class InviteCodeNotFoundException implements Exception {
  const InviteCodeNotFoundException(this.inviteCode);

  final String inviteCode;

  @override
  String toString() => 'No house with invite code "$inviteCode"';
}

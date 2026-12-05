import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';

/// Bills of a house and how they are shared between members.
///
/// Screens and ViewModels use this abstract class. [BillRepositorySqlite]
/// keeps the bills on this phone; [BillRepositoryFirebase] also sends them to
/// the other members' phones.
abstract class BillRepository {
  /// Saves [bill] and one [BillShare] per member in [memberIds].
  ///
  /// The amount is split evenly, unless [amountsKurus] gives each member's
  /// amount (in the same order as [memberIds]); see `splitBill`.
  ///
  /// If [Bill.paidBy] is already set, the payer's own share is marked as paid.
  /// Throws [ArgumentError] if [memberIds] is empty or has duplicates, or if
  /// [amountsKurus] doesn't add up to the bill.
  Future<void> addBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  });

  /// Saves the new details of a bill nobody has paid yet (not the whole bill
  /// and no share), and splits its amount again between [memberIds], like
  /// [addBill].
  ///
  /// Throws [StateError] if the bill or a share was paid, or the bill was
  /// deleted, in the meantime, and [ArgumentError] like [addBill].
  Future<void> updateBill(
    Bill bill,
    List<String> memberIds, {
    List<int>? amountsKurus,
  });

  /// Returns the bills of the house, the one due first at the top.
  Future<List<Bill>> getBills(String houseId);

  /// Returns the shares of a bill in the order the members were given.
  Future<List<BillShare>> getShares(String billId);

  /// [memberId] paid the whole bill. Their own share counts as paid; the
  /// other members now owe their shares to them.
  Future<void> markBillPaid(String billId, String memberId);

  /// [memberId] paid their own share: to the member who paid the bill, or,
  /// if nobody paid it yet, straight to the landlord or the company.
  Future<void> markSharePaid(String billId, String memberId);

  /// Deletes the bill and its shares.
  Future<void> deleteBill(String billId);

  /// Adds next month's copy of every monthly bill of the house whose due
  /// day has passed (see `monthlyRepeatsDue`). The copy is split like the
  /// bill it comes from, and nobody has paid it yet.
  ///
  /// Safe to call often, e.g. every time the bills are loaded: a copy is
  /// only made once.
  Future<void> createMonthlyCopies(String houseId);

  /// The bill no longer comes back every month. Copies that were already
  /// made stay. Works for paid bills too.
  Future<void> stopRepeating(String billId);

  /// Fires when bills changed on another phone, so lists can load again.
  Stream<void> get changes;
}

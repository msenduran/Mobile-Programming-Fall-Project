import 'models/bill.dart';
import 'models/bill_share.dart';

/// True when nothing is left to pay for [bill]:
///
/// - someone paid the whole bill ([Bill.paidBy] is set), or
/// - every member paid their own share, e.g. each housemate sent their part
///   of the rent to the landlord. Then [Bill.paidBy] stays null and nobody
///   owes anybody.
///
/// [shares] are the shares of [bill]. A settled bill is never overdue, has
/// no reminder and can't be edited.
bool isBillSettled(Bill bill, List<BillShare> shares) =>
    bill.isPaid || (shares.isNotEmpty && shares.every((s) => s.isPaid));

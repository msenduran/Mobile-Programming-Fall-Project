import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../../utils/format.dart';
import '../../core/empty_state.dart';
import '../../core/session_view_model.dart';
import '../view_models/bills_view_model.dart';
import 'bill_category_icon.dart';

/// The Bills tab on the home screen: every bill of the current house.
///
/// The tab makes its own [BillsViewModel], so the list is loaded again each
/// time the tab is opened.
class BillsTab extends StatelessWidget {
  const BillsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final houseId = context.watch<SessionViewModel>().house!.id;

    return ChangeNotifierProvider(
      // A new house id (after leaving and joining another house) makes a
      // new ViewModel thanks to the key below.
      key: ValueKey(houseId),
      create: (context) =>
          BillsViewModel(context.read<BillRepository>(), houseId)..load(),
      child: const _BillsView(),
    );
  }
}

class _BillsView extends StatelessWidget {
  const _BillsView();

  Future<void> _openAndReload(
    BuildContext context,
    String route, [
    Object? arguments,
  ]) async {
    final viewModel = context.read<BillsViewModel>();
    await Navigator.pushNamed(context, route, arguments: arguments);
    await viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewModel = context.watch<BillsViewModel>();

    final Widget body;
    if (viewModel.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (viewModel.bills.isEmpty) {
      body = EmptyState(
        icon: Icons.receipt_long_outlined,
        title: l10n.billsEmptyTitle,
        message: l10n.billsEmptyMessage,
      );
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.only(bottom: 88), // room for the button
        itemCount: viewModel.bills.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final bill = viewModel.bills[index];
          return BillListTile(
            bill: bill,
            settled: viewModel.isSettled(bill),
            overdue: viewModel.isOverdue(bill),
            onTap: () => _openAndReload(context, Routes.billDetail, bill),
          );
        },
      );
    }

    return Scaffold(
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openAndReload(context, Routes.addBill),
        icon: const Icon(Icons.add),
        label: Text(l10n.addBillTitle),
      ),
    );
  }
}

/// One bill in the list: category icon, title, due date, amount and who
/// paid it. Overdue bills are shown in the error colour.
///
/// [settled] is true when nothing is left to pay, also when nobody paid the
/// whole bill but everyone paid their own share.
class BillListTile extends StatelessWidget {
  const BillListTile({
    super.key,
    required this.bill,
    required this.overdue,
    this.settled = false,
    this.onTap,
  });

  final Bill bill;
  final bool overdue;
  final bool settled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final session = context.watch<SessionViewModel>();

    final String status;
    final Color statusColor;
    if (bill.paidBy case final payer?) {
      status = l10n.billPaidBy(session.memberName(payer));
      statusColor = theme.colorScheme.primary;
    } else if (settled) {
      status = l10n.billAllSharesPaid;
      statusColor = theme.colorScheme.primary;
    } else if (overdue) {
      status = l10n.billOverdue;
      statusColor = theme.colorScheme.error;
    } else {
      status = l10n.billUnpaid;
      statusColor = theme.colorScheme.onSurfaceVariant;
    }

    return ListTile(
      onTap: onTap,
      leading: CircleAvatar(
        backgroundColor: overdue
            ? theme.colorScheme.errorContainer
            : theme.colorScheme.secondaryContainer,
        child: Icon(billCategoryIcon(bill.category)),
      ),
      title: Text(bill.title),
      subtitle: Text(
        '${l10n.billDueOn(formatDate(bill.dueDate, locale))} · $status',
        style: TextStyle(color: statusColor),
      ),
      trailing: Text(
        formatKurus(bill.amountKurus, locale),
        style: theme.textTheme.titleMedium,
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/models/bill_share.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../../utils/format.dart';
import '../../core/session_view_model.dart';
import '../view_models/bill_detail_view_model.dart';
import 'add_bill_screen.dart';
import 'bill_category_icon.dart';

/// One bill: its amount, who paid it, and every member's share.
///
/// Opened with the [Bill] as the route argument. The current member can mark
/// the whole bill or only their own share as paid here.
class BillDetailScreen extends StatelessWidget {
  const BillDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bill = ModalRoute.of(context)!.settings.arguments as Bill;

    return ChangeNotifierProvider(
      create: (context) =>
          BillDetailViewModel(context.read<BillRepository>(), bill)..load(),
      child: const _BillDetailView(),
    );
  }
}

class _BillDetailView extends StatelessWidget {
  const _BillDetailView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final session = context.watch<SessionViewModel>();
    final viewModel = context.watch<BillDetailViewModel>();
    final bill = viewModel.bill;
    final me = session.currentMember!.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.billDetailTitle),
        actions: [
          if (viewModel.canEdit)
            IconButton(
              tooltip: l10n.editBillTitle,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => _edit(context),
            ),
          IconButton(
            tooltip: l10n.deleteBillTooltip,
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 28,
                child: Icon(billCategoryIcon(bill.category), size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bill.title, style: theme.textTheme.titleLarge),
                    Text(billCategoryName(bill.category, l10n)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            formatKurus(bill.amountKurus, locale),
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: 4),
          Text(l10n.billDueOn(formatDate(bill.dueDate, locale))),
          if (bill.repeatDay case final day?)
            Row(
              children: [
                Icon(Icons.repeat, size: 18, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(l10n.billRepeatsMonthly(day))),
                TextButton(
                  onPressed: () => _stopRepeating(context),
                  child: Text(l10n.stopRepeatingButton),
                ),
              ],
            ),
          const SizedBox(height: 4),
          Text(
            switch (bill.paidBy) {
              final payer? => l10n.billPaidBy(session.memberName(payer)),
              null when viewModel.isSettled => l10n.billAllSharesPaid,
              null => l10n.billUnpaid,
            },
            style: TextStyle(
              color: viewModel.isSettled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          if (viewModel.canPayBill)
            FilledButton.icon(
              onPressed: () => viewModel.markBillPaid(me),
              icon: const Icon(Icons.payments),
              label: Text(
                viewModel.isPartlyPaid
                    ? l10n.iPaidRestButton
                    : l10n.iPaidBillButton,
              ),
            ),
          if (viewModel.canPayBill && viewModel.canPayShare(me))
            const SizedBox(height: 8),
          if (viewModel.canPayShare(me))
            FilledButton.tonalIcon(
              onPressed: () => viewModel.markSharePaid(me),
              icon: const Icon(Icons.check),
              label: Text(l10n.iPaidShareButton),
            ),
          // Both buttons at once only before anyone paid the whole bill;
          // then say which one is which.
          if (viewModel.canPayBill && viewModel.canPayShare(me)) ...[
            const SizedBox(height: 8),
            Text(l10n.billPayHint, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          Text(l10n.billSharesSection, style: theme.textTheme.titleMedium),
          if (viewModel.isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          for (final share in viewModel.shares)
            _ShareTile(bill: bill, share: share, isMe: share.memberId == me),
        ],
      ),
    );
  }

  Future<void> _edit(BuildContext context) async {
    final viewModel = context.read<BillDetailViewModel>();
    final EditBillArguments arguments = (
      bill: viewModel.bill,
      shares: viewModel.shares,
    );
    await Navigator.pushNamed(context, Routes.addBill, arguments: arguments);
    await viewModel.load();
  }

  Future<void> _stopRepeating(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.stopRepeatingTitle),
        content: Text(l10n.stopRepeatingMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.stopRepeatingButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<BillDetailViewModel>().stopRepeating();
  }

  Future<void> _delete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteBillTitle),
        content: Text(l10n.deleteBillMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancelButton),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteButton),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<BillDetailViewModel>().delete();
    if (context.mounted) Navigator.pop(context);
  }
}

/// A member's share of the bill and whether they paid it.
class _ShareTile extends StatelessWidget {
  const _ShareTile({
    required this.bill,
    required this.share,
    required this.isMe,
  });

  final Bill bill;
  final BillShare share;
  final bool isMe;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final name = context.watch<SessionViewModel>().memberName(share.memberId);

    // The payer's own share counts as paid. A share can be paid before
    // anyone pays the whole bill. Until someone does, nobody owes anything
    // yet.
    final String status;
    final IconData icon;
    final Color color;
    if (bill.paidBy == share.memberId) {
      (status, icon, color) = (
        l10n.shareStatusPayer,
        Icons.verified,
        theme.colorScheme.primary,
      );
    } else if (share.isPaid) {
      (status, icon, color) = (
        l10n.shareStatusPaid,
        Icons.check_circle,
        theme.colorScheme.primary,
      );
    } else if (!bill.isPaid) {
      (status, icon, color) = (
        l10n.shareStatusWaiting,
        Icons.schedule,
        theme.colorScheme.onSurfaceVariant,
      );
    } else {
      (status, icon, color) = (
        l10n.shareStatusOwes,
        Icons.error_outline,
        theme.colorScheme.error,
      );
    }

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: color),
      title: Text(isMe ? l10n.memberYou(name) : name),
      subtitle: Text(status, style: TextStyle(color: color)),
      trailing: Text(formatKurus(share.amountKurus, locale)),
    );
  }
}

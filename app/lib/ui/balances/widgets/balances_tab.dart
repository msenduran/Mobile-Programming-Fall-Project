import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../../utils/format.dart';
import '../../core/empty_state.dart';
import '../../core/session_view_model.dart';
import '../view_models/balances_view_model.dart';

/// The Balances tab on the home screen: a card that opens the monthly
/// spending summary, the current member's totals, then every debt in the
/// house.
///
/// Like the Bills tab, it makes its own ViewModel, so the debts are
/// calculated again each time the tab is opened.
class BalancesTab extends StatelessWidget {
  const BalancesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final houseId = context.watch<SessionViewModel>().house!.id;

    return ChangeNotifierProvider(
      key: ValueKey(houseId),
      create: (context) =>
          BalancesViewModel(context.read<BillRepository>(), houseId)..load(),
      child: const _BalancesView(),
    );
  }
}

class _BalancesView extends StatelessWidget {
  const _BalancesView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final session = context.watch<SessionViewModel>();
    final viewModel = context.watch<BalancesViewModel>();
    final me = session.currentMember!.id;

    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final spendingCard = _SpendingSummaryCard(
      thisMonth: formatKurus(viewModel.thisMonthKurus, locale),
    );
    if (viewModel.debts.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          spendingCard,
          EmptyState(
            icon: Icons.account_balance_wallet_outlined,
            title: l10n.balancesEmptyTitle,
            message: l10n.balancesEmptyMessage,
          ),
        ],
      );
    }

    String name(String memberId) {
      final memberName = session.memberName(memberId);
      return memberId == me ? l10n.memberYou(memberName) : memberName;
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        spendingCard,
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _TotalCard(
                label: l10n.balanceYouOwe,
                amount: formatKurus(viewModel.totalOwedBy(me), locale),
                color: theme.colorScheme.errorContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _TotalCard(
                label: l10n.balanceYouGet,
                amount: formatKurus(viewModel.totalOwedTo(me), locale),
                color: theme.colorScheme.primaryContainer,
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(l10n.balancesAllDebts, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(l10n.balancesHowToSettle, style: theme.textTheme.bodySmall),
        for (final debt in viewModel.debts)
          ListTile(
            contentPadding: EdgeInsets.zero,
            // "Ayşe → Mehmet"; the current member's debts stand out.
            leading: CircleAvatar(
              backgroundColor: debt.fromMemberId == me
                  ? theme.colorScheme.errorContainer
                  : theme.colorScheme.surfaceContainerHighest,
              child: const Icon(Icons.payments_outlined),
            ),
            title: Text(
              '${name(debt.fromMemberId)} → ${name(debt.toMemberId)}',
            ),
            trailing: Text(
              formatKurus(debt.amountKurus, locale),
              style: theme.textTheme.titleMedium,
            ),
          ),
      ],
    );
  }
}

/// Opens the monthly spending screen and shows this month's total.
class _SpendingSummaryCard extends StatelessWidget {
  const _SpendingSummaryCard({required this.thisMonth});

  final String thisMonth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card.outlined(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: const Icon(Icons.bar_chart),
        title: Text(l10n.spendingSummaryTitle),
        subtitle: Text(l10n.spendingThisMonth(thisMonth)),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.pushNamed(context, Routes.spendingSummary),
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amount,
    required this.color,
  });

  final String label;
  final String amount;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card.filled(
      color: color,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: theme.textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(amount, style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}

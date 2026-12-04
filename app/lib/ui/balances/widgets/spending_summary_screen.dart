import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/repositories/bill/bill_repository.dart';
import '../../../domain/models/bill.dart';
import '../../../domain/spending_calculator.dart';
import '../../../l10n/app_localizations.dart';
import '../../../utils/format.dart';
import '../../bills/widgets/bill_category_icon.dart';
import '../../core/empty_state.dart';
import '../../core/session_view_model.dart';
import '../view_models/spending_summary_view_model.dart';

/// How much the house spends in a month: a month picker, the total and a bar
/// chart per category. Opened from the card on the Balances tab.
class SpendingSummaryScreen extends StatelessWidget {
  const SpendingSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final houseId = context.watch<SessionViewModel>().house!.id;

    return ChangeNotifierProvider(
      key: ValueKey(houseId),
      create: (context) =>
          SpendingSummaryViewModel(context.read<BillRepository>(), houseId)
            ..load(),
      child: const _SpendingSummaryView(),
    );
  }
}

class _SpendingSummaryView extends StatelessWidget {
  const _SpendingSummaryView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final viewModel = context.watch<SpendingSummaryViewModel>();
    final spending = viewModel.spending;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.spendingSummaryTitle)),
      body: viewModel.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Month picker: ‹ Aralık 2026 ›
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.spendingPreviousMonth,
                      icon: const Icon(Icons.chevron_left),
                      onPressed: viewModel.previousMonth,
                    ),
                    Expanded(
                      child: Text(
                        formatMonth(viewModel.year, viewModel.month, locale),
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.spendingNextMonth,
                      icon: const Icon(Icons.chevron_right),
                      onPressed: viewModel.nextMonth,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                if (spending.isEmpty)
                  EmptyState(
                    icon: Icons.bar_chart,
                    title: l10n.spendingEmptyTitle,
                    message: l10n.spendingEmptyMessage,
                  )
                else ...[
                  Card.filled(
                    color: theme.colorScheme.primaryContainer,
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.spendingMonthTotal,
                            style: theme.textTheme.labelLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            formatKurus(spending.totalKurus, locale),
                            style: theme.textTheme.headlineMedium,
                          ),
                          Text(
                            l10n.spendingBillCount(spending.billCount),
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.spendingByCategory,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 200,
                    child: SpendingBarChart(spending: spending),
                  ),
                  const SizedBox(height: 8),
                  // The exact amounts under the chart, also for screen
                  // readers, which can't read the bars.
                  for (final MapEntry(key: category, value: amount)
                      in spending.byCategory.entries)
                    if (amount > 0)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: theme.colorScheme.secondaryContainer,
                          child: Icon(billCategoryIcon(category)),
                        ),
                        title: Text(billCategoryName(category, l10n)),
                        trailing: Text(
                          formatKurus(amount, locale),
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                ],
              ],
            ),
    );
  }
}

/// One bar per category, in the order of [BillCategory.values], with the
/// category's icon under it. Tapping a bar shows its name and amount.
class SpendingBarChart extends StatelessWidget {
  const SpendingBarChart({super.key, required this.spending});

  final MonthlySpending spending;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    const categories = BillCategory.values;

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          // Amounts are in the list under the chart, so no numbers on the
          // sides: only the category icons at the bottom.
          leftTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          topTitles: const AxisTitles(),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                child: Icon(
                  billCategoryIcon(categories[value.toInt()]),
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => colors.inverseSurface,
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final category = categories[group.x];
              return BarTooltipItem(
                '${billCategoryName(category, l10n)}\n'
                '${formatKurus(spending.byCategory[category]!, locale)}',
                TextStyle(color: colors.onInverseSurface),
              );
            },
          ),
        ),
        barGroups: [
          for (var i = 0; i < categories.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  // fl_chart works with doubles; lira is enough for a bar.
                  toY: spending.byCategory[categories[i]]! / 100,
                  color: colors.primary,
                  width: 22,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

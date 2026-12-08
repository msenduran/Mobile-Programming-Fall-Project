import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/app_localizations.dart';
import '../../../routing/routes.dart';
import '../../balances/widgets/balances_tab.dart';
import '../../bills/widgets/bills_tab.dart';
import '../../chat/widgets/chat_tab.dart';
import '../../core/session_view_model.dart';

/// First screen of the app, with a bottom bar for bills, balances and chat.
///
/// The selected tab is short-lived UI state, so it is kept in this widget's
/// State instead of a ViewModel.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;

  static const _tabs = [BillsTab(), BalancesTab(), ChatTab()];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionViewModel>();

    return Scaffold(
      appBar: AppBar(
        // House name, with the current member under it so it is always
        // clear who is using the app in the phase 1 demo.
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(session.house?.name ?? l10n.appTitle),
            if (session.currentMember case final member?)
              Text(
                l10n.currentMemberLabel(member.name),
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: l10n.shoppingTitle,
            icon: const Icon(Icons.shopping_cart_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.shopping),
          ),
          IconButton(
            tooltip: l10n.choresTitle,
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed: () => Navigator.pushNamed(context, Routes.chores),
          ),
          IconButton(
            tooltip: l10n.settingsTooltip,
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
          ),
        ],
      ),
      body: _tabs[_selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.tabBills,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: const Icon(Icons.account_balance_wallet),
            label: l10n.tabBalances,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline),
            selectedIcon: const Icon(Icons.chat_bubble),
            label: l10n.tabChat,
          ),
        ],
      ),
    );
  }
}

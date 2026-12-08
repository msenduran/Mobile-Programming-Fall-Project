import 'package:flutter/material.dart';

import '../ui/balances/widgets/spending_summary_screen.dart';
import '../ui/bills/widgets/add_bill_screen.dart';
import '../ui/bills/widgets/bill_detail_screen.dart';
import '../ui/chores/widgets/chore_screen.dart';
import '../ui/home/widgets/root_screen.dart';
import '../ui/house/widgets/create_house_screen.dart';
import '../ui/house/widgets/join_house_screen.dart';
import '../ui/settings/widgets/settings_screen.dart';
import '../ui/shopping/widgets/shopping_screen.dart';

/// Route names and the route table used by [MaterialApp].
///
/// To add a screen: add a name here and map it to the screen in [table].
abstract final class Routes {
  /// Home screen, or the welcome screen if there is no house yet.
  static const home = '/';
  static const createHouse = '/house/create';
  static const joinHouse = '/house/join';
  static const settings = '/settings';
  static const shopping = '/shopping';

  /// Adds a bill, or edits one if the route argument is `EditBillArguments`.
  static const addBill = '/bills/add';

  /// Needs the `Bill` to show as the route argument.
  static const billDetail = '/bills/detail';

  /// Monthly spending summary with a chart, opened from the Balances tab.
  static const spendingSummary = '/balances/spending';

  static const chores = '/chores';
  static final Map<String, WidgetBuilder> table = {
    home: (context) => const RootScreen(),
    createHouse: (context) => const CreateHouseScreen(),
    joinHouse: (context) => const JoinHouseScreen(),
    settings: (context) => const SettingsScreen(),
    shopping: (context) => const ShoppingScreen(),
    addBill: (context) => const AddBillScreen(),
    billDetail: (context) => const BillDetailScreen(),
    chores: (context) => const ChoreScreen(),
    spendingSummary: (context) => const SpendingSummaryScreen(),
  };
}

import 'package:flutter/material.dart';

import '../../../domain/models/bill.dart';

/// The icon shown for each bill category in lists and forms.
IconData billCategoryIcon(BillCategory category) => switch (category) {
  BillCategory.rent => Icons.home,
  BillCategory.electricity => Icons.bolt,
  BillCategory.water => Icons.water_drop,
  BillCategory.gas => Icons.local_fire_department,
  BillCategory.internet => Icons.wifi,
  BillCategory.other => Icons.receipt,
};

import 'package:material_ui/material_ui.dart';

import '../../core/database/tables.dart';
import '../../core/theme/app_colors.dart';

extension TransactionStyle on TransactionType {
  String get label => switch (this) {
    TransactionType.expense => 'Expense',
    TransactionType.income => 'Income',
    TransactionType.transfer => 'Transfer',
  };

  Color get accentColor => switch (this) {
    TransactionType.expense => AppColors.expense,
    TransactionType.income => AppColors.income,
    TransactionType.transfer => AppColors.lavender,
  };

  IconData get iconData => switch (this) {
    TransactionType.expense => Icons.arrow_outward_rounded,
    TransactionType.income => Icons.south_west_rounded,
    TransactionType.transfer => Icons.swap_horiz_rounded,
  };
}

IconData categoryIcon(String icon) => switch (icon) {
  'food' => Icons.restaurant_rounded,
  'transport' => Icons.train_rounded,
  'shopping' => Icons.shopping_bag_outlined,
  'groceries' => Icons.shopping_cart_outlined,
  'education' => Icons.school_outlined,
  'entertainment' => Icons.movie_outlined,
  'subscriptions' => Icons.subscriptions_outlined,
  'health' => Icons.medical_services_outlined,
  'bills' => Icons.receipt_long_outlined,
  'personal' => Icons.face_outlined,
  'travel' => Icons.flight_rounded,
  'gifts' => Icons.card_giftcard_rounded,
  'allowance' => Icons.payments_outlined,
  'salary' => Icons.work_outline_rounded,
  'freelance' => Icons.laptop_mac_rounded,
  'refund' => Icons.replay_rounded,
  'interest' => Icons.trending_up_rounded,
  _ => Icons.more_horiz_rounded,
};

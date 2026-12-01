import 'package:material_ui/material_ui.dart';

import '../../core/database/tables.dart';
import '../../core/theme/app_colors.dart';

extension AccountStyle on AccountType {
  String get label => switch (this) {
    AccountType.cash => 'Cash',
    AccountType.bank => 'Bank account',
    AccountType.wallet => 'Digital wallet',
    AccountType.creditCard => 'Credit card',
    AccountType.investment => 'Investment',
    AccountType.other => 'Other',
  };

  IconData get iconData => switch (this) {
    AccountType.cash => Icons.payments_outlined,
    AccountType.bank => Icons.account_balance_outlined,
    AccountType.wallet => Icons.account_balance_wallet_outlined,
    AccountType.creditCard => Icons.credit_card_rounded,
    AccountType.investment => Icons.trending_up_rounded,
    AccountType.other => Icons.savings_outlined,
  };

  Color get accentColor => switch (this) {
    AccountType.cash => AppColors.warning,
    AccountType.bank => AppColors.mint,
    AccountType.wallet => AppColors.lavender,
    AccountType.creditCard => AppColors.expense,
    AccountType.investment => const Color(0xFF8BB8FF),
    AccountType.other => const Color(0xFFB0B0B8),
  };
}

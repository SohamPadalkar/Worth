import '../../core/database/app_database.dart';

class AccountSummary {
  const AccountSummary({required this.account, required this.balancePaise});

  final Account account;
  final int balancePaise;
}

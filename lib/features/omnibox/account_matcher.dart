import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';

class AccountMatcher {
  AccountMatcher._();

  static Account? match(String? hint, List<Account> accounts) {
    final active = accounts.where((account) => !account.isArchived).toList();

    if (hint == null || hint.trim().isEmpty) {
      return active.length == 1 ? active.first : null;
    }

    final normalized = hint.trim().toLowerCase();

    final exactMatches = active
        .where((account) => account.name.trim().toLowerCase() == normalized)
        .toList();

    if (exactMatches.length == 1) {
      return exactMatches.first;
    }

    final partialMatches = active
        .where((account) => account.name.toLowerCase().contains(normalized))
        .toList();

    if (partialMatches.length == 1) {
      return partialMatches.first;
    }

    final type = switch (normalized) {
      'cash' => AccountType.cash,
      'bank' => AccountType.bank,
      'wallet' => AccountType.wallet,
      'credit card' => AccountType.creditCard,
      _ => null,
    };

    if (type != null) {
      final typeMatches = active
          .where((account) => account.type == type)
          .toList();

      if (typeMatches.length == 1) {
        return typeMatches.first;
      }
    }

    return null;
  }
}

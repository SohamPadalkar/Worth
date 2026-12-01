import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database_provider.dart';
import 'account_repository.dart';
import 'account_summary.dart';

final accountRepositoryProvider = Provider<AccountRepository>((ref) {
  return AccountRepository(ref.watch(databaseProvider));
});

final accountsProvider = StreamProvider<List<AccountSummary>>((ref) {
  return ref.watch(accountRepositoryProvider).watchAccounts();
});

final totalBalanceProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(accountsProvider)
      .whenData(
        (accounts) => accounts.fold<int>(
          0,
          (total, account) => total + account.balancePaise,
        ),
      );
});

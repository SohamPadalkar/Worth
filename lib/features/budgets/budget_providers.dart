import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics_providers.dart';
import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import 'budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  return BudgetRepository(ref.watch(databaseProvider));
});

final budgetsProvider =
    StreamProvider.family<List<Budget>, ({int year, int month})>((ref, period) {
      return ref
          .watch(budgetRepositoryProvider)
          .watchBudgets(year: period.year, month: period.month);
    });

final currentBudgetsProvider = Provider<AsyncValue<List<Budget>>>((ref) {
  final now = ref.watch(analyticsClockProvider).asData?.value ?? DateTime.now();

  return ref.watch(budgetsProvider((year: now.year, month: now.month)));
});

final monthlyBudgetProvider = Provider<AsyncValue<Budget?>>((ref) {
  return ref.watch(currentBudgetsProvider).whenData((budgets) {
    for (final budget in budgets) {
      if (budget.categoryId == null) {
        return budget;
      }
    }

    return null;
  });
});

final categoryBudgetsProvider = Provider<AsyncValue<List<Budget>>>((ref) {
  return ref
      .watch(currentBudgetsProvider)
      .whenData(
        (budgets) =>
            budgets.where((budget) => budget.categoryId != null).toList(),
      );
});

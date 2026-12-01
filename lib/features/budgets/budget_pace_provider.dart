import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics_providers.dart';
import 'budget_providers.dart';
import 'budget_pace.dart';

final budgetPaceProvider = Provider<AsyncValue<BudgetPace?>>((ref) {
  final budget = ref.watch(monthlyBudgetProvider);
  final analytics = ref.watch(monthlyAnalyticsProvider);

  return budget.when(
    data: (monthlyBudget) {
      if (monthlyBudget == null) {
        return const AsyncData<BudgetPace?>(null);
      }

      return analytics.when(
        data: (data) => AsyncData<BudgetPace?>(
          BudgetPace(
            budgetPaise: monthlyBudget.amountPaise,
            spentPaise: data.expensePaise,
            daysInMonth: data.daysInMonth,
            elapsedDays: data.elapsedDays,
          ),
        ),
        loading: () => const AsyncLoading<BudgetPace?>(),
        error: (error, stackTrace) =>
            AsyncError<BudgetPace?>(error, stackTrace),
      );
    },
    loading: () => const AsyncLoading<BudgetPace?>(),
    error: (error, stackTrace) => AsyncError<BudgetPace?>(error, stackTrace),
  );
});

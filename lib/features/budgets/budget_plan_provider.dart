import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics_providers.dart';
import '../accounts/account_providers.dart';
import 'budget_providers.dart';
import 'budget_summary.dart';

final budgetPlanProvider = Provider<AsyncValue<BudgetPlan>>((ref) {
  final budgets = ref.watch(currentBudgetsProvider);

  final analytics = ref.watch(monthlyAnalyticsProvider);

  final liquidBalance = ref.watch(availableBalanceProvider);

  return budgets.when(
    data: (budgetList) {
      return analytics.when(
        data: (monthlyAnalytics) {
          return liquidBalance.when(
            data: (balance) {
              BudgetSummary? overall;

              final categorySummaries = <BudgetSummary>[];

              final categoryExpenses = <String, int>{
                for (final category in monthlyAnalytics.categorySpending)
                  category.categoryId: category.amountPaise,
              };

              for (final budget in budgetList) {
                if (budget.categoryId == null) {
                  overall = BudgetSummary(
                    budget: budget,
                    spentPaise: monthlyAnalytics.expensePaise,
                  );
                } else {
                  categorySummaries.add(
                    BudgetSummary(
                      budget: budget,
                      spentPaise: categoryExpenses[budget.categoryId] ?? 0,
                    ),
                  );
                }
              }

              categorySummaries.sort(
                (a, b) => b.usagePercentage.compareTo(a.usagePercentage),
              );

              return AsyncData(
                BudgetPlan(
                  monthlyBudget: overall,
                  categoryBudgets: List.unmodifiable(categorySummaries),
                  liquidBalancePaise: balance,
                  daysRemaining:
                      monthlyAnalytics.daysInMonth -
                      monthlyAnalytics.elapsedDays +
                      1,
                ),
              );
            },
            loading: () => const AsyncLoading(),
            error: (error, stackTrace) => AsyncError(error, stackTrace),
          );
        },
        loading: () => const AsyncLoading(),
        error: (error, stackTrace) => AsyncError(error, stackTrace),
      );
    },
    loading: () => const AsyncLoading(),
    error: (error, stackTrace) => AsyncError(error, stackTrace),
  );
});

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/analytics/analytics_providers.dart';

import '../accounts/account_providers.dart';
import '../budgets/budget_plan_provider.dart';
import '../budgets/budget_pace.dart';
import '../goals/goal_providers.dart';

import 'smart_insight.dart';
import 'smart_insight_engine.dart';

final smartInsightsProvider = Provider<AsyncValue<List<SmartInsight>>>((ref) {
  final analytics = ref.watch(monthlyAnalyticsProvider);

  final plan = ref.watch(budgetPlanProvider);

  final goals = ref.watch(goalsProvider);

  final accounts = ref.watch(accountsProvider);

  return analytics.when(
    data: (analyticsData) => plan.when(
      data: (planData) => goals.when(
        data: (goalData) => accounts.when(
          data: (accountData) {
            final monthlyBudget = planData.monthlyBudget;

            final pace = monthlyBudget == null
                ? null
                : BudgetPace(
                    budgetPaise: monthlyBudget.limitPaise,
                    spentPaise: analyticsData.expensePaise,
                    daysInMonth: analyticsData.daysInMonth,
                    elapsedDays: analyticsData.elapsedDays,
                  );

            return AsyncData<List<SmartInsight>>(
              SmartInsightEngine.generate(
                analytics: analyticsData,
                plan: planData,
                goals: goalData,
                accountCount: accountData.length,
                pace: pace,
              ),
            );
          },

          loading: () => const AsyncLoading<List<SmartInsight>>(),

          error: (error, stackTrace) =>
              AsyncError<List<SmartInsight>>(error, stackTrace),
        ),

        loading: () => const AsyncLoading<List<SmartInsight>>(),

        error: (error, stackTrace) =>
            AsyncError<List<SmartInsight>>(error, stackTrace),
      ),

      loading: () => const AsyncLoading<List<SmartInsight>>(),

      error: (error, stackTrace) =>
          AsyncError<List<SmartInsight>>(error, stackTrace),
    ),

    loading: () => const AsyncLoading<List<SmartInsight>>(),

    error: (error, stackTrace) =>
        AsyncError<List<SmartInsight>>(error, stackTrace),
  );
});

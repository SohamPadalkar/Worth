import 'dart:math' as math;

import '../../core/database/app_database.dart';

class BudgetSummary {
  const BudgetSummary({required this.budget, required this.spentPaise});

  final Budget budget;
  final int spentPaise;

  int get limitPaise => budget.amountPaise;

  int get remainingPaise => limitPaise - spentPaise;

  double get usagePercentage =>
      limitPaise <= 0 ? 0 : spentPaise / limitPaise * 100;

  double get progress => (usagePercentage / 100).clamp(0.0, 1.0).toDouble();

  bool get isOverBudget => spentPaise > limitPaise;

  bool get isNearLimit => usagePercentage >= 80 && !isOverBudget;
}

class BudgetPlan {
  const BudgetPlan({
    required this.monthlyBudget,
    required this.categoryBudgets,
    required this.liquidBalancePaise,
    required this.daysRemaining,
  });

  final BudgetSummary? monthlyBudget;

  final List<BudgetSummary> categoryBudgets;

  final int liquidBalancePaise;

  final int daysRemaining;

  int? get spendablePaise {
    final budget = monthlyBudget;

    if (budget == null) return null;

    return math.max(0, math.min(budget.remainingPaise, liquidBalancePaise));
  }

  int? get safeToSpendTodayPaise {
    final available = spendablePaise;

    if (available == null) return null;

    if (daysRemaining <= 0) return 0;

    return available ~/ daysRemaining;
  }

  int get allocatedCategoryBudgetPaise => categoryBudgets.fold<int>(
    0,
    (total, budget) => total + budget.limitPaise,
  );

  int? get unallocatedBudgetPaise {
    final budget = monthlyBudget;

    if (budget == null) return null;

    return budget.limitPaise - allocatedCategoryBudgetPaise;
  }
}

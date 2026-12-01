import 'dart:math' as math;

import '../budgets/budget_summary.dart';

enum PurchaseRisk {
  withinLimits,
  caution,
  budgetExceeded,
  savingsAtRisk,
  insufficientFunds,
}

class PurchaseSimulation {
  const PurchaseSimulation({
    required this.purchasePaise,
    required this.liquidBalancePaise,
    required this.reservedSavingsPaise,
    required this.remainingBudgetPaise,
    required this.daysRemaining,
  }) : assert(purchasePaise > 0);

  factory PurchaseSimulation.fromPlan({
    required int purchasePaise,
    required BudgetPlan plan,
  }) {
    if (purchasePaise <= 0) {
      throw ArgumentError('Purchase amount must be positive.');
    }

    return PurchaseSimulation(
      purchasePaise: purchasePaise,
      liquidBalancePaise: plan.liquidBalancePaise,
      reservedSavingsPaise: plan.reservedSavingsPaise,
      remainingBudgetPaise: plan.monthlyBudget?.remainingPaise,
      daysRemaining: plan.daysRemaining,
    );
  }

  final int purchasePaise;
  final int liquidBalancePaise;
  final int reservedSavingsPaise;
  final int? remainingBudgetPaise;
  final int daysRemaining;

  // Current financial position.

  int get unreservedBeforePaise => liquidBalancePaise - reservedSavingsPaise;

  int get savingsShortfallBeforePaise => math.max(0, -unreservedBeforePaise);

  // Financial position after the purchase.

  int get liquidAfterPaise => liquidBalancePaise - purchasePaise;

  int get unreservedAfterPaise => liquidAfterPaise - reservedSavingsPaise;

  int? get budgetAfterPaise => remainingBudgetPaise == null
      ? null
      : remainingBudgetPaise! - purchasePaise;

  int get savingsShortfallAfterPaise => math.max(0, -unreservedAfterPaise);

  int get additionalSavingsShortfallPaise =>
      savingsShortfallAfterPaise - savingsShortfallBeforePaise;

  // Spendable funds.

  int? get spendableBeforePaise {
    final budget = remainingBudgetPaise;

    if (budget == null) return null;

    return math.max(0, math.min(budget, unreservedBeforePaise));
  }

  int? get spendableAfterPaise {
    final budget = budgetAfterPaise;

    if (budget == null) return null;

    return math.max(0, math.min(budget, unreservedAfterPaise));
  }

  // Daily spending allowance.

  int? get dailyAllowanceBeforePaise {
    final available = spendableBeforePaise;

    if (available == null) return null;

    if (daysRemaining <= 0) return 0;

    return available ~/ daysRemaining;
  }

  int? get dailyAllowanceAfterPaise {
    final available = spendableAfterPaise;

    if (available == null) return null;

    if (daysRemaining <= 0) return 0;

    return available ~/ daysRemaining;
  }

  int? get dailyAllowanceReductionPaise {
    final before = dailyAllowanceBeforePaise;
    final after = dailyAllowanceAfterPaise;

    if (before == null || after == null) {
      return null;
    }

    return before - after;
  }

  double? get dailyAllowanceReductionPercentage {
    final before = dailyAllowanceBeforePaise;
    final reduction = dailyAllowanceReductionPaise;

    if (before == null || before <= 0 || reduction == null) {
      return null;
    }

    return reduction / before * 100;
  }

  // Purchase impact.

  double? get remainingBudgetConsumedPercentage {
    final budget = remainingBudgetPaise;

    if (budget == null || budget <= 0) {
      return null;
    }

    return purchasePaise / budget * 100;
  }

  double? get liquidBalanceConsumedPercentage {
    if (liquidBalancePaise <= 0) return null;

    return purchasePaise / liquidBalancePaise * 100;
  }

  double? get equivalentSpendingDays {
    final allowance = dailyAllowanceBeforePaise;

    if (allowance == null || allowance <= 0) {
      return null;
    }

    return purchasePaise / allowance;
  }

  bool get hasBudget => remainingBudgetPaise != null;

  bool get exceedsLiquidBalance => purchasePaise > liquidBalancePaise;

  bool get threatensSavings => unreservedAfterPaise < 0;

  bool get exceedsBudget => budgetAfterPaise != null && budgetAfterPaise! < 0;

  // Risk classification.

  PurchaseRisk get risk {
    if (exceedsLiquidBalance) {
      return PurchaseRisk.insufficientFunds;
    }

    if (threatensSavings) {
      return PurchaseRisk.savingsAtRisk;
    }

    if (exceedsBudget) {
      return PurchaseRisk.budgetExceeded;
    }

    if (!hasBudget) {
      return PurchaseRisk.caution;
    }

    final days = equivalentSpendingDays;
    final consumed = remainingBudgetConsumedPercentage;

    if ((days != null && days > 3) || (consumed != null && consumed >= 25)) {
      return PurchaseRisk.caution;
    }

    return PurchaseRisk.withinLimits;
  }
}

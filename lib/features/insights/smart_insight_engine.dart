import '../../core/analytics/monthly_analytics.dart';
import '../../core/utils/currency_formatter.dart';

import '../budgets/budget_pace.dart';
import '../budgets/budget_summary.dart';
import '../goals/goal_summary.dart';

import 'smart_insight.dart';

class SmartInsightEngine {
  SmartInsightEngine._();

  static List<SmartInsight> generate({
    required MonthlyAnalytics analytics,
    required BudgetPlan plan,
    required List<GoalSummary> goals,
    required int accountCount,
    BudgetPace? pace,
  }) {
    final insights = <SmartInsight>[];

    final categoryNames = <String, String>{
      for (final category in analytics.categorySpending)
        category.categoryId: category.name,
    };

    // --------------------------------------------------
    // ONBOARDING
    // --------------------------------------------------

    if (accountCount == 0) {
      insights.add(
        const SmartInsight(
          id: 'no_accounts',
          title: 'Start with your accounts',
          description:
              'Add your bank accounts, cash or wallets '
              'so Worth can understand your finances.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.onboarding,
          action: SmartInsightAction.openWallet,
          actionLabel: 'Set up accounts',
        ),
      );

      return List.unmodifiable(insights);
    }

    if (analytics.transactionCount == 0) {
      insights.add(
        const SmartInsight(
          id: 'no_transactions',
          title: 'Every rupee tells a story',
          description:
              'Start recording your income and expenses '
              'to unlock personalised financial insights.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.onboarding,
          action: SmartInsightAction.openActivity,
          actionLabel: 'View activity',
        ),
      );
    }

    // --------------------------------------------------
    // MONTHLY BUDGET
    // --------------------------------------------------

    final monthlyBudget = plan.monthlyBudget;

    if (monthlyBudget == null) {
      insights.add(
        const SmartInsight(
          id: 'no_budget',
          title: 'Give your spending a limit',
          description:
              'Set a monthly budget to unlock daily '
              'spending allowances and budget alerts.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.budget,
          action: SmartInsightAction.openPlan,
          actionLabel: 'Create a budget',
        ),
      );
    } else if (monthlyBudget.isOverBudget) {
      insights.add(
        SmartInsight(
          id: 'monthly_budget_exceeded',
          title: 'Monthly budget exceeded',
          description:
              'You have exceeded your monthly budget by '
              '${_money(-monthlyBudget.remainingPaise)}. '
              'Review your remaining expenses.',
          severity: SmartInsightSeverity.critical,
          category: SmartInsightCategory.budget,
          action: SmartInsightAction.openPlan,
          actionLabel: 'Review budget',
        ),
      );
    } else if (monthlyBudget.remainingPaise == 0) {
      insights.add(
        const SmartInsight(
          id: 'monthly_budget_used',
          title: 'Monthly budget fully used',
          description:
              'You have reached your monthly spending '
              'limit. Additional expenses will exceed it.',
          severity: SmartInsightSeverity.warning,
          category: SmartInsightCategory.budget,
          action: SmartInsightAction.openPlan,
          actionLabel: 'Review budget',
        ),
      );
    } else if (monthlyBudget.isNearLimit) {
      insights.add(
        SmartInsight(
          id: 'monthly_budget_near_limit',
          title: 'Approaching your monthly limit',
          description:
              'You have used '
              '${monthlyBudget.usagePercentage.toStringAsFixed(0)}% '
              'of your monthly budget. Only '
              '${_money(monthlyBudget.remainingPaise)} '
              'remains.',
          severity: SmartInsightSeverity.warning,
          category: SmartInsightCategory.budget,
          action: SmartInsightAction.openPlan,
          actionLabel: 'Review budget',
        ),
      );
    }

    // --------------------------------------------------
    // CATEGORY BUDGETS
    // --------------------------------------------------

    for (final summary in plan.categoryBudgets) {
      final categoryId = summary.budget.categoryId;

      final name = categoryNames[categoryId] ?? 'Category';

      if (summary.isOverBudget) {
        insights.add(
          SmartInsight(
            id: 'category_over_$categoryId',
            title: '$name budget exceeded',
            description:
                'You have spent '
                '${_money(summary.spentPaise)} '
                'against a budget of '
                '${_money(summary.limitPaise)}.',
            severity: SmartInsightSeverity.critical,
            category: SmartInsightCategory.budget,
            action: SmartInsightAction.openPlan,
            actionLabel: 'Review category budget',
          ),
        );
      } else if (summary.isNearLimit) {
        insights.add(
          SmartInsight(
            id: 'category_near_$categoryId',
            title: '$name budget is nearly used',
            description:
                '${summary.usagePercentage.toStringAsFixed(0)}% '
                'of this category budget has been used. '
                '${_money(summary.remainingPaise)} remains.',
            severity: SmartInsightSeverity.warning,
            category: SmartInsightCategory.budget,
            action: SmartInsightAction.openPlan,
            actionLabel: 'Review category budget',
          ),
        );
      }
    }

    // --------------------------------------------------
    // BUDGET ALLOCATION
    // --------------------------------------------------

    final unallocated = plan.unallocatedBudgetPaise;

    if (unallocated != null && unallocated < 0) {
      insights.add(
        SmartInsight(
          id: 'budget_overallocated',
          title: 'Category budgets are overallocated',
          description:
              'Your category limits exceed your overall '
              'monthly budget by '
              '${_money(unallocated.abs())}.',
          severity: SmartInsightSeverity.warning,
          category: SmartInsightCategory.budget,
          action: SmartInsightAction.openPlan,
          actionLabel: 'Adjust allocations',
        ),
      );
    }

    // --------------------------------------------------
    // SPENDING PACE
    // --------------------------------------------------

    if (pace != null && analytics.elapsedDays >= 5 && !pace.isOverBudget) {
      final deviation = pace.deviationPaise;

      final threshold = pace.budgetPaise ~/ 20;

      if (deviation > threshold) {
        insights.add(
          SmartInsight(
            id: 'spending_ahead_of_pace',
            title: 'Spending ahead of pace',
            description:
                'You have spent ${_money(deviation)} '
                'more than your ideal budget pace '
                'for this point in the month.',
            severity: SmartInsightSeverity.warning,
            category: SmartInsightCategory.spending,
            action: SmartInsightAction.openPlan,
            actionLabel: 'Review spending plan',
          ),
        );
      } else if (deviation < -threshold &&
          analytics.expenseTransactionCount > 0) {
        insights.add(
          SmartInsight(
            id: 'spending_below_pace',
            title: 'Spending below budget pace',
            description:
                'Your recorded spending is '
                '${_money(deviation.abs())} '
                'below your ideal budget pace.',
            severity: SmartInsightSeverity.positive,
            category: SmartInsightCategory.spending,
          ),
        );
      }
    }

    // --------------------------------------------------
    // SAVINGS HEALTH
    // --------------------------------------------------

    if (plan.hasSavingsShortfall && plan.reservedSavingsPaise > 0) {
      insights.add(
        SmartInsight(
          id: 'savings_shortfall',
          title: 'Reserved savings are underfunded',
          description:
              'Your liquid balance falls short of your '
              'reserved savings by '
              '${_money(plan.savingsShortfallPaise)}. '
              'Review your balances or release savings.',
          severity: SmartInsightSeverity.critical,
          category: SmartInsightCategory.savings,
          action: SmartInsightAction.openGoals,
          actionLabel: 'Manage savings',
        ),
      );
    } else if (plan.reservedSavingsPaise > 0) {
      insights.add(
        SmartInsight(
          id: 'savings_covered',
          title: 'Your reserved savings are covered',
          description:
              'Your recorded liquid balance covers '
              '${_money(plan.reservedSavingsPaise)} '
              'in reserved savings.',
          severity: SmartInsightSeverity.positive,
          category: SmartInsightCategory.savings,
          action: SmartInsightAction.openGoals,
          actionLabel: 'View savings goals',
        ),
      );
    }

    // --------------------------------------------------
    // GOAL PROGRESS
    // --------------------------------------------------

    final completed = goals.where((goal) => goal.isCompleted).length;

    if (completed > 0) {
      insights.add(
        SmartInsight(
          id: 'completed_goals',
          title:
              '$completed savings '
              '${completed == 1 ? "goal" : "goals"} completed',
          description:
              'You have reached the target amount '
              'for these savings goals.',
          severity: SmartInsightSeverity.positive,
          category: SmartInsightCategory.savings,
          action: SmartInsightAction.openGoals,
          actionLabel: 'View goals',
        ),
      );
    }

    for (final goal in goals) {
      if (goal.isOverdue(DateTime.now())) {
        insights.add(
          SmartInsight(
            id: 'goal_overdue_${goal.goal.id}',
            title: '${goal.goal.name} deadline passed',
            description:
                '${_money(goal.remainingPaise)} '
                'is still needed to reach your target. '
                'Consider adjusting the deadline.',
            severity: SmartInsightSeverity.warning,
            category: SmartInsightCategory.savings,
            action: SmartInsightAction.openGoals,
            actionLabel: 'Review goal',
          ),
        );
      }
    }

    // --------------------------------------------------
    // CASH FLOW
    // --------------------------------------------------

    if (analytics.incomePaise > 0) {
      final net = analytics.netCashFlowPaise;

      if (net < 0) {
        insights.add(
          SmartInsight(
            id: 'negative_cash_flow',
            title: 'Expenses exceed recorded income',
            description:
                'Your expenses exceed your recorded '
                'income this month by '
                '${_money(net.abs())}.',
            severity: SmartInsightSeverity.warning,
            category: SmartInsightCategory.cashFlow,
            action: SmartInsightAction.openActivity,
            actionLabel: 'Review transactions',
          ),
        );
      } else if (net > 0) {
        insights.add(
          SmartInsight(
            id: 'positive_cash_flow',
            title: 'Positive monthly cash flow',
            description:
                'Your recorded income exceeds expenses '
                'by ${_money(net)} this month.',
            severity: SmartInsightSeverity.positive,
            category: SmartInsightCategory.cashFlow,
          ),
        );
      }
    } else if (analytics.expensePaise > 0) {
      insights.add(
        const SmartInsight(
          id: 'missing_income',
          title: 'No income recorded this month',
          description:
              'Record any income you receive for a '
              'more complete picture of your cash flow.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.cashFlow,
          action: SmartInsightAction.openActivity,
          actionLabel: 'View transactions',
        ),
      );
    }

    // --------------------------------------------------
    // SPENDING CONCENTRATION
    // --------------------------------------------------

    final topCategory = analytics.topCategory;

    if (topCategory != null &&
        analytics.expenseTransactionCount >= 5 &&
        topCategory.percentage >= 40) {
      insights.add(
        SmartInsight(
          id: 'spending_concentration',
          title: '${topCategory.name} leads your spending',
          description:
              '${topCategory.percentage.toStringAsFixed(0)}% '
              'of your recorded expenses are in this '
              'category, totalling '
              '${_money(topCategory.amountPaise)}.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.spending,
          action: SmartInsightAction.openActivity,
          actionLabel: 'Explore spending',
        ),
      );
    }

    // --------------------------------------------------
    // MONTHLY SPENDING TREND
    // --------------------------------------------------

    final change = analytics.spendingChangePercentage;

    final previousMonthDays = DateTime(
      analytics.month.year,
      analytics.month.month,
      0,
    ).day;

    final comparablePeriod = analytics.elapsedDays <= previousMonthDays;

    if (change != null &&
        analytics.elapsedDays >= 7 &&
        comparablePeriod &&
        analytics.expenseTransactionCount >= 5) {
      if (change >= 15) {
        insights.add(
          SmartInsight(
            id: 'spending_increased',
            title: 'Spending has increased',
            description:
                'Your recorded expenses are '
                '${change.toStringAsFixed(1)}% higher '
                'than the corresponding days last month.',
            severity: SmartInsightSeverity.neutral,
            category: SmartInsightCategory.spending,
            action: SmartInsightAction.openActivity,
            actionLabel: 'Explore transactions',
          ),
        );
      } else if (change <= -15) {
        insights.add(
          SmartInsight(
            id: 'spending_decreased',
            title: 'Recorded spending has decreased',
            description:
                'Your recorded expenses are '
                '${change.abs().toStringAsFixed(1)}% lower '
                'than the corresponding days last month.',
            severity: SmartInsightSeverity.neutral,
            category: SmartInsightCategory.spending,
          ),
        );
      }
    }

    // --------------------------------------------------
    // FALLBACK
    // --------------------------------------------------

    if (insights.isEmpty) {
      insights.add(
        const SmartInsight(
          id: 'keep_tracking',
          title: 'Keep building the picture',
          description:
              'Continue recording transactions to '
              'discover meaningful spending patterns.',
          severity: SmartInsightSeverity.neutral,
          category: SmartInsightCategory.onboarding,
        ),
      );
    }

    insights.sort((a, b) => a.severity.index.compareTo(b.severity.index));

    return List.unmodifiable(insights);
  }

  static String _money(int paise) => CurrencyFormatter.format(paise);
}

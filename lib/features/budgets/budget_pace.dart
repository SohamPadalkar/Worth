class BudgetPace {
  const BudgetPace({
    required this.budgetPaise,
    required this.spentPaise,
    required this.daysInMonth,
    required this.elapsedDays,
  }) : assert(budgetPaise > 0),
       assert(daysInMonth > 0),
       assert(elapsedDays >= 0),
       assert(elapsedDays <= daysInMonth);

  final int budgetPaise;
  final int spentPaise;
  final int daysInMonth;
  final int elapsedDays;

  int idealSpendingOnDay(int day) {
    final safeDay = day.clamp(0, daysInMonth).toInt();

    return budgetPaise * safeDay ~/ daysInMonth;
  }

  int get idealSpendingTodayPaise => idealSpendingOnDay(elapsedDays);

  int get deviationPaise => spentPaise - idealSpendingTodayPaise;

  bool get isAheadOfPace => deviationPaise > 0;

  bool get isOnPace => deviationPaise == 0;

  bool get isOverBudget => spentPaise > budgetPaise;

  double get expectedUsagePercentage => elapsedDays / daysInMonth * 100;

  double get actualUsagePercentage => spentPaise / budgetPaise * 100;
}

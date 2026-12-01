class DailySpending {
  const DailySpending({
    required this.day,
    required this.expensePaise,
    required this.cumulativePaise,
    required this.incomePaise,
    required this.cumulativeIncomePaise,
  });

  final int day;

  final int expensePaise;
  final int cumulativePaise;

  final int incomePaise;
  final int cumulativeIncomePaise;

  int get cumulativeNetPaise => cumulativeIncomePaise - cumulativePaise;
}

class CategorySpending {
  const CategorySpending({
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.color,
    required this.amountPaise,
    required this.transactionCount,
    required this.percentage,
  });

  final String categoryId;
  final String name;
  final String icon;
  final int color;
  final int amountPaise;
  final int transactionCount;
  final double percentage;
}

class MonthlyAnalytics {
  const MonthlyAnalytics({
    required this.month,
    required this.incomePaise,
    required this.expensePaise,
    required this.previousMonthExpensePaise,
    required this.transactionCount,
    required this.incomeTransactionCount,
    required this.expenseTransactionCount,
    required this.daysInMonth,
    required this.elapsedDays,
    required this.dailySpending,
    required this.categorySpending,
    required this.previousMonthToDateExpensePaise,
  });

  final DateTime month;

  final int incomePaise;
  final int expensePaise;
  final int previousMonthExpensePaise;
  final int previousMonthToDateExpensePaise;

  final int transactionCount;
  final int incomeTransactionCount;
  final int expenseTransactionCount;

  final int daysInMonth;
  final int elapsedDays;

  final List<DailySpending> dailySpending;
  final List<CategorySpending> categorySpending;

  int get spendingDifferencePaise =>
      expensePaise - previousMonthToDateExpensePaise;

  double? get spendingChangePercentage {
    if (previousMonthToDateExpensePaise == 0) {
      return null;
    }

    return (spendingDifferencePaise / previousMonthToDateExpensePaise) * 100;
  }

  int get netCashFlowPaise => incomePaise - expensePaise;

  int get averageDailyExpensePaise =>
      elapsedDays == 0 ? 0 : expensePaise ~/ elapsedDays;

  int get projectedMonthlyExpensePaise =>
      elapsedDays == 0 ? 0 : (expensePaise * daysInMonth) ~/ elapsedDays;

  double? get savingsRate =>
      incomePaise <= 0 ? null : (netCashFlowPaise / incomePaise) * 100;

  CategorySpending? get topCategory =>
      categorySpending.isEmpty ? null : categorySpending.first;
}

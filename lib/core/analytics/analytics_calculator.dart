import '../database/app_database.dart';
import '../database/tables.dart';
import 'monthly_analytics.dart';

class AnalyticsCalculator {
  AnalyticsCalculator._();

  static MonthlyAnalytics calculate({
    required List<Transaction> transactions,
    required List<Category> categories,
    required DateTime now,
  }) {
    final localNow = now.toLocal();

    final monthStart = DateTime(localNow.year, localNow.month);

    final previousMonthStart = DateTime(localNow.year, localNow.month - 1);

    final nextMonthStart = DateTime(localNow.year, localNow.month + 1);

    final daysInMonth = DateTime(localNow.year, localNow.month + 1, 0).day;

    final elapsedDays = localNow.day;

    int incomePaise = 0;
    int expensePaise = 0;

    int previousMonthExpensePaise = 0;
    int previousMonthToDateExpensePaise = 0;

    int transactionCount = 0;
    int incomeTransactionCount = 0;
    int expenseTransactionCount = 0;

    final dailyExpenses = List<int>.filled(daysInMonth, 0);

    final dailyIncome = List<int>.filled(daysInMonth, 0);

    final categoryAmounts = <String, int>{};
    final categoryCounts = <String, int>{};

    final categoryMap = <String, Category>{
      for (final category in categories) category.id: category,
    };

    for (final transaction in transactions) {
      final date = transaction.occurredAt.toLocal();

      // Ignore future transactions.
      if (date.isAfter(localNow)) continue;

      // Transfers do not count as income or expenses.
      if (transaction.type == TransactionType.transfer) {
        continue;
      }

      // Previous month analytics.
      if (!date.isBefore(previousMonthStart) && date.isBefore(monthStart)) {
        if (transaction.type == TransactionType.expense) {
          previousMonthExpensePaise += transaction.amountPaise;

          // Compare equivalent calendar periods.
          if (date.day <= elapsedDays) {
            previousMonthToDateExpensePaise += transaction.amountPaise;
          }
        }

        continue;
      }

      // Ignore transactions outside the current month.
      if (date.isBefore(monthStart) || !date.isBefore(nextMonthStart)) {
        continue;
      }

      transactionCount++;

      // Income analytics.
      if (transaction.type == TransactionType.income) {
        incomePaise += transaction.amountPaise;
        incomeTransactionCount++;

        dailyIncome[date.day - 1] += transaction.amountPaise;

        continue;
      }

      // Expense analytics.
      expensePaise += transaction.amountPaise;
      expenseTransactionCount++;

      dailyExpenses[date.day - 1] += transaction.amountPaise;

      final categoryId = transaction.categoryId ?? 'uncategorized';

      categoryAmounts.update(
        categoryId,
        (amount) => amount + transaction.amountPaise,
        ifAbsent: () => transaction.amountPaise,
      );

      categoryCounts.update(
        categoryId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    // Daily cumulative cash flow.
    final dailySpending = <DailySpending>[];

    int cumulativeExpense = 0;
    int cumulativeIncome = 0;

    for (int day = 1; day <= elapsedDays; day++) {
      final expense = dailyExpenses[day - 1];
      final income = dailyIncome[day - 1];

      cumulativeExpense += expense;
      cumulativeIncome += income;

      dailySpending.add(
        DailySpending(
          day: day,
          expensePaise: expense,
          cumulativePaise: cumulativeExpense,
          incomePaise: income,
          cumulativeIncomePaise: cumulativeIncome,
        ),
      );
    }

    // Category spending breakdown.
    final categorySpending = <CategorySpending>[];

    for (final entry in categoryAmounts.entries) {
      final category = categoryMap[entry.key];

      categorySpending.add(
        CategorySpending(
          categoryId: entry.key,
          name: category?.name ?? 'Uncategorized',
          icon: category?.icon ?? 'other',
          color: category?.color ?? 0xFF98989F,
          amountPaise: entry.value,
          transactionCount: categoryCounts[entry.key] ?? 0,
          percentage: expensePaise == 0
              ? 0
              : (entry.value / expensePaise) * 100,
        ),
      );
    }

    // Highest spending category first.
    categorySpending.sort((a, b) => b.amountPaise.compareTo(a.amountPaise));

    return MonthlyAnalytics(
      month: monthStart,
      incomePaise: incomePaise,
      expensePaise: expensePaise,
      previousMonthExpensePaise: previousMonthExpensePaise,
      previousMonthToDateExpensePaise: previousMonthToDateExpensePaise,
      transactionCount: transactionCount,
      incomeTransactionCount: incomeTransactionCount,
      expenseTransactionCount: expenseTransactionCount,
      daysInMonth: daysInMonth,
      elapsedDays: elapsedDays,
      dailySpending: List.unmodifiable(dailySpending),
      categorySpending: List.unmodifiable(categorySpending),
    );
  }
}

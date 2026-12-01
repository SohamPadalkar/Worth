import 'package:flutter_test/flutter_test.dart';

import 'package:worth/features/budgets/budget_pace.dart';

void main() {
  group('BudgetPace', () {
    test('Calculates ideal daily spending', () {
      const pace = BudgetPace(
        budgetPaise: 300000,
        spentPaise: 100000,
        daysInMonth: 30,
        elapsedDays: 10,
      );

      expect(pace.idealSpendingTodayPaise, 100000);
      expect(pace.isOnPace, isTrue);
      expect(pace.deviationPaise, 0);
    });

    test('Detects spending ahead of pace', () {
      const pace = BudgetPace(
        budgetPaise: 300000,
        spentPaise: 150000,
        daysInMonth: 30,
        elapsedDays: 10,
      );

      expect(pace.isAheadOfPace, isTrue);
      expect(pace.deviationPaise, 50000);
      expect(pace.isOverBudget, isFalse);
    });

    test('Detects spending below pace', () {
      const pace = BudgetPace(
        budgetPaise: 300000,
        spentPaise: 50000,
        daysInMonth: 30,
        elapsedDays: 10,
      );

      expect(pace.isAheadOfPace, isFalse);
      expect(pace.deviationPaise, -50000);
    });

    test('Detects exceeded budget', () {
      const pace = BudgetPace(
        budgetPaise: 300000,
        spentPaise: 350000,
        daysInMonth: 30,
        elapsedDays: 20,
      );

      expect(pace.isOverBudget, isTrue);
    });

    test('Handles the first day', () {
      const pace = BudgetPace(
        budgetPaise: 310000,
        spentPaise: 0,
        daysInMonth: 31,
        elapsedDays: 1,
      );

      expect(pace.idealSpendingTodayPaise, 10000);
    });

    test('Handles the final day', () {
      const pace = BudgetPace(
        budgetPaise: 310000,
        spentPaise: 310000,
        daysInMonth: 31,
        elapsedDays: 31,
      );

      expect(pace.expectedUsagePercentage, 100);
      expect(pace.actualUsagePercentage, 100);
      expect(pace.isOnPace, isTrue);
      expect(pace.isOverBudget, isFalse);
    });
  });
}

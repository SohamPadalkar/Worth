import 'package:flutter_test/flutter_test.dart';

import 'package:worth/features/simulator/purchase_simulation.dart';

void main() {
  PurchaseSimulation simulate({
    int purchase = 10000,
    int liquid = 1000000,
    int reserved = 300000,
    int? budget = 600000,
    int days = 20,
  }) {
    return PurchaseSimulation(
      purchasePaise: purchase,
      liquidBalancePaise: liquid,
      reservedSavingsPaise: reserved,
      remainingBudgetPaise: budget,
      daysRemaining: days,
    );
  }

  group('Purchase simulation', () {
    test('Small purchase fits recorded limits', () {
      final result = simulate();

      expect(result.risk, PurchaseRisk.withinLimits);

      expect(result.liquidAfterPaise, 990000);
      expect(result.budgetAfterPaise, 590000);
      expect(result.unreservedAfterPaise, 690000);
    });

    test('Daily allowance decreases correctly', () {
      final result = simulate(purchase: 200000);

      expect(result.dailyAllowanceBeforePaise, 30000);

      expect(result.dailyAllowanceAfterPaise, 20000);

      expect(result.dailyAllowanceReductionPaise, 10000);
    });

    test('Large purchase produces caution', () {
      final result = simulate(purchase: 200000);

      expect(result.risk, PurchaseRisk.caution);
    });

    test('Detects monthly budget overspending', () {
      final result = simulate(purchase: 650000);

      expect(result.risk, PurchaseRisk.budgetExceeded);

      expect(result.dailyAllowanceAfterPaise, 0);
    });

    test('Detects reserved savings shortfall', () {
      final result = simulate(purchase: 800000);

      expect(result.risk, PurchaseRisk.savingsAtRisk);

      expect(result.savingsShortfallAfterPaise, 100000);
    });

    test('Detects insufficient liquid funds', () {
      final result = simulate(purchase: 1100000);

      expect(result.risk, PurchaseRisk.insufficientFunds);
    });

    test('Handles missing monthly budget', () {
      final result = simulate(budget: null);

      expect(result.risk, PurchaseRisk.caution);

      expect(result.dailyAllowanceBeforePaise, isNull);

      expect(result.dailyAllowanceAfterPaise, isNull);
    });

    test('Handles existing savings shortfall', () {
      final result = simulate(
        liquid: 200000,
        reserved: 300000,
        purchase: 50000,
      );

      expect(result.savingsShortfallBeforePaise, 100000);

      expect(result.savingsShortfallAfterPaise, 150000);

      expect(result.additionalSavingsShortfallPaise, 50000);
    });

    test('Handles zero remaining days', () {
      final result = simulate(days: 0);

      expect(result.dailyAllowanceBeforePaise, 0);

      expect(result.dailyAllowanceAfterPaise, 0);
    });

    test('Exact budget limit is not exceeded', () {
      final result = simulate(purchase: 600000);

      expect(result.exceedsBudget, isFalse);
      expect(result.budgetAfterPaise, 0);
      expect(result.dailyAllowanceAfterPaise, 0);
    });
  });
}

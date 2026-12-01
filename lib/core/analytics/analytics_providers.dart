import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/transactions/transaction_providers.dart';
import 'analytics_calculator.dart';
import 'monthly_analytics.dart';

final analyticsClockProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();

  yield* Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});

final monthlyAnalyticsProvider = Provider<AsyncValue<MonthlyAnalytics>>((ref) {
  final transactions = ref.watch(transactionsProvider);
  final categories = ref.watch(allCategoriesProvider);

  final now = ref.watch(analyticsClockProvider).asData?.value ?? DateTime.now();

  return transactions.when(
    data: (transactionList) {
      return categories.when(
        data: (categoryList) {
          return AsyncData(
            AnalyticsCalculator.calculate(
              transactions: transactionList,
              categories: categoryList,
              now: now,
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
});

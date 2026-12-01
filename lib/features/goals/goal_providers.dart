import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/app_database.dart';
import '../../core/database/database_provider.dart';
import '../../core/database/tables.dart';
import '../accounts/account_providers.dart';
import 'goal_repository.dart';
import 'goal_summary.dart';

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  return GoalRepository(ref.watch(databaseProvider));
});

final goalsProvider = StreamProvider<List<GoalSummary>>((ref) {
  return ref.watch(goalRepositoryProvider).watchGoals();
});

final activeGoalsProvider = Provider<AsyncValue<List<GoalSummary>>>((ref) {
  return ref
      .watch(goalsProvider)
      .whenData(
        (goals) => goals
            .where((summary) => summary.goal.status == GoalStatus.active)
            .toList(),
      );
});

final completedGoalsProvider = Provider<AsyncValue<List<GoalSummary>>>((ref) {
  return ref
      .watch(goalsProvider)
      .whenData(
        (goals) => goals
            .where((summary) => summary.goal.status == GoalStatus.completed)
            .toList(),
      );
});

final totalReservedSavingsProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(goalsProvider)
      .whenData(
        (goals) => goals.fold<int>(0, (total, goal) => total + goal.savedPaise),
      );
});

final unreservedBalanceProvider = Provider<AsyncValue<int>>((ref) {
  final balance = ref.watch(availableBalanceProvider);

  final reserved = ref.watch(totalReservedSavingsProvider);

  return balance.when(
    data: (liquidBalance) => reserved.when(
      data: (savings) => AsyncData<int>(liquidBalance - savings),
      loading: () => const AsyncLoading<int>(),
      error: (error, stackTrace) => AsyncError<int>(error, stackTrace),
    ),
    loading: () => const AsyncLoading<int>(),
    error: (error, stackTrace) => AsyncError<int>(error, stackTrace),
  );
});

final goalContributionsProvider =
    StreamProvider.family<List<GoalContribution>, String>((ref, goalId) {
      return ref.watch(goalRepositoryProvider).watchContributions(goalId);
    });

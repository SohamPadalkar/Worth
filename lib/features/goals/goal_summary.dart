import 'dart:math' as math;

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';

class GoalSummary {
  const GoalSummary({
    required this.goal,
    required this.savedPaise,
    required this.contributionCount,
  });

  final SavingsGoal goal;
  final int savedPaise;
  final int contributionCount;

  int get targetPaise => goal.targetPaise;

  int get remainingPaise => math.max(0, targetPaise - savedPaise);

  double get progress => (savedPaise / targetPaise).clamp(0.0, 1.0).toDouble();

  double get percentage => savedPaise / targetPaise * 100;

  bool get isTargetReached => savedPaise >= targetPaise;

  bool get isCompleted => goal.status == GoalStatus.completed;

  bool get isArchived => goal.status == GoalStatus.archived;

  int? daysRemaining(DateTime now) {
    final deadline = goal.targetDate;

    if (deadline == null) return null;

    final today = DateTime.utc(now.year, now.month, now.day);

    final target = DateTime.utc(deadline.year, deadline.month, deadline.day);

    return target.difference(today).inDays;
  }

  bool isOverdue(DateTime now) {
    final days = daysRemaining(now);

    return days != null && days < 0 && !isTargetReached;
  }

  int? requiredDailySavingsPaise(DateTime now) {
    final days = daysRemaining(now);

    if (days == null) return null;

    if (remainingPaise == 0) return 0;

    final availableDays = math.max(1, days + 1);

    return (remainingPaise + availableDays - 1) ~/ availableDays;
  }

  int? requiredMonthlySavingsPaise(DateTime now) {
    final days = daysRemaining(now);

    if (days == null) return null;

    if (remainingPaise == 0) return 0;

    final availableDays = math.max(1, days + 1);

    return math.min(
      remainingPaise,
      (remainingPaise * 30 + availableDays - 1) ~/ availableDays,
    );
  }
}

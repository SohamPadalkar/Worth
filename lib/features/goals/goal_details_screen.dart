import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/tables.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import 'goal_card.dart';
import 'goal_contribution_sheet.dart';
import 'goal_editor_sheet.dart';
import 'goal_providers.dart';
import 'goal_summary.dart';

class GoalDetailsScreen extends ConsumerWidget {
  const GoalDetailsScreen({super.key, required this.goalId});

  final String goalId;

  Future<void> _manageSavings(
    BuildContext context,
    GoalSummary summary,
    GoalContributionType type,
  ) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) =>
          GoalContributionSheet(summary: summary, initialType: type),
    );
  }

  Future<void> _edit(BuildContext context, GoalSummary summary) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => GoalEditorSheet(goal: summary.goal),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    GoalSummary summary,
  ) async {
    if (summary.savedPaise != 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Withdraw all reserved savings first.')),
      );

      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete goal?'),
        content: const Text(
          'This permanently deletes the goal '
          'and its contribution history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref.read(goalRepositoryProvider).deleteGoal(summary.goal.id);

      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ArgumentError
                ? error.message.toString()
                : 'Unable to delete goal.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goals = ref.watch(goalsProvider);

    final contributions = ref.watch(goalContributionsProvider(goalId));

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Savings goal')),
      body: goals.when(
        data: (items) {
          GoalSummary? selected;

          for (final item in items) {
            if (item.goal.id == goalId) {
              selected = item;
              break;
            }
          }

          if (selected == null) {
            return const Center(child: Text('Goal not found.'));
          }

          final summary = selected;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              GoalCard(
                summary: summary,
                onTap: () => _edit(context, summary),
                onContribute: () => _manageSavings(
                  context,
                  summary,
                  GoalContributionType.deposit,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _edit(context, summary),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Edit goal'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: summary.savedPaise <= 0
                          ? null
                          : () => _manageSavings(
                              context,
                              summary,
                              GoalContributionType.withdrawal,
                            ),
                      icon: const Icon(Icons.arrow_upward_rounded),
                      label: const Text('Withdraw'),
                    ),
                  ),
                ],
              ),

              if (summary.goal.description != null) ...[
                const SizedBox(height: 24),

                GlassContainer(
                  child: Text(
                    summary.goal.description!,
                    style: AppTypography.body,
                  ),
                ),
              ],

              const SizedBox(height: 28),

              const Text('Contribution history', style: AppTypography.title),

              const SizedBox(height: 16),

              contributions.when(
                data: (items) {
                  if (items.isEmpty) {
                    return const GlassContainer(
                      child: Text(
                        'No contributions yet. '
                        'Start saving towards your goal.',
                      ),
                    );
                  }

                  return GlassContainer(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (int i = 0; i < items.length; i++) ...[
                          if (i > 0) const Divider(),

                          Builder(
                            builder: (context) {
                              final item = items[i];

                              final deposit =
                                  item.type == GoalContributionType.deposit;

                              final color = deposit
                                  ? AppColors.income
                                  : AppColors.expense;

                              return ListTile(
                                contentPadding: EdgeInsets.zero,

                                leading: CircleAvatar(
                                  backgroundColor: color.withValues(
                                    alpha: 0.12,
                                  ),
                                  child: Icon(
                                    deposit
                                        ? Icons.add_rounded
                                        : Icons.remove_rounded,
                                    color: color,
                                  ),
                                ),

                                title: Text(
                                  deposit ? 'Contribution' : 'Withdrawal',
                                  style: AppTypography.body,
                                ),

                                subtitle: Text(
                                  '${DateFormat("dd MMM yyyy").format(item.occurredAt)}'
                                  '${item.note == null ? "" : "\n${item.note}"}',
                                  style: AppTypography.caption,
                                ),

                                trailing: Text(
                                  '${deposit ? "+" : "-"}'
                                  '${CurrencyFormatter.format(item.amountPaise)}',
                                  style: AppTypography.amount.copyWith(
                                    color: color,
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  );
                },

                loading: () => const Center(child: CircularProgressIndicator()),

                error: (_, _) =>
                    const Text('Unable to load contribution history.'),
              ),

              const SizedBox(height: 28),

              TextButton.icon(
                onPressed: () => _delete(context, ref, summary),
                icon: Icon(Icons.delete_outline, color: colors.error),
                label: Text(
                  'Delete goal',
                  style: TextStyle(color: colors.error),
                ),
              ),

              const SizedBox(height: 24),
            ],
          );
        },

        loading: () => const Center(child: CircularProgressIndicator()),

        error: (_, _) => const Center(child: Text('Unable to load goal.')),
      ),
    );
  }
}

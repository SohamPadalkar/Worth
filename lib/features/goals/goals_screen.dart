import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import 'goal_card.dart';
import 'goal_contribution_sheet.dart';
import 'goal_details_screen.dart';
import 'goal_editor_sheet.dart';
import 'goal_providers.dart';
import 'goal_summary.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  Future<void> _createGoal(BuildContext context) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const GoalEditorSheet(),
    );
  }

  Future<void> _contribute(BuildContext context, GoalSummary summary) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => GoalContributionSheet(summary: summary),
    );
  }

  void _openDetails(BuildContext context, GoalSummary summary) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GoalDetailsScreen(goalId: summary.goal.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final goals = ref.watch(goalsProvider);

    final reserved = ref.watch(totalReservedSavingsProvider);

    final unreserved = ref.watch(unreservedBalanceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Savings goals'),
        actions: [
          IconButton(
            tooltip: 'Create goal',
            onPressed: () => _createGoal(context),
            icon: const Icon(Icons.add_rounded),
          ),
        ],
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Text(
              'Make your future happen.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            GlassContainer(
              radius: 32,
              glowColor: accent,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TOTAL RESERVED',
                    style: AppTypography.label.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 16),

                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      reserved.when(
                        data: CurrencyFormatter.format,
                        loading: () => '...',
                        error: (_, _) => 'Unavailable',
                      ),
                      style: AppTypography.balance.copyWith(color: accent),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Divider(),

                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Expanded(
                        child: _metric(
                          context,
                          'Active goals',
                          goals.when(
                            data: (items) =>
                                '${items.where((g) => !g.isCompleted).length}',
                            loading: () => '...',
                            error: (_, _) => 'Unavailable',
                          ),
                        ),
                      ),

                      const SizedBox(width: 16),

                      Expanded(
                        child: _metric(
                          context,
                          'Unreserved funds',
                          unreserved.when(
                            data: CurrencyFormatter.format,
                            loading: () => '...',
                            error: (_, _) => 'Unavailable',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if ((unreserved.asData?.value ?? 0) < 0) ...[
              const SizedBox(height: 16),

              GlassContainer(
                glowColor: AppColors.expense,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: AppColors.expense,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'Your reserved savings exceed '
                        'your liquid funds by '
                        '${CurrencyFormatter.format(unreserved.asData!.value.abs())}. Review your balances or '
                        'release some reserved savings.',
                        style: AppTypography.body,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 28),

            goals.when(
              data: (items) {
                final active = items.where((g) => !g.isCompleted).toList();

                final completed = items.where((g) => g.isCompleted).toList();

                if (items.isEmpty) {
                  return GlassContainer(
                    radius: 28,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        Icon(Icons.flag_outlined, size: 48, color: accent),

                        const SizedBox(height: 16),

                        const Text(
                          'Your future starts here',
                          style: AppTypography.title,
                          textAlign: TextAlign.center,
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'Create your first savings goal '
                          'and start putting money aside.',
                          textAlign: TextAlign.center,
                          style: AppTypography.body.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),

                        const SizedBox(height: 20),

                        FilledButton.icon(
                          onPressed: () => _createGoal(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Create goal'),
                        ),
                      ],
                    ),
                  );
                }

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (active.isNotEmpty) ...[
                      const Text('Active goals', style: AppTypography.title),

                      const SizedBox(height: 16),

                      for (final summary in active) ...[
                        _goalCard(context, summary),

                        const SizedBox(height: 16),
                      ],
                    ],

                    if (completed.isNotEmpty) ...[
                      const SizedBox(height: 12),

                      const Text('Completed goals', style: AppTypography.title),

                      const SizedBox(height: 16),

                      for (final summary in completed) ...[
                        _goalCard(context, summary),

                        const SizedBox(height: 16),
                      ],
                    ],

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _createGoal(context),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Create another goal'),
                      ),
                    ),
                  ],
                );
              },

              loading: () => const Center(child: CircularProgressIndicator()),

              error: (_, _) => const Text('Unable to load savings goals.'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _goalCard(BuildContext context, GoalSummary summary) {
    return GoalCard(
      summary: summary,
      onTap: () => _openDetails(context, summary),
      onContribute: () => _contribute(context, summary),
    );
  }

  Widget _metric(BuildContext context, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppTypography.title),
        ),
      ],
    );
  }
}

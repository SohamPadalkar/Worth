import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/analytics_providers.dart';
import '../../core/database/app_database.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';
import '../transactions/transaction_providers.dart';
import '../transactions/transaction_style.dart';
import 'budget_editor_sheet.dart';
import 'budget_plan_provider.dart';
import 'budget_progress_card.dart';
import 'budget_summary.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  Future<void> _openEditor(
    BuildContext context, {
    required DateTime period,
    Budget? budget,
    bool isCategoryBudget = false,
  }) async {
    HapticFeedback.selectionClick();

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => BudgetEditorSheet(
        year: period.year,
        month: period.month,
        budget: budget,
        isCategoryBudget: isCategoryBudget,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final plan = ref.watch(budgetPlanProvider);

    final categories = ref.watch(allCategoriesProvider);

    final now =
        ref.watch(analyticsClockProvider).asData?.value ?? DateTime.now();

    final categoryMap = <String, Category>{
      for (final category in categories.asData?.value ?? [])
        category.id: category,
    };

    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    return SafeArea(
      bottom: false,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Plan.',
                      style: AppTypography.heading.copyWith(
                        fontSize: 34,
                        letterSpacing: -2,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Give every rupee a purpose.',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  DateFormat('MMM yyyy').format(now),
                  style: AppTypography.caption.copyWith(color: accent),
                ),
              ),
            ],
          ),

          const SizedBox(height: 28),

          plan.when(
            data: (data) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _safeToSpendCard(context, data, accent, now),

                const SizedBox(height: 28),

                if (data.monthlyBudget != null)
                  BudgetProgressCard(
                    summary: data.monthlyBudget!,
                    title: 'Monthly budget',
                    icon: Icons.account_balance_wallet_outlined,
                    accent: accent,
                    isOverall: true,
                    onTap: () => _openEditor(
                      context,
                      period: now,
                      budget: data.monthlyBudget!.budget,
                    ),
                  )
                else
                  _emptyMonthlyBudget(context, now, accent),

                const SizedBox(height: 28),

                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Category budgets',
                        style: AppTypography.title,
                      ),
                    ),

                    IconButton(
                      onPressed: () => _openEditor(
                        context,
                        period: now,
                        isCategoryBudget: true,
                      ),
                      icon: Icon(Icons.add_rounded, color: accent),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                Text(
                  'Set spending limits for individual categories.',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 20),

                if (data.categoryBudgets.isEmpty)
                  GlassContainer(
                    radius: 24,
                    child: Column(
                      children: [
                        Icon(
                          Icons.category_outlined,
                          size: 40,
                          color: colors.onSurfaceVariant,
                        ),

                        const SizedBox(height: 12),

                        const Text(
                          'No category budgets yet',
                          style: AppTypography.subtitle,
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Start with the categories you '
                          'want to manage more carefully.',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

                for (final summary in data.categoryBudgets) ...[
                  BudgetProgressCard(
                    summary: summary,
                    title:
                        categoryMap[summary.budget.categoryId]?.name ??
                        'Unknown category',
                    icon: categoryIcon(
                      categoryMap[summary.budget.categoryId]?.icon ?? 'other',
                    ),
                    accent: Color(
                      categoryMap[summary.budget.categoryId]?.color ??
                          0xFF98989F,
                    ),
                    onTap: () => _openEditor(
                      context,
                      period: now,
                      budget: summary.budget,
                      isCategoryBudget: true,
                    ),
                  ),

                  const SizedBox(height: 12),
                ],

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () => _openEditor(
                      context,
                      period: now,
                      isCategoryBudget: true,
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add category budget'),
                  ),
                ),

                if (data.monthlyBudget != null) ...[
                  const SizedBox(height: 24),

                  _allocationCard(context, data, accent),
                ],
              ],
            ),

            loading: () => const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),

            error: (_, _) => const Center(
              child: Text('Unable to load your financial plan.'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _safeToSpendCard(
    BuildContext context,
    BudgetPlan plan,
    Color accent,
    DateTime period,
  ) {
    final colors = Theme.of(context).colorScheme;

    final safeAmount = plan.safeToSpendTodayPaise;

    final statusColor = safeAmount == 0 ? AppColors.expense : accent;

    return GlassContainer(
      radius: 32,
      glowColor: statusColor,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'SAFE TO SPEND TODAY',
                  style: AppTypography.label.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),

              Icon(Icons.shield_outlined, color: statusColor),
            ],
          ),

          const SizedBox(height: 20),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              safeAmount == null
                  ? 'Not set'
                  : CurrencyFormatter.format(safeAmount),
              style: AppTypography.balance.copyWith(color: statusColor),
            ),
          ),

          const SizedBox(height: 10),

          Text(
            safeAmount == null
                ? 'Set a monthly budget to unlock your '
                      'daily spending estimate.'
                : 'Estimated from your remaining budget '
                      'and liquid balance.',
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          if (safeAmount == null) ...[
            const SizedBox(height: 20),

            FilledButton(
              onPressed: () => _openEditor(context, period: period),
              child: const Text('Set monthly budget'),
            ),
          ] else ...[
            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    'Remaining budget',
                    CurrencyFormatter.format(
                      plan.monthlyBudget!.remainingPaise,
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: _metric(
                    context,
                    'Days remaining',
                    '${plan.daysRemaining}',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    'Liquid balance',
                    CurrencyFormatter.format(plan.liquidBalancePaise),
                  ),
                ),

                const SizedBox(width: 16),

                Expanded(
                  child: _metric(
                    context,
                    'Spendable funds',
                    CurrencyFormatter.format(plan.spendablePaise ?? 0),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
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

  Widget _emptyMonthlyBudget(
    BuildContext context,
    DateTime period,
    Color accent,
  ) {
    return GlassContainer(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.account_balance_wallet_outlined, color: accent, size: 32),

          const SizedBox(height: 16),

          const Text('Create your monthly budget', style: AppTypography.title),

          const SizedBox(height: 10),

          const Text(
            'Decide how much you want to spend this month. '
            'Worth will track your progress automatically.',
            style: AppTypography.body,
          ),

          const SizedBox(height: 16),

          OutlinedButton.icon(
            onPressed: () => _openEditor(context, period: period),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create budget'),
          ),
        ],
      ),
    );
  }

  Widget _allocationCard(BuildContext context, BudgetPlan plan, Color accent) {
    final remaining = plan.unallocatedBudgetPaise ?? 0;

    final overallocated = remaining < 0;

    final color = overallocated ? AppColors.expense : accent;

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Budget allocation', style: AppTypography.subtitle),

          const SizedBox(height: 20),

          _metric(
            context,
            'Allocated to categories',
            CurrencyFormatter.format(plan.allocatedCategoryBudgetPaise),
          ),

          const SizedBox(height: 16),

          Text(
            overallocated ? 'Overallocated by' : 'Unallocated budget',
            style: AppTypography.caption,
          ),

          const SizedBox(height: 8),

          Text(
            CurrencyFormatter.format(remaining.abs()),
            style: AppTypography.heading.copyWith(color: color),
          ),

          const SizedBox(height: 10),

          Text(
            overallocated
                ? 'Your category limits exceed your overall '
                      'monthly budget. Consider adjusting them.'
                : 'This is the portion of your monthly budget '
                      'not assigned to a specific category.',
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

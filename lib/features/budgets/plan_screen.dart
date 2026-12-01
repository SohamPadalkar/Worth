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
import '../goals/goals_overview_card.dart';

import '../simulator/purchase_simulator_card.dart';

import 'budget_editor_sheet.dart';
import 'budget_plan_provider.dart';
import 'budget_progress_card.dart';
import 'budget_summary.dart';

class PlanScreen extends ConsumerWidget {
  const PlanScreen({super.key});

  // --------------------------------------------------
  // BUDGET EDITOR
  // --------------------------------------------------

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
        year: budget?.year ?? period.year,
        month: budget?.month ?? period.month,
        budget: budget,
        isCategoryBudget: isCategoryBudget,
      ),
    );
  }

  // --------------------------------------------------
  // MAIN SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final plan = ref.watch(budgetPlanProvider);

    final categories = ref.watch(allCategoriesProvider);

    final now =
        ref.watch(analyticsClockProvider).asData?.value ?? DateTime.now();

    final categoryMap = <String, Category>{
      for (final category in categories.asData?.value ?? <Category>[])
        category.id: category,
    };

    return Stack(
      children: [
        // Ambient background glow.
        Positioned(
          top: -160,
          right: -120,
          child: IgnorePointer(
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    accent.withValues(alpha: dark ? 0.10 : 0.07),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // --------------------------------------------------
              // HEADER
              // --------------------------------------------------

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Plan.',
                          style: AppTypography.heading.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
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
                      border: Border.all(color: accent.withValues(alpha: 0.12)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 14,
                          color: accent,
                        ),

                        const SizedBox(width: 8),

                        Text(
                          DateFormat('MMM yyyy').format(now),
                          style: AppTypography.caption.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // --------------------------------------------------
              // FINANCIAL PLAN
              // --------------------------------------------------
              plan.when(
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Daily spending allowance.
                    _safeToSpendCard(context, data, accent, now),

                    // Reserved savings shortfall.
                    if (data.hasSavingsShortfall) ...[
                      const SizedBox(height: 16),

                      _savingsShortfallCard(context, data),
                    ],

                    const SizedBox(height: 28),

                    // --------------------------------------------------
                    // MONTHLY BUDGET
                    // --------------------------------------------------
                    const Text('Monthly budget', style: AppTypography.title),

                    const SizedBox(height: 16),

                    if (data.monthlyBudget != null)
                      BudgetProgressCard(
                        summary: data.monthlyBudget!,
                        title: 'Overall budget',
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
                      _emptyMonthlyBudget(context, accent, now),

                    const SizedBox(height: 28),

                    // --------------------------------------------------
                    // CATEGORY BUDGETS
                    // --------------------------------------------------
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Category budgets',
                            style: AppTypography.title,
                          ),
                        ),

                        IconButton(
                          tooltip: 'Add category budget',
                          onPressed: () => _openEditor(
                            context,
                            period: now,
                            isCategoryBudget: true,
                          ),
                          icon: Icon(
                            Icons.add_circle_outline_rounded,
                            color: accent,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    if (data.categoryBudgets.isEmpty)
                      _emptyCategoryBudgets(context, accent, now)
                    else ...[
                      for (final summary in data.categoryBudgets) ...[
                        Builder(
                          builder: (context) {
                            final category =
                                categoryMap[summary.budget.categoryId];

                            return BudgetProgressCard(
                              summary: summary,
                              title: category?.name ?? 'Unknown category',
                              icon: categoryIcon(category?.icon ?? 'other'),
                              accent: category == null
                                  ? accent
                                  : Color(category.color),
                              onTap: () => _openEditor(
                                context,
                                period: now,
                                budget: summary.budget,
                                isCategoryBudget: true,
                              ),
                            );
                          },
                        ),

                        const SizedBox(height: 14),
                      ],

                      SizedBox(
                        width: double.infinity,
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
                    ],

                    // --------------------------------------------------
                    // BUDGET ALLOCATION
                    // --------------------------------------------------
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

                error: (_, _) => GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 32,
                        color: colors.error,
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Unable to load your financial plan.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body,
                      ),

                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: () {
                          ref.invalidate(budgetPlanProvider);
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),

              // --------------------------------------------------
              // SAVINGS GOALS
              // --------------------------------------------------
              const SizedBox(height: 28),

              const Text('Your future', style: AppTypography.title),

              const SizedBox(height: 16),

              const GoalsOverviewCard(),

              const SizedBox(height: 28),

              const Text('Smart decisions', style: AppTypography.title),

              const SizedBox(height: 16),

              const PurchaseSimulatorCard(),

              const SizedBox(height: 32),

              // --------------------------------------------------
              // FOOTER
              // --------------------------------------------------
              Center(
                child: Column(
                  children: [
                    Text(
                      'worth.',
                      style: AppTypography.title.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.18),
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Small decisions. Bigger futures.',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // SAFE-TO-SPEND HERO CARD
  // --------------------------------------------------

  Widget _safeToSpendCard(
    BuildContext context,
    BudgetPlan plan,
    Color accent,
    DateTime now,
  ) {
    final colors = Theme.of(context).colorScheme;

    final amount = plan.safeToSpendTodayPaise;

    final hasBudget = plan.monthlyBudget != null;

    final amountColor = amount == null
        ? colors.onSurfaceVariant
        : amount == 0
        ? AppColors.expense
        : accent;

    return GlassContainer(
      radius: 32,
      glowColor: accent,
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

              Icon(Icons.shield_outlined, color: accent, size: 22),
            ],
          ),

          const SizedBox(height: 18),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount == null ? 'Not set' : CurrencyFormatter.format(amount),
              style: AppTypography.balance.copyWith(color: amountColor),
            ),
          ),

          const SizedBox(height: 12),

          Text(
            !hasBudget
                ? 'Set a monthly budget to calculate '
                      'your daily spending allowance.'
                : amount == 0
                ? 'No unreserved funds or budget '
                      'remaining for discretionary spending.'
                : 'Your estimated daily spending allowance '
                      'after accounting for your budget '
                      'and reserved savings.',
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          if (!hasBudget) ...[
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => _openEditor(context, period: now),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Set monthly budget'),
              ),
            ),
          ],

          const SizedBox(height: 24),

          Divider(color: colors.onSurface.withValues(alpha: 0.08)),

          const SizedBox(height: 18),

          // Remaining budget and days.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _metric(
                  context,
                  label: 'Budget remaining',
                  value: hasBudget
                      ? CurrencyFormatter.format(
                          plan.monthlyBudget!.remainingPaise,
                        )
                      : 'Not set',
                  color: hasBudget && plan.monthlyBudget!.remainingPaise < 0
                      ? AppColors.expense
                      : colors.onSurface,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  label: 'Days remaining',
                  value: '${plan.daysRemaining} days',
                  color: colors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Liquid balance and reserved savings.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _metric(
                  context,
                  label: 'Liquid balance',
                  value: CurrencyFormatter.format(plan.liquidBalancePaise),
                  color: plan.liquidBalancePaise < 0
                      ? AppColors.expense
                      : colors.onSurface,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  label: 'Reserved savings',
                  value: CurrencyFormatter.format(plan.reservedSavingsPaise),
                  color: darkSavingsColor(context),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Unreserved and spendable funds.
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _metric(
                  context,
                  label: 'Unreserved funds',
                  value: CurrencyFormatter.format(plan.unreservedBalancePaise),
                  color: plan.hasSavingsShortfall ? AppColors.expense : accent,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  label: 'Spendable this month',
                  value: plan.spendablePaise == null
                      ? 'Not set'
                      : CurrencyFormatter.format(plan.spendablePaise!),
                  color: accent,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colors.onSurface.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    'This is an estimate based on your '
                    'recorded balances, budget and savings. '
                    'Upcoming bills and unrecorded expenses '
                    'are not included.',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color darkSavingsColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? AppColors.lavender
        : const Color(0xFF6750A4);
  }

  // --------------------------------------------------
  // SAVINGS SHORTFALL WARNING
  // --------------------------------------------------

  Widget _savingsShortfallCard(BuildContext context, BudgetPlan plan) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 20,
      glowColor: AppColors.expense,
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.expense.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AppColors.expense,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Liquid funds shortfall',
                  style: AppTypography.subtitle.copyWith(
                    color: AppColors.expense,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Your liquid balance is '
                  '${CurrencyFormatter.format(plan.savingsShortfallPaise)} below your reserved savings. '
                  'Review your account balances or '
                  'release some reserved funds.',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY MONTHLY BUDGET
  // --------------------------------------------------

  Widget _emptyMonthlyBudget(BuildContext context, Color accent, DateTime now) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: accent,
              size: 32,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Take control of your spending',
            textAlign: TextAlign.center,
            style: AppTypography.title,
          ),

          const SizedBox(height: 10),

          Text(
            'Set an overall spending limit for '
            '${DateFormat('MMMM').format(now)} '
            'and let Worth help you stay on track.',
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _openEditor(context, period: now),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Create monthly budget'),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY CATEGORY BUDGETS
  // --------------------------------------------------

  Widget _emptyCategoryBudgets(
    BuildContext context,
    Color accent,
    DateTime now,
  ) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.category_outlined, color: accent),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Plan your categories',
                      style: AppTypography.subtitle,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Create individual spending limits '
                      'for food, transport, shopping '
                      'and other categories.',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () =>
                  _openEditor(context, period: now, isCategoryBudget: true),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add category budget'),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // BUDGET ALLOCATION CARD
  // --------------------------------------------------

  Widget _allocationCard(BuildContext context, BudgetPlan plan, Color accent) {
    final colors = Theme.of(context).colorScheme;

    final monthlyLimit = plan.monthlyBudget!.limitPaise;

    final allocated = plan.allocatedCategoryBudgetPaise;

    final unallocated = plan.unallocatedBudgetPaise ?? 0;

    final isOverallocated = unallocated < 0;

    final progress = (allocated / monthlyLimit).clamp(0.0, 1.0).toDouble();

    final statusColor = isOverallocated ? AppColors.expense : accent;

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text('Budget allocation', style: AppTypography.subtitle),
              ),

              Icon(Icons.donut_large_rounded, color: statusColor, size: 22),
            ],
          ),

          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _metric(
                  context,
                  label: 'Allocated',
                  value: CurrencyFormatter.format(allocated),
                  color: colors.onSurface,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  label: isOverallocated ? 'Overallocated' : 'Unallocated',
                  value: CurrencyFormatter.format(unallocated.abs()),
                  color: statusColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colors.onSurface.withValues(alpha: 0.07),
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: Text(
                  '${(allocated / monthlyLimit * 100).toStringAsFixed(1)}% allocated',
                  style: AppTypography.caption.copyWith(color: statusColor),
                ),
              ),

              Text(
                CurrencyFormatter.format(monthlyLimit),
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Text(
            isOverallocated
                ? 'Your category budgets exceed your '
                      'overall monthly budget. Consider '
                      'adjusting your allocations.'
                : unallocated == 0
                ? 'Your entire monthly budget has '
                      'been allocated to categories.'
                : 'You still have room to allocate '
                      'more of your monthly budget '
                      'to individual categories.',
            style: AppTypography.caption.copyWith(
              color: isOverallocated
                  ? AppColors.expense
                  : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REUSABLE METRIC
  // --------------------------------------------------

  Widget _metric(
    BuildContext context, {
    required String label,
    required String value,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 8),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppTypography.title.copyWith(color: color)),
        ),
      ],
    );
  }
}

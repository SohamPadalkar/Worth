import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/money_parser.dart';
import '../../shared/widgets/glass_container.dart';

import '../budgets/budget_plan_provider.dart';
import '../budgets/budget_summary.dart';

import 'purchase_risk_style.dart';
import 'purchase_simulation.dart';

class PurchaseSimulatorScreen extends ConsumerStatefulWidget {
  const PurchaseSimulatorScreen({super.key});

  @override
  ConsumerState<PurchaseSimulatorScreen> createState() =>
      _PurchaseSimulatorScreenState();
}

class _PurchaseSimulatorScreenState
    extends ConsumerState<PurchaseSimulatorScreen> {
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();

    super.dispose();
  }

  void _reset() {
    HapticFeedback.selectionClick();

    setState(() {
      _nameController.clear();
      _amountController.clear();
    });
  }

  String _money(int? amount) {
    return amount == null ? 'Not set' : CurrencyFormatter.format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final plan = ref.watch(budgetPlanProvider);

    final amount = MoneyParser.parsePaise(_amountController.text);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Purchase simulator'),
        actions: [
          IconButton(
            tooltip: 'Reset simulation',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),

      body: Stack(
        children: [
          Positioned(
            top: -140,
            right: -120,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: 0.10),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SafeArea(
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                const Text(
                  'Think before you spend.',
                  style: AppTypography.heading,
                ),

                const SizedBox(height: 10),

                Text(
                  'Understand the financial impact '
                  'of a purchase before making it.',
                  style: AppTypography.body.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                _inputCard(context, accent),

                const SizedBox(height: 24),

                plan.when(
                  data: (data) {
                    if (amount == null || amount <= 0) {
                      return _emptyState(context, data, accent);
                    }

                    final simulation = PurchaseSimulation.fromPlan(
                      purchasePaise: amount,
                      plan: data,
                    );

                    return Column(
                      children: [
                        _riskCard(context, simulation),

                        const SizedBox(height: 20),

                        _allowanceCard(context, simulation, accent),

                        const SizedBox(height: 20),

                        _impactCard(context, simulation, accent),

                        const SizedBox(height: 20),

                        _perspectiveCard(context, simulation, accent),

                        const SizedBox(height: 24),

                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _reset,
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Simulate another purchase'),
                          ),
                        ),
                      ],
                    );
                  },

                  loading: () =>
                      const Center(child: CircularProgressIndicator()),

                  error: (_, _) => GlassContainer(
                    child: Column(
                      children: [
                        const Text(
                          'Unable to load your '
                          'financial position.',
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

                const SizedBox(height: 24),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lock_outline_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),

                    const SizedBox(width: 10),

                    Expanded(
                      child: Text(
                        'This is only a simulation. '
                        'No transactions are created '
                        'and no money is moved. '
                        'Upcoming bills and unrecorded '
                        'expenses are not included.',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // PURCHASE INPUT
  // --------------------------------------------------

  Widget _inputCard(BuildContext context, Color accent) {
    final colors = Theme.of(context).colorScheme;

    final parsed = MoneyParser.parsePaise(_amountController.text);

    final invalid =
        _amountController.text.isNotEmpty && (parsed == null || parsed <= 0);

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _nameController,
            maxLength: 100,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'What are you planning to buy?',
              hintText: 'e.g. New headphones',
              border: OutlineInputBorder(),
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'PURCHASE AMOUNT',
            style: AppTypography.label.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 12),

          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            style: AppTypography.balance.copyWith(fontSize: 36, color: accent),
            decoration: InputDecoration(
              prefixText: '\u20B9 ',
              hintText: '0.00',
              border: const OutlineInputBorder(),
              errorText: invalid ? 'Enter a valid positive amount.' : null,
            ),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final amount in [500, 1000, 2500, 5000])
                ActionChip(
                  label: Text(CurrencyFormatter.wholeRupees(amount * 100)),
                  onPressed: () {
                    HapticFeedback.selectionClick();

                    setState(() {
                      _amountController.text = '$amount';
                    });
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // EMPTY STATE
  // --------------------------------------------------

  Widget _emptyState(BuildContext context, BudgetPlan plan, Color accent) {
    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(Icons.calculate_outlined, size: 48, color: accent),

          const SizedBox(height: 16),

          const Text(
            'Every purchase has an impact.',
            style: AppTypography.title,
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          Text(
            'Enter a purchase amount to see how it '
            'would affect your budget, savings and '
            'daily spending allowance.',
            textAlign: TextAlign.center,
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 24),

          const Divider(),

          const SizedBox(height: 16),

          _valueRow(context, 'Liquid balance', _money(plan.liquidBalancePaise)),

          const SizedBox(height: 16),

          _valueRow(
            context,
            'Reserved savings',
            _money(plan.reservedSavingsPaise),
          ),

          const SizedBox(height: 16),

          _valueRow(
            context,
            'Remaining budget',
            _money(plan.monthlyBudget?.remainingPaise),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // RISK CARD
  // --------------------------------------------------

  Widget _riskCard(BuildContext context, PurchaseSimulation simulation) {
    final colors = Theme.of(context).colorScheme;

    final risk = simulation.risk;

    final accent = risk.accent(context);

    final name = _nameController.text.trim();

    return GlassContainer(
      radius: 24,
      glowColor: accent,
      padding: const EdgeInsets.all(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(risk.icon, color: accent, size: 26),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  risk.title,
                  style: AppTypography.subtitle.copyWith(color: accent),
                ),

                if (name.isNotEmpty) ...[
                  const SizedBox(height: 6),

                  Text(
                    '$name \u00B7 '
                    '${_money(simulation.purchasePaise)}',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                Text(
                  risk.description(simulation),
                  style: AppTypography.body.copyWith(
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
  // DAILY ALLOWANCE COMPARISON
  // --------------------------------------------------

  Widget _allowanceCard(
    BuildContext context,
    PurchaseSimulation simulation,
    Color accent,
  ) {
    final colors = Theme.of(context).colorScheme;

    final before = simulation.dailyAllowanceBeforePaise;

    final after = simulation.dailyAllowanceAfterPaise;

    final reduction = simulation.dailyAllowanceReductionPaise;

    final percentage = simulation.dailyAllowanceReductionPercentage;

    final afterColor = simulation.risk.accent(context);

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Daily spending allowance', style: AppTypography.title),

          const SizedBox(height: 20),

          if (before == null || after == null)
            Text(
              'Set a monthly budget in Plan to '
              'calculate your daily spending impact.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _metric(
                    context,
                    'Before purchase',
                    _money(before),
                    colors.onSurface,
                  ),
                ),

                const SizedBox(width: 12),

                Icon(
                  Icons.arrow_forward_rounded,
                  color: colors.onSurfaceVariant,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: _metric(
                    context,
                    'After purchase',
                    _money(after),
                    afterColor,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            _comparisonBar(
              context,
              label: 'Before',
              progress: before > 0 ? 1.0 : 0.0,
              color: accent,
            ),

            const SizedBox(height: 16),

            _comparisonBar(
              context,
              label: 'After',
              progress: before <= 0
                  ? 0.0
                  : (after / before).clamp(0.0, 1.0).toDouble(),
              color: afterColor,
            ),

            const SizedBox(height: 20),

            const Divider(),

            const SizedBox(height: 12),

            Text(
              reduction == null || reduction == 0
                  ? 'Your daily allowance remains unchanged.'
                  : '${_money(reduction)} less available '
                        'per day'
                        '${percentage == null ? "" : " (${percentage.toStringAsFixed(1)}% reduction)"}',
              style: AppTypography.body.copyWith(color: afterColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _comparisonBar(
    BuildContext context, {
    required String label,
    required double progress,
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

        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 12,
            backgroundColor: colors.onSurface.withValues(alpha: 0.07),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // FINANCIAL IMPACT
  // --------------------------------------------------

  Widget _impactCard(
    BuildContext context,
    PurchaseSimulation simulation,
    Color accent,
  ) {
    final colors = Theme.of(context).colorScheme;

    final consumed = simulation.remainingBudgetConsumedPercentage;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Purchase impact', style: AppTypography.title),

          const SizedBox(height: 24),

          _valueRow(
            context,
            'Purchase amount',
            _money(simulation.purchasePaise),
          ),

          const SizedBox(height: 18),

          _valueRow(
            context,
            'Liquid balance after',
            _money(simulation.liquidAfterPaise),
            color: simulation.liquidAfterPaise < 0 ? colors.error : null,
          ),

          const SizedBox(height: 18),

          _valueRow(
            context,
            'Remaining budget after',
            _money(simulation.budgetAfterPaise),
            color: simulation.exceedsBudget ? colors.error : null,
          ),

          const SizedBox(height: 18),

          _valueRow(
            context,
            'Reserved savings',
            _money(simulation.reservedSavingsPaise),
            color: Theme.of(context).brightness == Brightness.dark
                ? AppColors.lavender
                : const Color(0xFF6750A4),
          ),

          const SizedBox(height: 18),

          _valueRow(
            context,
            'Unreserved funds after',
            _money(simulation.unreservedAfterPaise),
            color: simulation.threatensSavings ? colors.error : accent,
          ),

          if (simulation.threatensSavings) ...[
            const SizedBox(height: 18),

            _valueRow(
              context,
              'Savings shortfall after',
              _money(simulation.savingsShortfallAfterPaise),
              color: colors.error,
            ),
          ],

          if (consumed != null) ...[
            const SizedBox(height: 24),

            const Divider(),

            const SizedBox(height: 18),

            Text(
              'REMAINING BUDGET CONSUMED',
              style: AppTypography.label.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              '${consumed.toStringAsFixed(1)}%',
              style: AppTypography.heading.copyWith(
                color: simulation.risk.accent(context),
              ),
            ),

            const SizedBox(height: 12),

            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: (consumed / 100).clamp(0.0, 1.0).toDouble(),
                minHeight: 8,
                backgroundColor: colors.onSurface.withValues(alpha: 0.07),
                valueColor: AlwaysStoppedAnimation(
                  simulation.risk.accent(context),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // SPENDING PERSPECTIVE
  // --------------------------------------------------

  Widget _perspectiveCard(
    BuildContext context,
    PurchaseSimulation simulation,
    Color accent,
  ) {
    final colors = Theme.of(context).colorScheme;

    final days = simulation.equivalentSpendingDays;

    final percentage = simulation.liquidBalanceConsumedPercentage;

    return GlassContainer(
      radius: 24,
      glowColor: accent,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: accent),

              const SizedBox(width: 10),

              const Expanded(
                child: Text(
                  'Put it into perspective',
                  style: AppTypography.subtitle,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          if (days != null) ...[
            Text(
              '${days.toStringAsFixed(1)} days',
              style: AppTypography.heading.copyWith(color: accent),
            ),

            const SizedBox(height: 8),

            Text(
              'This purchase is equivalent to '
              '${days.toStringAsFixed(1)} days of '
              'your current daily spending allowance.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),
          ],

          if (percentage != null)
            Text(
              'It represents '
              '${percentage.toStringAsFixed(1)}% '
              'of your current liquid balance.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

          if (days == null && percentage == null)
            Text(
              'Add funds or set a monthly budget '
              'to get more context for this purchase.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------------
  // REUSABLE WIDGETS
  // --------------------------------------------------

  Widget _valueRow(
    BuildContext context,
    String label,
    String value, {
    Color? color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: AppTypography.amount.copyWith(
                color: color ?? colors.onSurface,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),

        const SizedBox(height: 10),

        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(value, style: AppTypography.title.copyWith(color: color)),
        ),
      ],
    );
  }
}

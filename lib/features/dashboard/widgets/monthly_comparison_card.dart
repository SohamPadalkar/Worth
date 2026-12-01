import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/analytics/monthly_analytics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/glass_container.dart';

class MonthlyComparisonCard extends StatelessWidget {
  const MonthlyComparisonCard({super.key, required this.analytics});

  final MonthlyAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final current = analytics.expensePaise;
    final previous = analytics.previousMonthToDateExpensePaise;
    final change = analytics.spendingChangePercentage;

    final maximum = math.max(1, math.max(current, previous));

    final previousMonth = DateTime(
      analytics.month.year,
      analytics.month.month - 1,
    );

    final currentMonthLabel = DateFormat('MMMM').format(analytics.month);

    final previousMonthLabel = DateFormat('MMMM').format(previousMonth);

    final previousDays = DateTime(
      analytics.month.year,
      analytics.month.month,
      0,
    ).day;

    final previousEndDay = math.min(previousDays, analytics.elapsedDays);

    final accent = Theme.of(context).brightness == Brightness.dark
        ? AppColors.mint
        : AppColors.forest;

    final changeColor = change == null || change == 0
        ? colors.onSurfaceVariant
        : change > 0
        ? AppColors.expense
        : accent;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Monthly comparison', style: AppTypography.subtitle),

          const SizedBox(height: 8),

          Text(
            'Spending over comparable calendar days.',
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 24),

          _spendingBar(
            context,
            label:
                '1-${analytics.elapsedDays} '
                '$currentMonthLabel',
            amount: current,
            fraction: current / maximum,
            color: accent,
          ),

          const SizedBox(height: 20),

          _spendingBar(
            context,
            label:
                '1-$previousEndDay '
                '$previousMonthLabel',
            amount: previous,
            fraction: previous / maximum,
            color: colors.onSurfaceVariant,
          ),

          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),

          Row(
            children: [
              Icon(
                change == null || change == 0
                    ? Icons.info_outline
                    : change > 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: changeColor,
                size: 26,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  _comparisonMessage(change),
                  style: AppTypography.body.copyWith(color: changeColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _comparisonMessage(double? change) {
    if (change == null) {
      return 'No recorded expenses in the comparable '
          'period last month.';
    }

    if (change == 0) {
      return 'Your recorded spending is unchanged.';
    }

    final percentage = change.abs().toStringAsFixed(1);

    return change > 0
        ? '$percentage% more spent than the same '
              'period last month.'
        : '$percentage% less spent than the same '
              'period last month.';
  }

  Widget _spendingBar(
    BuildContext context, {
    required String label,
    required int amount,
    required double fraction,
    required Color color,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            Text(CurrencyFormatter.format(amount), style: AppTypography.amount),
          ],
        ),

        const SizedBox(height: 10),

        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0).toDouble(),
            minHeight: 12,
            backgroundColor: colors.onSurface.withValues(alpha: 0.06),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

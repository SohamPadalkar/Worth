import 'package:material_ui/material_ui.dart';

import '../../core/analytics/monthly_analytics.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

class FinancialSnapshotCard extends StatelessWidget {
  const FinancialSnapshotCard({super.key, required this.analytics});

  final MonthlyAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final expenseColor = dark ? AppColors.expense : colors.error;

    final net = analytics.netCashFlowPaise;

    final netColor = net < 0
        ? expenseColor
        : net == 0
        ? colors.onSurface
        : accent;

    final savingsRate = analytics.savingsRate;

    return GlassContainer(
      radius: 32,
      glowColor: netColor,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'MONTHLY CASH FLOW',
            style: AppTypography.label.copyWith(color: colors.onSurfaceVariant),
          ),

          const SizedBox(height: 16),

          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(net.abs()),
              style: AppTypography.balance.copyWith(color: netColor),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            net > 0
                ? 'Recorded cash flow surplus'
                : net < 0
                ? 'Recorded cash flow deficit'
                : 'Balanced cash flow',
            style: AppTypography.body.copyWith(color: netColor),
          ),

          const SizedBox(height: 24),

          const Divider(),

          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: _metric(
                  context,
                  'Income',
                  CurrencyFormatter.format(analytics.incomePaise),
                  accent,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  'Expenses',
                  CurrencyFormatter.format(analytics.expensePaise),
                  expenseColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _metric(
                  context,
                  'Daily average expense',
                  CurrencyFormatter.format(analytics.averageDailyExpensePaise),
                  colors.onSurface,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  'Surplus rate',
                  savingsRate == null
                      ? 'Unavailable'
                      : '${savingsRate.toStringAsFixed(1)}%',
                  netColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          _cashFlowBar(context, accent, expenseColor),

          const SizedBox(height: 12),

          Text(
            'Based on recorded income and expenses. '
            'Transfers and savings reservations '
            'are excluded.',
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cashFlowBar(
    BuildContext context,
    Color incomeColor,
    Color expenseColor,
  ) {
    final total = analytics.incomePaise + analytics.expensePaise;

    if (total <= 0) {
      return Container(
        height: 10,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurface
              .withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    final incomeFlex = (analytics.incomePaise / total * 1000)
        .round()
        .clamp(1, 1000)
        .toInt();

    final expenseFlex = (analytics.expensePaise / total * 1000)
        .round()
        .clamp(1, 1000)
        .toInt();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        height: 10,
        child: Row(
          children: [
            if (analytics.incomePaise > 0)
              Expanded(
                flex: incomeFlex,
                child: Container(color: incomeColor),
              ),

            if (analytics.expensePaise > 0)
              Expanded(
                flex: expenseFlex,
                child: Container(color: expenseColor),
              ),
          ],
        ),
      ),
    );
  }

  Widget _metric(
    BuildContext context,
    String label,
    String value,
    Color color,
  ) {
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
          child: Text(value, style: AppTypography.title.copyWith(color: color)),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../core/analytics/monthly_analytics.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../transactions/transaction_style.dart';

class CategoryBreakdownCard extends StatelessWidget {
  const CategoryBreakdownCard({super.key, required this.analytics});

  final MonthlyAnalytics analytics;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final categories = analytics.categorySpending;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Where your money goes', style: AppTypography.subtitle),

          const SizedBox(height: 8),

          Text(
            'Your spending by category this month.',
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),

          const SizedBox(height: 24),

          if (categories.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Column(
                  children: [
                    Icon(
                      Icons.donut_large_rounded,
                      size: 44,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(height: 12),
                    const Text('No expenses this month'),
                  ],
                ),
              ),
            )
          else ...[
            // Proportional spending bar
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: SizedBox(
                height: 14,
                child: Row(
                  children: [
                    for (final category in categories)
                      Expanded(
                        flex: category.amountPaise,
                        child: Container(color: Color(category.color)),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Category rows
            for (final category in categories)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _categoryRow(context, category),
              ),
          ],
        ],
      ),
    );
  }

  Widget _categoryRow(BuildContext context, CategorySpending category) {
    final color = Color(category.color);
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(categoryIcon(category.icon), color: color, size: 21),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(category.name, style: AppTypography.body),
              const SizedBox(height: 4),
              Text(
                '${category.transactionCount} '
                '${category.transactionCount == 1 ? "transaction" : "transactions"}',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(category.amountPaise),
                style: AppTypography.amount,
                textAlign: TextAlign.right,
              ),
              const SizedBox(height: 4),
              Text(
                '${category.percentage.toStringAsFixed(1)}%',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import 'budget_pace.dart';

class BudgetPaceIndicator extends StatelessWidget {
  const BudgetPaceIndicator({super.key, required this.pace});

  final BudgetPace pace;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final color = pace.isAheadOfPace ? AppColors.expense : accent;

    final String title;
    final String description;

    if (pace.isOverBudget) {
      title = 'Monthly budget exceeded';

      description =
          '${CurrencyFormatter.format(pace.spentPaise - pace.budgetPaise)} over your monthly limit.';
    } else if (pace.isOnPace) {
      title = 'Exactly on pace';

      description = 'Your spending matches your daily budget target.';
    } else if (pace.isAheadOfPace) {
      title = 'Spending ahead of pace';

      description =
          '${CurrencyFormatter.format(pace.deviationPaise.abs())} above your ideal spending target today.';
    } else {
      title = 'Spending below ideal pace';

      description =
          '${CurrencyFormatter.format(pace.deviationPaise.abs())} below your ideal spending target today.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            pace.isOnPace
                ? Icons.check_circle_outline
                : pace.isAheadOfPace
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: color,
            size: 26,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTypography.subtitle.copyWith(color: color),
                ),

                const SizedBox(height: 6),

                Text(
                  description,
                  style: AppTypography.caption.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

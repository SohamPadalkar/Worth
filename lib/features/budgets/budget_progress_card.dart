import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';
import 'budget_summary.dart';

class BudgetProgressCard extends StatelessWidget {
  const BudgetProgressCard({
    super.key,
    required this.summary,
    required this.title,
    required this.icon,
    required this.accent,
    required this.onTap,
    this.isOverall = false,
  });

  final BudgetSummary summary;
  final String title;
  final IconData icon;
  final Color accent;
  final VoidCallback onTap;
  final bool isOverall;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final statusColor = summary.isOverBudget
        ? AppColors.expense
        : summary.isNearLimit
        ? AppColors.warning
        : accent;

    final remaining = summary.remainingPaise;

    return GestureDetector(
      onTap: onTap,
      child: GlassContainer(
        radius: isOverall ? 28 : 22,
        padding: EdgeInsets.all(isOverall ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: accent, size: 22),
                ),

                const SizedBox(width: 12),

                Expanded(child: Text(title, style: AppTypography.subtitle)),

                Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),

            const SizedBox(height: 20),

            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    CurrencyFormatter.format(summary.spentPaise),
                    style: isOverall
                        ? AppTypography.heading
                        : AppTypography.title,
                  ),

                  const SizedBox(width: 6),

                  Text(
                    '/ ${CurrencyFormatter.format(summary.limitPaise)}',
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: summary.progress,
                minHeight: isOverall ? 12 : 7,
                backgroundColor: colors.onSurface.withValues(alpha: 0.07),
                valueColor: AlwaysStoppedAnimation<Color>(statusColor),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Text(
                  '${summary.usagePercentage.toStringAsFixed(1)}%'
                  ' used',
                  style: AppTypography.caption.copyWith(color: statusColor),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    remaining < 0
                        ? '${CurrencyFormatter.format(remaining.abs())} over budget'
                        : '${CurrencyFormatter.format(remaining)} remaining',
                    textAlign: TextAlign.right,
                    style: AppTypography.caption.copyWith(
                      color: summary.isOverBudget
                          ? statusColor
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import 'goal_style.dart';
import 'goal_summary.dart';

class GoalCard extends StatelessWidget {
  const GoalCard({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onContribute,
  });

  final GoalSummary summary;
  final VoidCallback onTap;
  final VoidCallback onContribute;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final goal = summary.goal;

    final accent = Color(goal.color);

    final style = GoalStyle.fromId(goal.icon);

    final now = DateTime.now();

    final monthlySavings = summary.requiredMonthlySavingsPaise(now);

    final overdue = summary.isOverdue(now);

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      glowColor: accent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(style.icon, color: accent, size: 24),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        style: AppTypography.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 4),

                      Text(
                        summary.isTargetReached
                            ? 'Target reached'
                            : goal.targetDate == null
                            ? 'No deadline'
                            : DateFormat('dd MMM yyyy')
                                  .format(goal.targetDate!),
                        style: AppTypography.caption.copyWith(
                          color: overdue
                              ? AppColors.expense
                              : colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Center(
            child: SizedBox(
              width: 140,
              height: 140,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox.expand(
                    child: CircularProgressIndicator(
                      value: summary.progress,
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      backgroundColor: colors.onSurface.withValues(alpha: 0.07),
                      valueColor: AlwaysStoppedAnimation(accent),
                    ),
                  ),

                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${summary.percentage.toStringAsFixed(1)}%',
                        style: AppTypography.heading.copyWith(color: accent),
                      ),

                      const SizedBox(height: 4),

                      Text(
                        summary.isTargetReached
                            ? 'Completed'
                            : 'Completed so far',
                        style: AppTypography.caption.copyWith(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: _metric(context, 'Saved', summary.savedPaise, accent),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: _metric(
                  context,
                  'Target',
                  summary.targetPaise,
                  colors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Divider(),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _metric(
                  context,
                  'Remaining',
                  summary.remainingPaise,
                  colors.onSurface,
                ),
              ),

              if (monthlySavings != null &&
                  !overdue &&
                  !summary.isTargetReached)
                Expanded(
                  child: _metric(
                    context,
                    'Monthly target',
                    monthlySavings,
                    accent,
                  ),
                ),
            ],
          ),

          if (overdue) ...[
            const SizedBox(height: 16),

            Text(
              'Your deadline has passed. '
              'You can adjust the target date.',
              style: AppTypography.caption.copyWith(color: AppColors.expense),
            ),
          ],

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onContribute,
              icon: Icon(
                summary.isTargetReached
                    ? Icons.check_circle_outline
                    : Icons.add_rounded,
                size: 20,
              ),
              label: Text(
                summary.isTargetReached ? 'Manage savings' : 'Add savings',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _metric(BuildContext context, String label, int amount, Color color) {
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
          child: Text(
            CurrencyFormatter.format(amount),
            style: AppTypography.title.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import '../goals/goals_screen.dart';

import 'smart_insight.dart';

class SmartInsightCard extends StatelessWidget {
  const SmartInsightCard({super.key, required this.insight});

  final SmartInsight insight;

  Color _accent(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;

    switch (insight.severity) {
      case SmartInsightSeverity.critical:
        return dark ? AppColors.expense : Theme.of(context).colorScheme.error;

      case SmartInsightSeverity.warning:
        return dark ? AppColors.warning : const Color(0xFF926200);

      case SmartInsightSeverity.positive:
        return dark ? AppColors.mint : AppColors.forest;

      case SmartInsightSeverity.neutral:
        return dark ? AppColors.lavender : const Color(0xFF6750A4);
    }
  }

  IconData get _icon {
    switch (insight.category) {
      case SmartInsightCategory.budget:
        return Icons.account_balance_wallet_outlined;

      case SmartInsightCategory.spending:
        return Icons.insights_rounded;

      case SmartInsightCategory.savings:
        return Icons.savings_outlined;

      case SmartInsightCategory.cashFlow:
        return Icons.swap_vert_rounded;

      case SmartInsightCategory.onboarding:
        return Icons.lightbulb_outline_rounded;
    }
  }

  void _handleAction(BuildContext context) {
    HapticFeedback.selectionClick();

    switch (insight.action) {
      case SmartInsightAction.openPlan:
        context.go('/plan');
        break;

      case SmartInsightAction.openActivity:
        context.go('/activity');
        break;

      case SmartInsightAction.openWallet:
        context.go('/wallet');
        break;

      case SmartInsightAction.openGoals:
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const GoalsScreen()));
        break;

      case SmartInsightAction.none:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final accent = _accent(context);

    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(18),
      glowColor: insight.needsAttention ? accent : null,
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
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon, color: accent, size: 24),
              ),

              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      insight.title,
                      style: AppTypography.subtitle.copyWith(color: accent),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      insight.description,
                      style: AppTypography.body.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (insight.action != SmartInsightAction.none &&
              insight.actionLabel != null) ...[
            const SizedBox(height: 14),

            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => _handleAction(context),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        insight.actionLabel!,
                        style: AppTypography.caption.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    Icon(Icons.arrow_forward_rounded, color: accent, size: 16),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

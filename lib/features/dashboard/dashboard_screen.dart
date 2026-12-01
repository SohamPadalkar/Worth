import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Stack(
      children: [
        Positioned(
          top: 80,
          right: -80,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  colors.primary.withValues(alpha: 0.14),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'worth.',
                style: AppTypography.heading.copyWith(color: colors.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Make it count.',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),

              // Safe-to-spend hero card
              GlassContainer(
                tint: const Color(0xFF142820),
                glowColor: AppColors.mint,
                radius: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'SAFE TO SPEND TODAY',
                      style: AppTypography.label.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      CurrencyFormatter.format(24300),
                      style: AppTypography.balance.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "You're comfortably within your budget.",
                      style: AppTypography.body.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _balanceItem(
                          context,
                          'Available balance',
                          CurrencyFormatter.wholeRupees(842000),
                        ),
                        _balanceItem(
                          context,
                          'Reserved',
                          CurrencyFormatter.wholeRupees(113000),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Insight card
              GlassContainer(
                radius: 20,
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: AppColors.lavender,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'A little insight',
                            style: AppTypography.subtitle,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Your transport spending is down '
                            '18% compared to last week.',
                            style: AppTypography.body.copyWith(
                              color: colors.onSurfaceVariant,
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _balanceItem(BuildContext context, String label, String amount) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 6),
        Text(amount, style: AppTypography.amount),
      ],
    );
  }
}

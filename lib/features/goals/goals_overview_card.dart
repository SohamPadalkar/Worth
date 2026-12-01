import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import 'goal_providers.dart';
import 'goals_screen.dart';

class GoalsOverviewCard extends ConsumerWidget {
  const GoalsOverviewCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final goals = ref.watch(goalsProvider);

    final reserved = ref.watch(totalReservedSavingsProvider);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.of(context)
            .push(MaterialPageRoute<void>(builder: (_) => const GoalsScreen()));
      },

      child: GlassContainer(
        radius: 28,
        padding: const EdgeInsets.all(20),
        glowColor: accent,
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
                  child: Icon(Icons.savings_outlined, color: accent),
                ),

                const SizedBox(width: 12),

                const Expanded(
                  child: Text('Savings goals', style: AppTypography.subtitle),
                ),

                Icon(
                  Icons.chevron_right_rounded,
                  color: colors.onSurfaceVariant,
                ),
              ],
            ),

            const SizedBox(height: 20),

            Text(
              'TOTAL RESERVED',
              style: AppTypography.label.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              reserved.when(
                data: CurrencyFormatter.format,
                loading: () => '...',
                error: (_, _) => 'Unavailable',
              ),
              style: AppTypography.heading.copyWith(color: accent),
            ),

            const SizedBox(height: 8),

            Text(
              goals.when(
                data: (items) {
                  if (items.isEmpty) {
                    return 'Create your first savings goal';
                  }

                  final completed = items.where((g) => g.isCompleted).length;

                  return '${items.length - completed} active '
                      '\u00B7 $completed completed';
                },
                loading: () => 'Loading goals...',
                error: (_, _) => 'Unable to load goals',
              ),
              style: AppTypography.caption.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

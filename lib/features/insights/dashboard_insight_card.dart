import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

import 'smart_insight_card.dart';
import 'smart_insight_provider.dart';

class DashboardInsightCard extends ConsumerWidget {
  const DashboardInsightCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(smartInsightsProvider);

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    return insights.when(
      data: (items) {
        if (items.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text('Worth knowing', style: AppTypography.title),
                ),

                TextButton(
                  onPressed: () => context.go('/insights'),
                  child: Text(
                    'All insights',
                    style: AppTypography.caption.copyWith(color: accent),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            SmartInsightCard(insight: items.first),
          ],
        );
      },

      loading: () => const SizedBox.shrink(),

      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

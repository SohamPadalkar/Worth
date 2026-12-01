import 'package:material_ui/material_ui.dart';

import '../../../core/analytics/financial_insight.dart';
import '../../../core/analytics/monthly_analytics.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../shared/widgets/glass_container.dart';

class InsightCard extends StatefulWidget {
  const InsightCard({super.key, required this.analytics});

  final MonthlyAnalytics analytics;

  @override
  State<InsightCard> createState() => _InsightCardState();
}

class _InsightCardState extends State<InsightCard> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final insights = InsightEngine.generate(widget.analytics);

    final index = _selectedIndex % insights.length;
    final insight = insights[index];

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = switch (insight.type) {
      InsightType.positive => dark ? AppColors.mint : AppColors.forest,
      InsightType.warning => AppColors.expense,
      InsightType.neutral =>
        dark ? AppColors.lavender : const Color(0xFF6750A4),
    };

    return GlassContainer(
      radius: 28,
      glowColor: accent,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.auto_awesome_rounded,
                  color: accent,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Text(
                  'Worth Insight',
                  style: AppTypography.subtitle.copyWith(color: accent),
                ),
              ),

              if (insights.length > 1)
                Text(
                  '${index + 1}/${insights.length}',
                  style: AppTypography.caption.copyWith(color: accent),
                ),
            ],
          ),

          const SizedBox(height: 20),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(insight.title),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(insight.title, style: AppTypography.title),

                const SizedBox(height: 10),

                Text(
                  insight.description,
                  style: AppTypography.body.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          if (insights.length > 1) ...[
            const SizedBox(height: 20),

            Row(
              children: [
                for (int i = 0; i < insights.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 5),
                    width: i == index ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: i == index ? 1 : 0.25),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),

                const Spacer(),

                TextButton(
                  onPressed: () {
                    setState(() {
                      _selectedIndex = (index + 1) % insights.length;
                    });
                  },
                  child: Text('Next insight', style: TextStyle(color: accent)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

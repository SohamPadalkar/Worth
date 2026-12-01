import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/analytics_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/glass_container.dart';

import '../budgets/budget_pace_provider.dart';

import '../dashboard/widgets/category_breakdown_card.dart';
import '../dashboard/widgets/monthly_comparison_card.dart';
import '../dashboard/widgets/spending_velocity_card.dart';

import 'financial_snapshot_card.dart';
import 'smart_insight.dart';
import 'smart_insight_card.dart';
import 'smart_insight_provider.dart';

enum InsightFilter { all, attention, positive, neutral }

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> {
  InsightFilter _filter = InsightFilter.all;

  void _changeFilter(InsightFilter filter) {
    HapticFeedback.selectionClick();

    setState(() => _filter = filter);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final analytics = ref.watch(monthlyAnalyticsProvider);

    final insights = ref.watch(smartInsightsProvider);

    final pace = ref.watch(budgetPaceProvider);

    final now =
        ref.watch(analyticsClockProvider).asData?.value ?? DateTime.now();

    return Stack(
      children: [
        Positioned(
          top: -160,
          right: -120,
          child: IgnorePointer(
            child: Container(
              width: 400,
              height: 400,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.lavender.withValues(alpha: dark ? 0.10 : 0.06),
                    AppColors.lavender.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),

        SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              _header(context, now, accent),

              const SizedBox(height: 28),

              analytics.when(
                data: (data) => FinancialSnapshotCard(analytics: data),

                loading: () => const Center(child: CircularProgressIndicator()),

                error: (_, _) => _errorCard(
                  context,
                  'Unable to load financial snapshot.',
                  () => ref.invalidate(monthlyAnalyticsProvider),
                ),
              ),

              const SizedBox(height: 28),

              insights.when(
                data: (items) => _insightsSection(context, items, accent),

                loading: () => const Center(child: CircularProgressIndicator()),

                error: (_, _) => _errorCard(
                  context,
                  'Unable to generate insights.',
                  () => ref.invalidate(smartInsightsProvider),
                ),
              ),

              const SizedBox(height: 28),

              analytics.when(
                data: (data) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Spending patterns', style: AppTypography.title),

                    const SizedBox(height: 16),

                    CategoryBreakdownCard(analytics: data),

                    const SizedBox(height: 20),

                    SpendingVelocityCard(
                      analytics: data,
                      budgetPace: pace.asData?.value,
                    ),

                    const SizedBox(height: 20),

                    MonthlyComparisonCard(analytics: data),
                  ],
                ),

                loading: () => const SizedBox.shrink(),

                error: (_, _) => const SizedBox.shrink(),
              ),

              const SizedBox(height: 28),

              GlassContainer(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline_rounded, size: 20, color: accent),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Your money. Your data.',
                            style: AppTypography.subtitle,
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'These insights are generated '
                            'locally on your device using '
                            'your recorded financial data. '
                            'No AI API or internet '
                            'connection is required.',
                            style: AppTypography.caption.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              Center(
                child: Column(
                  children: [
                    Text(
                      'worth.',
                      style: AppTypography.title.copyWith(
                        color: colors.onSurface.withValues(alpha: 0.18),
                        letterSpacing: -1,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Understand more. Spend intentionally.',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant.withValues(alpha: 0.6),
                      ),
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

  // --------------------------------------------------
  // HEADER
  // --------------------------------------------------

  Widget _header(BuildContext context, DateTime now, Color accent) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Insights.',
                style: AppTypography.heading.copyWith(
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -2,
                ),
              ),

              const SizedBox(height: 6),

              Text(
                'Understand the story behind your spending.',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            DateFormat('MMM yyyy').format(now),
            style: AppTypography.caption.copyWith(
              color: accent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------------
  // INSIGHTS SECTION
  // --------------------------------------------------

  Widget _insightsSection(
    BuildContext context,
    List<SmartInsight> items,
    Color accent,
  ) {
    final colors = Theme.of(context).colorScheme;

    final attention = items.where((item) => item.needsAttention).toList();

    final positive = items.where((item) => item.isPositive).toList();

    final neutral = items
        .where((item) => item.severity == SmartInsightSeverity.neutral)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Your financial insights', style: AppTypography.title),

        const SizedBox(height: 16),

        Row(
          children: [
            Expanded(
              child: _countCard(
                context,
                label: 'Needs attention',
                count: attention.length,
                icon: Icons.warning_amber_rounded,
                color: attention.isEmpty ? accent : AppColors.expense,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: _countCard(
                context,
                label: 'Positive signals',
                count: positive.length,
                icon: Icons.check_circle_outline,
                color: accent,
              ),
            ),
          ],
        ),

        const SizedBox(height: 20),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _filterChip(InsightFilter.all, 'All'),

              const SizedBox(width: 8),

              _filterChip(InsightFilter.attention, 'Attention'),

              const SizedBox(width: 8),

              _filterChip(InsightFilter.positive, 'Positive'),

              const SizedBox(width: 8),

              _filterChip(InsightFilter.neutral, 'Observations'),
            ],
          ),
        ),

        const SizedBox(height: 20),

        if (_filter == InsightFilter.all || _filter == InsightFilter.attention)
          _group(context, title: 'Needs your attention', items: attention),

        if (_filter == InsightFilter.all || _filter == InsightFilter.positive)
          _group(context, title: 'Positive signals', items: positive),

        if (_filter == InsightFilter.all || _filter == InsightFilter.neutral)
          _group(context, title: 'Worth knowing', items: neutral),

        if ((_filter == InsightFilter.attention && attention.isEmpty) ||
            (_filter == InsightFilter.positive && positive.isEmpty) ||
            (_filter == InsightFilter.neutral && neutral.isEmpty))
          GlassContainer(
            radius: 24,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Icon(Icons.info_outline_rounded, size: 32, color: accent),

                const SizedBox(height: 12),

                Text(
                  _filter == InsightFilter.attention
                      ? 'No alerts from your recorded data.'
                      : 'No insights in this category yet.',
                  textAlign: TextAlign.center,
                  style: AppTypography.body.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _group(
    BuildContext context, {
    required String title,
    required List<SmartInsight> items,
  }) {
    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.subtitle),

          const SizedBox(height: 12),

          for (final insight in items) ...[
            SmartInsightCard(insight: insight),

            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }

  Widget _filterChip(InsightFilter filter, String label) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == filter,
      onSelected: (_) => _changeFilter(filter),
    );
  }

  Widget _countCard(
    BuildContext context, {
    required String label,
    required int count,
    required IconData icon,
    required Color color,
  }) {
    return GlassContainer(
      radius: 20,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),

          const SizedBox(height: 14),

          Text('$count', style: AppTypography.heading.copyWith(color: color)),

          const SizedBox(height: 6),

          Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorCard(BuildContext context, String message, VoidCallback retry) {
    return GlassContainer(
      radius: 24,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Text(message, textAlign: TextAlign.center),

          const SizedBox(height: 12),

          TextButton(onPressed: retry, child: const Text('Try again')),
        ],
      ),
    );
  }
}

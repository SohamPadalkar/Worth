import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/analytics/analytics_providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import '../accounts/account_providers.dart';
import '../budgets/budget_plan_provider.dart';
import '../budgets/budget_pace_provider.dart';

import 'widgets/spending_velocity_card.dart';
import 'widgets/category_breakdown_card.dart';
import 'widgets/monthly_comparison_card.dart';
import 'widgets/recent_transactions_card.dart';
import '../insights/dashboard_insight_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    // Reactive account data.
    final totalBalance = ref.watch(totalBalanceProvider);

    final availableBalance = ref.watch(availableBalanceProvider);

    final accounts = ref.watch(accountsProvider);

    // Reactive analytics.
    final analytics = ref.watch(monthlyAnalyticsProvider);

    // Reactive financial planning.
    final budgetPlan = ref.watch(budgetPlanProvider);

    final budgetPace = ref.watch(budgetPaceProvider);

    final accountCount = accounts.asData?.value.length;

    return Stack(
      children: [
        // --------------------------------------------------
        // AMBIENT BACKGROUND GLOW
        // --------------------------------------------------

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
                    accent.withValues(alpha: dark ? 0.10 : 0.07),
                    accent.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),

        // --------------------------------------------------
        // MAIN DASHBOARD
        // --------------------------------------------------
        SafeArea(
          bottom: false,
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // Worth branding.
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'worth.',
                          style: AppTypography.heading.copyWith(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -2,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          'Make it count.',
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Wallet shortcut.
                  Semantics(
                    button: true,
                    label: 'Open wallet',
                    child: GestureDetector(
                      onTap: () => context.go('/wallet'),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.08),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: accent.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_outlined,
                          color: accent,
                          size: 21,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // --------------------------------------------------
              // TOTAL BALANCE HERO
              // --------------------------------------------------
              GlassContainer(
                radius: 32,
                glowColor: accent,
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'TOTAL BALANCE',
                            style: AppTypography.label.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),

                        Icon(
                          Icons.account_balance_wallet_outlined,
                          size: 20,
                          color: accent,
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Actual total account balance.
                    totalBalance.when(
                      data: (balance) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.format(balance),
                          style: AppTypography.balance.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ),

                      loading: () => const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),

                      error: (_, _) => Text(
                        'Unavailable',
                        style: AppTypography.title.copyWith(
                          color: colors.error,
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      accounts.hasError
                          ? 'Unable to load accounts'
                          : accountCount == null
                          ? 'Loading accounts...'
                          : accountCount == 0
                          ? 'Add an account to get started'
                          : 'Across $accountCount '
                                '${accountCount == 1 ? "account" : "accounts"}',
                      style: AppTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 24),

                    Divider(color: colors.onSurface.withValues(alpha: 0.08)),

                    const SizedBox(height: 18),

                    // --------------------------------------------------
                    // LIQUID BALANCE & SAFE-TO-SPEND
                    // --------------------------------------------------
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Liquid balance.
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Liquid balance',
                                style: AppTypography.caption.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),

                              const SizedBox(height: 8),

                              availableBalance.when(
                                data: (balance) => FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    CurrencyFormatter.format(balance),
                                    style: AppTypography.title.copyWith(
                                      color: balance < 0
                                          ? AppColors.expense
                                          : accent,
                                    ),
                                  ),
                                ),

                                loading: () => const Text(
                                  '...',
                                  style: AppTypography.title,
                                ),

                                error: (_, _) => const Text(
                                  'Unavailable',
                                  style: AppTypography.caption,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Vertical divider.
                        Container(
                          width: 1,
                          height: 52,
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          color: colors.onSurface.withValues(alpha: 0.08),
                        ),

                        // Reactive daily safe-to-spend.
                        Expanded(
                          child: Semantics(
                            button: true,
                            label: 'Open financial plan',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => context.go('/plan'),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Safe to spend',
                                    style: AppTypography.caption.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  budgetPlan.when(
                                    data: (plan) {
                                      final amount = plan.safeToSpendTodayPaise;

                                      return FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          amount == null
                                              ? 'Not set'
                                              : CurrencyFormatter.format(
                                                  amount,
                                                ),
                                          style: AppTypography.title.copyWith(
                                            color: amount == null
                                                ? colors.onSurfaceVariant
                                                : amount == 0
                                                ? AppColors.expense
                                                : accent,
                                          ),
                                        ),
                                      );
                                    },

                                    loading: () => const Text(
                                      '...',
                                      style: AppTypography.title,
                                    ),

                                    error: (_, _) => const Text(
                                      'Unavailable',
                                      style: AppTypography.caption,
                                    ),
                                  ),

                                  const SizedBox(height: 4),

                                  budgetPlan.when(
                                    data: (plan) => Text(
                                      plan.monthlyBudget == null
                                          ? 'Set a budget'
                                          : 'Daily estimate',
                                      style: AppTypography.caption.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                    ),

                                    loading: () => const SizedBox.shrink(),

                                    error: (_, _) => const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // --------------------------------------------------
              // REACTIVE FINANCIAL ANALYTICS
              // --------------------------------------------------
              analytics.when(
                data: (data) => Column(
                  children: [
                    // Cash flow and budget pace.
                    SpendingVelocityCard(
                      analytics: data,
                      budgetPace: budgetPace.asData?.value,
                    ),

                    const SizedBox(height: 20),

                    // Personalized financial observations.
                    const DashboardInsightCard(),

                    const SizedBox(height: 20),

                    // Category spending breakdown.
                    CategoryBreakdownCard(analytics: data),

                    const SizedBox(height: 20),

                    // Month-to-date comparison.
                    MonthlyComparisonCard(analytics: data),
                  ],
                ),

                loading: () => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),

                error: (_, _) => GlassContainer(
                  radius: 24,
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: colors.error,
                        size: 32,
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Unable to calculate spending analytics.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body,
                      ),

                      const SizedBox(height: 12),

                      TextButton(
                        onPressed: () {
                          ref.invalidate(monthlyAnalyticsProvider);
                        },
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --------------------------------------------------
              // RECENT TRANSACTIONS
              // --------------------------------------------------
              const RecentTransactionsCard(),

              const SizedBox(height: 32),

              // --------------------------------------------------
              // DASHBOARD FOOTER
              // --------------------------------------------------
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
                      'Every rupee tells a story.',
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
}

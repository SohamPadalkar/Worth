import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';
import '../accounts/account_providers.dart';
import '../../core/analytics/analytics_providers.dart';
import 'widgets/spending_velocity_card.dart';
import 'widgets/category_breakdown_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;

    final totalBalance = ref.watch(totalBalanceProvider);
    final availableBalance = ref.watch(availableBalanceProvider);
    final accounts = ref.watch(accountsProvider);
    final analytics = ref.watch(monthlyAnalyticsProvider);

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

              // Live balance card
              GlassContainer(
                tint: const Color(0xFF142820),
                glowColor: AppColors.mint,
                radius: 28,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TOTAL BALANCE',
                      style: AppTypography.label.copyWith(
                        color: colors.primary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    totalBalance.when(
                      data: (balance) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          CurrencyFormatter.format(balance),
                          style: AppTypography.balance.copyWith(
                            color: balance < 0
                                ? AppColors.expense
                                : colors.primary,
                          ),
                        ),
                      ),
                      loading: () => const CircularProgressIndicator(),
                      error: (_, _) => const Text('Balance unavailable'),
                    ),

                    const SizedBox(height: 24),

                    analytics.when(
                      data: (data) => Column(
                        children: [
                          SpendingVelocityCard(analytics: data),

                          const SizedBox(height: 20),

                          CategoryBreakdownCard(analytics: data),
                        ],
                      ),
                      loading: () => const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                      error: (_, _) => const Padding(
                        padding: EdgeInsets.all(20),
                        child: Text('Unable to calculate spending analytics.'),
                      ),
                    ),

                    const SizedBox(height: 24),

                    const SizedBox(height: 8),

                    Text(
                      accounts.when(
                        data: (items) => 'Across ${items.length} accounts',
                        loading: () => 'Loading your wallet...',
                        error: (_, _) => 'Unable to load your wallet',
                      ),
                      style: AppTypography.body.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),

                    const SizedBox(height: 20),
                    const Divider(),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: _balanceItem(
                            context,
                            'Liquid balance',
                            availableBalance.when(
                              data: CurrencyFormatter.format,
                              loading: () => 'Loading...',
                              error: (_, _) => 'Unavailable',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _balanceItem(
                            context,
                            'Safe to spend',
                            'Not set',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Honest onboarding insight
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
                            accounts.when(
                              data: (items) => items.isEmpty
                                  ? 'Add your first account '
                                        'to get started.'
                                  : 'Your wallet is ready. '
                                        'Start recording expenses '
                                        'to understand your '
                                        'spending habits.',
                              loading: () => 'Loading your wallet...',
                              error: (_, _) => 'Your wallet is unavailable.',
                            ),
                            style: AppTypography.body.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';
import 'account_providers.dart';
import 'account_style.dart';
import 'account_summary.dart';
import 'add_account_sheet.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  void _addAccount(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const AddAccountSheet(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider);
    final totalBalance = ref.watch(totalBalanceProvider);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Text('Wallet', style: AppTypography.heading),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: () => _addAccount(context),
                icon: const Icon(Icons.add_rounded),
                tooltip: 'Add account',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Know where your money lives.',
            style: AppTypography.body.copyWith(color: colors.onSurfaceVariant),
          ),
          const SizedBox(height: 28),

          GlassContainer(
            radius: 28,
            glowColor: colors.primary,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL BALANCE',
                  style: AppTypography.label.copyWith(color: colors.primary),
                ),
                const SizedBox(height: 12),
                totalBalance.when(
                  data: (balance) => FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      CurrencyFormatter.format(balance),
                      style: AppTypography.balance.copyWith(
                        color: balance < 0 ? AppColors.expense : colors.primary,
                      ),
                    ),
                  ),
                  loading: () => const CircularProgressIndicator(),
                  error: (_, _) => const Text('Balance unavailable'),
                ),
                const SizedBox(height: 8),
                Text(
                  accounts.when(
                    data: (items) => 'Across ${items.length} accounts',
                    loading: () => 'Loading accounts...',
                    error: (_, _) => 'Unable to load accounts',
                  ),
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 32),
          Text('Your accounts', style: AppTypography.title),
          const SizedBox(height: 16),

          accounts.when(
            data: (items) {
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 48,
                        color: colors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your wallet is empty',
                        style: AppTypography.subtitle,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Add your first account to start '
                        'tracking your money.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Column(
                children: [
                  for (final item in items)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AccountCard(summary: item),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Unable to load your accounts.'),
          ),

          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _addAccount(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add account'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.summary});

  final AccountSummary summary;

  @override
  Widget build(BuildContext context) {
    final account = summary.account;
    final colors = Theme.of(context).colorScheme;
    final accent = Color(account.color);

    return GlassContainer(
      radius: 20,
      blur: 0,
      opacity: 0.8,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(account.type.iconData, color: accent),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.subtitle,
                ),
                const SizedBox(height: 4),
                Text(
                  account.type.label,
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              CurrencyFormatter.format(summary.balancePaise),
              textAlign: TextAlign.right,
              style: AppTypography.amount.copyWith(
                color: summary.balancePaise < 0
                    ? AppColors.expense
                    : colors.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

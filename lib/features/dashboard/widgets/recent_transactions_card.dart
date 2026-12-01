import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/tables.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../accounts/account_providers.dart';
import '../../transactions/transaction_providers.dart';
import '../../transactions/transaction_style.dart';
import '../../transactions/transaction_details_sheet.dart';

class RecentTransactionsCard extends ConsumerWidget {
  const RecentTransactionsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactions = ref.watch(transactionsProvider);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(allCategoriesProvider);

    final accountMap = <String, String>{
      for (final item in accounts.asData?.value ?? [])
        item.account.id: item.account.name,
    };

    final categoryMap = <String, Category>{
      for (final category in categories.asData?.value ?? [])
        category.id: category,
    };

    final colors = Theme.of(context).colorScheme;

    return GlassContainer(
      radius: 28,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent transactions',
                  style: AppTypography.subtitle,
                ),
              ),
              TextButton(
                onPressed: () => context.go('/activity'),
                child: const Text('See all'),
              ),
            ],
          ),

          const SizedBox(height: 12),

          transactions.when(
            data: (items) {
              final recent = items.take(5).toList();

              if (recent.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 40,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(height: 12),
                        const Text('No transactions yet'),
                        const SizedBox(height: 6),
                        Text(
                          'Your recent activity will appear here.',
                          textAlign: TextAlign.center,
                          style: AppTypography.caption.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  for (int i = 0; i < recent.length; i++) ...[
                    _transactionRow(
                      context,
                      recent[i],
                      accountMap,
                      categoryMap,
                    ),
                    if (i != recent.length - 1) const Divider(height: 24),
                  ],
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => const Text('Unable to load recent transactions.'),
          ),
        ],
      ),
    );
  }

  Widget _transactionRow(
    BuildContext context,
    Transaction transaction,
    Map<String, String> accounts,
    Map<String, Category> categories,
  ) {
    final colors = Theme.of(context).colorScheme;

    final category = categories[transaction.categoryId];

    final accountName = accounts[transaction.accountId] ?? 'Unknown account';

    final destinationName =
        accounts[transaction.destinationAccountId] ?? 'Unknown account';

    final isTransfer = transaction.type == TransactionType.transfer;

    final accent = transaction.type.accentColor;

    final iconColor = isTransfer
        ? accent
        : Color(category?.color ?? accent.toARGB32());

    final prefix = switch (transaction.type) {
      TransactionType.expense => '-',
      TransactionType.income => '+',
      TransactionType.transfer => '',
    };

    final subtitle = isTransfer
        ? '$accountName \u2192 $destinationName'
        : '${category?.name ?? "Uncategorized"}'
              ' \u00B7 $accountName';

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => TransactionDetailsSheet(
            transaction: transaction,
            accountName: accountName,
            destinationName: destinationName,
            categoryName: category?.name,
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                isTransfer
                    ? transaction.type.iconData
                    : categoryIcon(category?.icon ?? 'other'),
                color: iconColor,
                size: 22,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.body,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$prefix${CurrencyFormatter.format(transaction.amountPaise)}',
                    textAlign: TextAlign.right,
                    style: AppTypography.amount.copyWith(color: accent),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatDate(transaction.occurredAt),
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
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final local = date.toLocal();

    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    final transactionDay = DateTime(local.year, local.month, local.day);

    if (transactionDay == today) return 'Today';
    if (transactionDay == yesterday) return 'Yesterday';

    return DateFormat('dd MMM').format(local);
  }
}

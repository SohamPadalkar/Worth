import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';
import '../accounts/account_providers.dart';
import 'transaction_providers.dart';
import 'transaction_style.dart';
import 'transaction_details_sheet.dart';

class ActivityScreen extends ConsumerStatefulWidget {
  const ActivityScreen({super.key});

  @override
  ConsumerState<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends ConsumerState<ActivityScreen> {
  final _searchController = TextEditingController();

  TransactionType? _filter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final transactions = ref.watch(transactionsProvider);
    final accounts = ref.watch(accountsProvider);
    final categories = ref.watch(allCategoriesProvider);
    final colors = Theme.of(context).colorScheme;

    final accountMap = <String, String>{
      for (final item in accounts.asData?.value ?? [])
        item.account.id: item.account.name,
    };

    final categoryMap = <String, Category>{
      for (final category in categories.asData?.value ?? [])
        category.id: category,
    };

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Activity', style: AppTypography.heading),
                const SizedBox(height: 8),
                Text(
                  'Every rupee tells a story.',
                  style: AppTypography.body.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 24),

                // Search
                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _query = value.trim().toLowerCase();
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search transactions...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                    filled: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Filters
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _filterChip('All', null),
                      _filterChip('Expenses', TransactionType.expense),
                      _filterChip('Income', TransactionType.income),
                      _filterChip('Transfers', TransactionType.transfer),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: transactions.when(
              data: (items) => _buildHistory(items, accountMap, categoryMap),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) =>
                  const Center(child: Text('Unable to load transactions.')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String label, TransactionType? type) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: _filter == type,
        onSelected: (_) {
          setState(() => _filter = type);
        },
      ),
    );
  }

  Widget _buildHistory(
    List<Transaction> transactions,
    Map<String, String> accounts,
    Map<String, Category> categories,
  ) {
    final now = DateTime.now();

    final monthlyTransactions = transactions.where((t) {
      final date = t.occurredAt.toLocal();

      return date.year == now.year && date.month == now.month;
    });

    final monthlyIncome = monthlyTransactions
        .where((t) => t.type == TransactionType.income)
        .fold<int>(0, (sum, t) => sum + t.amountPaise);

    final monthlyExpense = monthlyTransactions
        .where((t) => t.type == TransactionType.expense)
        .fold<int>(0, (sum, t) => sum + t.amountPaise);

    final filtered = transactions.where((t) {
      if (_filter != null && t.type != _filter) {
        return false;
      }

      final searchable = [
        t.title,
        t.note ?? '',
        accounts[t.accountId] ?? '',
        accounts[t.destinationAccountId] ?? '',
        categories[t.categoryId]?.name ?? '',
        t.type.label,
      ].join(' ').toLowerCase();

      return searchable.contains(_query);
    }).toList();

    // Group transactions by local calendar date.
    final groups = <DateTime, List<Transaction>>{};

    for (final transaction in filtered) {
      final date = DateUtils.dateOnly(transaction.occurredAt.toLocal());

      groups.putIfAbsent(date, () => []);
      groups[date]!.add(transaction);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      children: [
        // Monthly overview
        Text(
          DateFormat('MMMM yyyy').format(now),
          style: AppTypography.subtitle,
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _summaryCard(
                label: 'Income',
                amount: monthlyIncome,
                color: AppColors.income,
                icon: Icons.south_west_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _summaryCard(
                label: 'Spent',
                amount: monthlyExpense,
                color: AppColors.expense,
                icon: Icons.arrow_outward_rounded,
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        if (filtered.isEmpty) _emptyState(transactions.isEmpty),

        for (final entry in groups.entries) ...[
          _dateHeader(entry.key, entry.value),
          const SizedBox(height: 12),

          for (final transaction in entry.value)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _transactionCard(transaction, accounts, categories),
            ),

          const SizedBox(height: 18),
        ],
      ],
    );
  }

  Widget _summaryCard({
    required String label,
    required int amount,
    required Color color,
    required IconData icon,
  }) {
    return GlassContainer(
      radius: 20,
      blur: 0,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(label, style: AppTypography.caption),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              CurrencyFormatter.format(amount),
              style: AppTypography.title.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateHeader(DateTime date, List<Transaction> transactions) {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);

    final label = DateUtils.isSameDay(date, now)
        ? 'Today'
        : DateUtils.isSameDay(date, yesterday)
        ? 'Yesterday'
        : DateFormat('EEE, dd MMM yyyy').format(date);

    final net = transactions.fold<int>(
      0,
      (sum, t) =>
          sum +
          switch (t.type) {
            TransactionType.income => t.amountPaise,
            TransactionType.expense => -t.amountPaise,
            TransactionType.transfer => 0,
          },
    );

    return Row(
      children: [
        Text(label, style: AppTypography.subtitle),
        const Spacer(),
        Text(
          CurrencyFormatter.format(net),
          style: AppTypography.caption.copyWith(
            color: net < 0
                ? AppColors.expense
                : net > 0
                ? AppColors.income
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _transactionCard(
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

    final accent = category == null
        ? transaction.type.accentColor
        : Color(category.color);

    final subtitle = isTransfer
        ? '$accountName \u2192 $destinationName'
        : '${category?.name ?? "Uncategorized"}'
              ' \u00B7 $accountName';

    final prefix = switch (transaction.type) {
      TransactionType.expense => '-',
      TransactionType.income => '+',
      TransactionType.transfer => '',
    };

    return GestureDetector(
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
      child: GlassContainer(
        radius: 18,
        blur: 0,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                category == null
                    ? transaction.type.iconData
                    : categoryIcon(category.icon),
                color: accent,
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
                    style: AppTypography.subtitle,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
                '$prefix${CurrencyFormatter.format(transaction.amountPaise)}',
                textAlign: TextAlign.right,
                style: AppTypography.amount.copyWith(
                  color: transaction.type.accentColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyState(bool noTransactions) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          Icon(
            noTransactions
                ? Icons.receipt_long_outlined
                : Icons.search_off_rounded,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            noTransactions ? 'No transactions yet' : 'No matching transactions',
            style: AppTypography.subtitle,
          ),
          const SizedBox(height: 8),
          Text(
            noTransactions
                ? 'Use the quick-add bar to record '
                      'your first transaction.'
                : 'Try another search or filter.',
            textAlign: TextAlign.center,
            style: AppTypography.caption,
          ),
        ],
      ),
    );
  }
}

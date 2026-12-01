import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import 'add_transaction_sheet.dart';
import 'transaction_providers.dart';
import 'transaction_style.dart';

class TransactionDetailsSheet extends ConsumerStatefulWidget {
  const TransactionDetailsSheet({
    super.key,
    required this.transaction,
    required this.accountName,
    required this.destinationName,
    this.categoryName,
  });

  final Transaction transaction;
  final String accountName;
  final String destinationName;
  final String? categoryName;

  @override
  ConsumerState<TransactionDetailsSheet> createState() =>
      _TransactionDetailsSheetState();
}

class _TransactionDetailsSheetState
    extends ConsumerState<TransactionDetailsSheet> {
  bool _deleting = false;
  bool _editing = false;

  Future<void> _edit() async {
    if (_editing || _deleting) return;

    setState(() => _editing = true);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      builder: (_) => AddTransactionSheet(transaction: widget.transaction),
    );

    if (!mounted) return;

    setState(() => _editing = false);

    if (saved == true) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    if (_deleting || _editing) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete transaction?'),
        content: const Text(
          'This transaction will be permanently removed '
          'and your account balances will be recalculated.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deleting = true);

    try {
      await ref
          .read(transactionRepositoryProvider)
          .deleteTransaction(widget.transaction.id);

      if (!mounted) return;

      HapticFeedback.mediumImpact();

      Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;

      setState(() => _deleting = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not delete transaction.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transaction;
    final colors = Theme.of(context).colorScheme;
    final accent = transaction.type.accentColor;

    final prefix = switch (transaction.type) {
      TransactionType.expense => '-',
      TransactionType.income => '+',
      TransactionType.transfer => '',
    };

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Transaction icon
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(transaction.type.iconData, size: 32, color: accent),
              ),
            ),

            const SizedBox(height: 16),

            // Transaction amount
            Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '$prefix${CurrencyFormatter.format(transaction.amountPaise)}',
                  style: AppTypography.balance.copyWith(color: accent),
                ),
              ),
            ),

            const SizedBox(height: 8),

            // Transaction title
            Center(
              child: Text(
                transaction.title,
                textAlign: TextAlign.center,
                style: AppTypography.title,
              ),
            ),

            const SizedBox(height: 28),
            const Divider(),

            // Transaction information
            _detail('Type', transaction.type.label),

            _detail(
              transaction.type == TransactionType.transfer ? 'From' : 'Account',
              widget.accountName,
            ),

            if (transaction.type == TransactionType.transfer)
              _detail('To', widget.destinationName)
            else
              _detail('Category', widget.categoryName ?? 'Uncategorized'),

            _detail(
              'Date',
              DateFormat('dd MMM yyyy')
                  .format(transaction.occurredAt.toLocal()),
            ),

            if (transaction.note?.isNotEmpty ?? false)
              _detail('Note', transaction.note!),

            const Divider(),
            const SizedBox(height: 24),

            // Edit transaction
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _deleting || _editing ? null : _edit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit transaction'),
              ),
            ),

            const SizedBox(height: 12),

            // Delete transaction
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: _deleting || _editing ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: Text(_deleting ? 'Deleting...' : 'Delete transaction'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.error,
                  side: BorderSide(color: colors.error.withValues(alpha: 0.4)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.caption.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTypography.body,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/tables.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_parser.dart';
import '../accounts/account_providers.dart';
import '../accounts/account_style.dart';
import '../accounts/account_summary.dart';
import '../accounts/add_account_sheet.dart';
import '../../core/database/app_database.dart';
import 'transaction_providers.dart';
import 'transaction_style.dart';
import '../omnibox/transaction_draft.dart';
import '../omnibox/account_matcher.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  const AddTransactionSheet({super.key, this.transaction, this.draft})
    : assert(transaction == null || draft == null);

  final Transaction? transaction;
  final TransactionDraft? draft;

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionType _type = TransactionType.expense;

  String? _accountId;
  String? _destinationAccountId;
  String? _categoryId;

  DateTime _occurredAt = DateTime.now();

  bool _saving = false;

  bool get _isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();

    final transaction = widget.transaction;
    final draft = widget.draft;

    // CASE 1: Editing an existing transaction.
    if (transaction != null) {
      _type = transaction.type;
      _accountId = transaction.accountId;
      _destinationAccountId = transaction.destinationAccountId;
      _categoryId = transaction.categoryId;
      _occurredAt = transaction.occurredAt.toLocal();

      final rupees = transaction.amountPaise ~/ 100;
      final paise = transaction.amountPaise % 100;

      _amountController.text = '$rupees.${paise.toString().padLeft(2, '0')}';

      _titleController.text = transaction.title;
      _noteController.text = transaction.note ?? '';

      return;
    }

    // CASE 2: Creating from Smart Omnibox.
    if (draft != null) {
      _type = draft.type;
      _titleController.text = draft.title;
      _occurredAt = draft.occurredAt;
      _categoryId = draft.suggestedCategoryId;

      final amount = draft.amountPaise;

      if (amount != null && amount > 0) {
        final rupees = amount ~/ 100;
        final paise = amount % 100;

        _amountController.text = '$rupees.${paise.toString().padLeft(2, '0')}';
      }

      final summaries = ref.read(accountsProvider).asData?.value;

      final accounts =
          summaries?.map((summary) => summary.account).toList() ?? <Account>[];

      final source = AccountMatcher.match(draft.accountHint, accounts);

      final destination = draft.isTransfer
          ? AccountMatcher.match(draft.destinationAccountHint, accounts)
          : null;

      _accountId = source?.id;

      _destinationAccountId = destination?.id == source?.id
          ? null
          : destination?.id;

      return;
    }

    // CASE 3: Manual entry.
    // Keep the default empty form.
  }

  @override
  void dispose() {
    _amountController.dispose();
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _changeType(TransactionType type) {
    if (_saving) return;

    setState(() {
      _type = type;
      _categoryId = null;
      _destinationAccountId = null;
    });

    HapticFeedback.selectionClick();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final selected = await showDatePicker(
      context: context,
      initialDate: _occurredAt,
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (selected == null || !mounted) return;

    setState(() {
      _occurredAt = DateUtils.isSameDay(selected, now) ? now : selected;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_accountId == null) {
      _showError('Select an account');
      return;
    }

    if (_type == TransactionType.transfer) {
      if (_destinationAccountId == null) {
        _showError('Select a destination account');
        return;
      }

      if (_accountId == _destinationAccountId) {
        _showError('Choose two different accounts');
        return;
      }
    } else if (_categoryId == null) {
      _showError('Select a category');
      return;
    }

    final amount = MoneyParser.parsePaise(_amountController.text);

    if (amount == null || amount <= 0) {
      _showError('Enter a valid amount');
      return;
    }

    setState(() => _saving = true);

    try {
      await ref
          .read(transactionRepositoryProvider)
          .createTransaction(
            accountId: _accountId!,
            type: _type,
            amountPaise: amount,
            title: _titleController.text,
            occurredAt: _occurredAt,
            categoryId: _type == TransactionType.transfer ? null : _categoryId,
            destinationAccountId: _type == TransactionType.transfer
                ? _destinationAccountId
                : null,
            note: _noteController.text,
            transactionId: widget.transaction?.id,
          );

      if (!mounted) return;

      HapticFeedback.mediumImpact();

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() => _saving = false);

      _showError(
        error is ArgumentError
            ? error.message.toString()
            : 'Could not save transaction. Try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider);
    final colors = Theme.of(context).colorScheme;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _isEditing ? 'Edit transaction' : 'Quick add',
                style: AppTypography.heading,
              ),
              const SizedBox(height: 6),
              Text(
                'Make every rupee count.',
                style: AppTypography.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              accounts.when(
                data: (items) {
                  if (items.isEmpty) {
                    return _emptyWallet(context);
                  }

                  return _transactionForm(items);
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const Text('Unable to load your accounts.'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyWallet(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.account_balance_wallet_outlined, size: 48),
        const SizedBox(height: 16),
        const Text(
          'Create an account before adding transactions.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                showDragHandle: true,
                builder: (_) => const AddAccountSheet(),
              );
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create account'),
          ),
        ),
      ],
    );
  }

  Widget _transactionForm(List<AccountSummary> accounts) {
    final colors = Theme.of(context).colorScheme;

    final isTransfer = _type == TransactionType.transfer;

    final canTransfer = accounts.length >= 2;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Transaction type selector
          Row(
            children: [
              for (final type in TransactionType.values)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: GestureDetector(
                      onTap: _saving ? null : () => _changeType(type),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        decoration: BoxDecoration(
                          color: _type == type
                              ? type.accentColor.withValues(alpha: 0.15)
                              : colors.surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: _type == type
                                ? type.accentColor.withValues(alpha: 0.4)
                                : Colors.transparent,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              type.iconData,
                              color: _type == type
                                  ? type.accentColor
                                  : colors.onSurfaceVariant,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              type.label,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: _type == type
                                    ? type.accentColor
                                    : colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 28),

          // Amount
          Center(
            child: Text(
              'AMOUNT',
              style: AppTypography.label.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ),

          TextFormField(
            controller: _amountController,
            enabled: !_saving,
            textAlign: TextAlign.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: AppTypography.balance.copyWith(color: _type.accentColor),
            decoration: const InputDecoration(
              hintText: '\u20B90.00',
              border: InputBorder.none,
              errorMaxLines: 2,
            ),
            validator: (value) {
              final amount = MoneyParser.parsePaise(value ?? '');

              if (amount == null || amount <= 0) {
                return 'Enter an amount greater than zero';
              }

              return null;
            },
          ),

          const SizedBox(height: 24),

          // Description
          TextFormField(
            controller: _titleController,
            enabled: !_saving,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: 'Description',
              hintText: switch (_type) {
                TransactionType.expense => 'e.g. Lunch at college',
                TransactionType.income => 'e.g. Monthly allowance',
                TransactionType.transfer => 'e.g. Cash withdrawal',
              },
              border: const OutlineInputBorder(),
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Enter a description';
              }

              return null;
            },
          ),

          const SizedBox(height: 20),

          // Source account
          _accountSelector(
            label: isTransfer ? 'From account' : 'Account',
            accounts: accounts,
            selectedId: _accountId,
            onChanged: (id) {
              setState(() {
                _accountId = id;

                if (_destinationAccountId == id) {
                  _destinationAccountId = null;
                }
              });
            },
          ),

          const SizedBox(height: 20),

          // Transfer destination or category
          if (isTransfer) ...[
            if (!canTransfer)
              Text(
                'You need at least two accounts '
                'to make a transfer.',
                style: AppTypography.body.copyWith(color: colors.error),
              )
            else
              _accountSelector(
                label: 'To account',
                accounts: accounts
                    .where((item) => item.account.id != _accountId)
                    .toList(),
                selectedId: _destinationAccountId,
                onChanged: (id) {
                  setState(() => _destinationAccountId = id);
                },
              ),
          ] else
            _categorySelector(),

          const SizedBox(height: 24),

          // Date
          OutlinedButton.icon(
            onPressed: _saving ? null : _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 18),
            label: Text(
              DateUtils.isSameDay(_occurredAt, DateTime.now())
                  ? 'Today'
                  : DateFormat('dd MMM yyyy').format(_occurredAt),
            ),
          ),

          const SizedBox(height: 16),

          // Optional note
          TextFormField(
            controller: _noteController,
            enabled: !_saving,
            maxLines: 2,
            maxLength: 500,
            decoration: const InputDecoration(
              labelText: 'Note (optional)',
              border: OutlineInputBorder(),
              counterText: '',
            ),
          ),

          const SizedBox(height: 28),

          // Save
          SizedBox(
            width: double.infinity,
            height: 56,
            child: FilledButton(
              onPressed: _saving || (isTransfer && !canTransfer) ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(
                      _isEditing
                          ? 'Save changes'
                          : 'Save ${_type.label.toLowerCase()}',
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accountSelector({
    required String label,
    required List<AccountSummary> accounts,
    required String? selectedId,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.subtitle),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in accounts)
              ChoiceChip(
                avatar: Icon(item.account.type.iconData, size: 18),
                label: Text(item.account.name),
                selected: selectedId == item.account.id,
                onSelected: _saving
                    ? null
                    : (_) {
                        onChanged(item.account.id);
                        HapticFeedback.selectionClick();
                      },
              ),
          ],
        ),
      ],
    );
  }

  Widget _categorySelector() {
    final categoryType = _type == TransactionType.expense
        ? CategoryType.expense
        : CategoryType.income;

    final categories = ref.watch(categoriesProvider(categoryType));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: AppTypography.subtitle),
        const SizedBox(height: 12),
        categories.when(
          data: (items) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in items)
                ChoiceChip(
                  avatar: Icon(
                    categoryIcon(category.icon),
                    color: Color(category.color),
                    size: 18,
                  ),
                  label: Text(category.name),
                  selected: _categoryId == category.id,
                  onSelected: _saving
                      ? null
                      : (_) {
                          setState(() => _categoryId = category.id);
                          HapticFeedback.selectionClick();
                        },
                ),
            ],
          ),
          loading: () => const CircularProgressIndicator(),
          error: (_, _) => const Text('Unable to load categories.'),
        ),
      ],
    );
  }
}

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_parser.dart';
import '../transactions/transaction_providers.dart';
import '../transactions/transaction_style.dart';
import 'budget_providers.dart';

class BudgetEditorSheet extends ConsumerStatefulWidget {
  const BudgetEditorSheet({
    super.key,
    required this.year,
    required this.month,
    this.budget,
    this.isCategoryBudget = false,
  });

  final int year;
  final int month;
  final Budget? budget;
  final bool isCategoryBudget;

  @override
  ConsumerState<BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends ConsumerState<BudgetEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  String? _categoryId;
  bool _saving = false;

  bool get _isEditing => widget.budget != null;

  bool get _isCategory =>
      widget.isCategoryBudget || widget.budget?.categoryId != null;

  @override
  void initState() {
    super.initState();

    final budget = widget.budget;

    if (budget != null) {
      _amountController.text = (budget.amountPaise / 100).toStringAsFixed(2);

      _categoryId = budget.categoryId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    if (_isCategory && _categoryId == null) {
      _showError('Please select a category.');
      return;
    }

    final amount = MoneyParser.parsePaise(_amountController.text);

    if (amount == null || amount <= 0) {
      _showError('Enter a valid budget amount.');
      return;
    }

    setState(() => _saving = true);

    try {
      await ref
          .read(budgetRepositoryProvider)
          .setBudget(
            year: widget.year,
            month: widget.month,
            amountPaise: amount,
            categoryId: _isCategory ? _categoryId : null,
          );

      if (!mounted) return;

      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() => _saving = false);
      _showError('Unable to save budget.');
    }
  }

  Future<void> _delete() async {
    if (_saving || widget.budget == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete budget?'),
        content: const Text(
          'Your transactions will not be deleted. '
          'Only this spending limit will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _saving = true);

    try {
      await ref.read(budgetRepositoryProvider).deleteBudget(widget.budget!.id);

      if (!mounted) return;

      HapticFeedback.mediumImpact();
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;

      setState(() => _saving = false);
      _showError('Unable to delete budget.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final period = DateFormat('MMMM yyyy')
        .format(DateTime(widget.year, widget.month));

    final title = _isEditing
        ? 'Edit budget'
        : _isCategory
        ? 'Add category budget'
        : 'Set monthly budget';

    final quickAmounts = _isCategory
        ? [500, 1000, 2000, 3000]
        : [2000, 5000, 10000, 15000];

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTypography.heading),

              const SizedBox(height: 8),

              Text(
                period,
                style: AppTypography.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              if (_isCategory) ...[
                _buildCategorySelector(),
                const SizedBox(height: 24),
              ],

              Center(
                child: Text(
                  'MONTHLY LIMIT',
                  style: AppTypography.label.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _amountController,
                enabled: !_saving,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.center,
                style: AppTypography.balance.copyWith(color: colors.primary),
                decoration: const InputDecoration(
                  hintText: '\u20B90.00',
                  border: InputBorder.none,
                ),
                validator: (value) {
                  final amount = MoneyParser.parsePaise(value ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Enter a positive amount';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),

              Text(
                'QUICK AMOUNTS',
                style: AppTypography.label.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final amount in quickAmounts)
                    ActionChip(
                      label: Text(
                        '\u20B9${NumberFormat.decimalPattern('en_IN').format(amount)}',
                      ),
                      onPressed: _saving
                          ? null
                          : () {
                              HapticFeedback.selectionClick();
                              _amountController.text = amount.toString();
                            },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, color: colors.primary, size: 20),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        _isCategory
                            ? 'Category budgets help you '
                                  'control specific spending '
                                  'habits within your overall '
                                  'monthly budget.'
                            : 'Worth uses your monthly budget '
                                  'and liquid balance to '
                                  'estimate your daily '
                                  'safe-to-spend amount.',
                        style: AppTypography.body,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Save budget'),
                ),
              ),

              if (_isEditing) ...[
                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _saving ? null : _delete,
                    icon: Icon(Icons.delete_outline, color: colors.error),
                    label: Text(
                      'Delete budget',
                      style: TextStyle(color: colors.error),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategorySelector() {
    final categories = ref.watch(categoriesProvider(CategoryType.expense));

    final existingBudgets = ref.watch(
      budgetsProvider((year: widget.year, month: widget.month)),
    );

    return categories.when(
      data: (items) => existingBudgets.when(
        data: (budgets) {
          final existingIds = budgets
              .map((budget) => budget.categoryId)
              .toSet();

          final available = items.where((category) {
            if (_isEditing) {
              return category.id == _categoryId;
            }

            return !existingIds.contains(category.id);
          }).toList();

          if (available.isEmpty) {
            return const Text('No additional expense categories available.');
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Category', style: AppTypography.subtitle),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in available)
                    ChoiceChip(
                      avatar: Icon(
                        categoryIcon(category.icon),
                        color: Color(category.color),
                        size: 18,
                      ),
                      label: Text(category.name),
                      selected: _categoryId == category.id,
                      onSelected: _isEditing || _saving
                          ? null
                          : (selected) {
                              HapticFeedback.selectionClick();

                              setState(() {
                                _categoryId = selected ? category.id : null;
                              });
                            },
                    ),
                ],
              ),
            ],
          );
        },
        loading: () => const CircularProgressIndicator(),
        error: (_, _) => const Text('Unable to load existing budgets.'),
      ),
      loading: () => const CircularProgressIndicator(),
      error: (_, _) => const Text('Unable to load categories.'),
    );
  }
}

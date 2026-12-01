import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/tables.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/money_parser.dart';
import '../../shared/widgets/glass_container.dart';

import 'goal_providers.dart';
import 'goal_summary.dart';

class GoalContributionSheet extends ConsumerStatefulWidget {
  const GoalContributionSheet({
    super.key,
    required this.summary,
    this.initialType = GoalContributionType.deposit,
  });

  final GoalSummary summary;
  final GoalContributionType initialType;

  @override
  ConsumerState<GoalContributionSheet> createState() =>
      _GoalContributionSheetState();
}

class _GoalContributionSheetState extends ConsumerState<GoalContributionSheet> {
  final _formKey = GlobalKey<FormState>();

  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late GoalContributionType _type;

  bool _saving = false;

  bool get _isDeposit => _type == GoalContributionType.deposit;

  @override
  void initState() {
    super.initState();

    _type = widget.initialType;
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();

    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    final amount = MoneyParser.parsePaise(_amountController.text);

    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);

    try {
      await ref
          .read(goalRepositoryProvider)
          .addContribution(
            goalId: widget.summary.goal.id,
            amountPaise: amount,
            type: _type,
            note: _noteController.text,
          );

      if (!mounted) return;

      HapticFeedback.mediumImpact();

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error is ArgumentError
                ? error.message.toString()
                : 'Unable to update savings.',
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final available = ref.watch(unreservedBalanceProvider);

    final goals = ref.watch(goalsProvider);

    var summary = widget.summary;

    for (final goal in goals.asData?.value ?? <GoalSummary>[]) {
      if (goal.goal.id == summary.goal.id) {
        summary = goal;
        break;
      }
    }

    final amount = MoneyParser.parsePaise(_amountController.text) ?? 0;

    final projectedSavings =
        summary.savedPaise + (_isDeposit ? amount : -amount);

    final maxAmount = _isDeposit ? available.asData?.value : summary.savedPaise;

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
              const Text('Manage savings', style: AppTypography.heading),

              const SizedBox(height: 6),

              Text(
                summary.goal.name,
                style: AppTypography.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Add savings'),
                      selected: _isDeposit,
                      onSelected: _saving
                          ? null
                          : (_) {
                              setState(() {
                                _type = GoalContributionType.deposit;
                              });
                            },
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Withdraw'),
                      selected: !_isDeposit,
                      onSelected: _saving
                          ? null
                          : (_) {
                              setState(() {
                                _type = GoalContributionType.withdrawal;
                              });
                            },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (_) => setState(() {}),
                style: AppTypography.heading,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\u20B9 ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final parsed = MoneyParser.parsePaise(value ?? '');

                  if (parsed == null || parsed <= 0) {
                    return 'Enter a valid amount.';
                  }

                  if (maxAmount == null) {
                    return 'Available funds are not ready.';
                  }

                  if (parsed > maxAmount) {
                    return _isDeposit
                        ? 'Insufficient unreserved funds.'
                        : 'Amount exceeds goal savings.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final value in [100, 500, 1000, 2000])
                    ActionChip(
                      label: Text('\u20B9$value'),
                      onPressed: () {
                        setState(() {
                          _amountController.text = '$value';
                        });
                      },
                    ),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                maxAmount == null
                    ? 'Checking available funds...'
                    : '${_isDeposit ? "Available to reserve" : "Available to withdraw"}: '
                          '${CurrencyFormatter.format(maxAmount < 0 ? 0 : maxAmount)}',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 20),

              GlassContainer(
                radius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _amountRow(
                      'Current savings',
                      summary.savedPaise,
                      colors.onSurface,
                    ),

                    const SizedBox(height: 16),

                    const Divider(),

                    const SizedBox(height: 12),

                    _amountRow(
                      'After this change',
                      projectedSavings,
                      projectedSavings < 0 ? AppColors.expense : accent,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: _noteController,
                maxLength: 300,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 12),

              Text(
                _isDeposit
                    ? 'This reserves money for your goal '
                          'without recording an expense.'
                    : 'This releases reserved savings '
                          'back into your available funds.',
                style: AppTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving || maxAmount == null ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _isDeposit
                              ? 'Confirm contribution'
                              : 'Confirm withdrawal',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _amountRow(String label, int amount, Color color) {
    return Row(
      children: [
        Expanded(child: Text(label, style: AppTypography.caption)),

        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              CurrencyFormatter.format(amount),
              style: AppTypography.title.copyWith(color: color),
            ),
          ),
        ),
      ],
    );
  }
}

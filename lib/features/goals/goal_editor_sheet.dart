import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/money_parser.dart';
import 'goal_providers.dart';
import 'goal_style.dart';

class GoalEditorSheet extends ConsumerStatefulWidget {
  const GoalEditorSheet({super.key, this.goal});

  final SavingsGoal? goal;

  @override
  ConsumerState<GoalEditorSheet> createState() => _GoalEditorSheetState();
}

class _GoalEditorSheetState extends ConsumerState<GoalEditorSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _amountController;
  late final TextEditingController _descriptionController;

  late GoalStyle _style;

  DateTime? _targetDate;

  bool _saving = false;

  bool get _isEditing => widget.goal != null;

  @override
  void initState() {
    super.initState();

    final goal = widget.goal;

    _nameController = TextEditingController(text: goal?.name ?? '');

    _amountController = TextEditingController(
      text: goal == null ? '' : (goal.targetPaise / 100).toStringAsFixed(2),
    );

    _descriptionController = TextEditingController(
      text: goal?.description ?? '',
    );

    _style = GoalStyle.fromId(goal?.icon ?? 'savings');

    _targetDate = goal?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _descriptionController.dispose();

    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final today = DateTime(now.year, now.month, now.day);

    final initialDate = _targetDate != null && !_targetDate!.isBefore(today)
        ? _targetDate!
        : today.add(const Duration(days: 30));

    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: today,
      lastDate: DateTime(now.year + 50, 12, 31),
    );

    if (selected != null && mounted) {
      setState(() => _targetDate = selected);
    }
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    final amount = MoneyParser.parsePaise(_amountController.text);

    if (amount == null || amount <= 0) return;

    setState(() => _saving = true);

    try {
      final repository = ref.read(goalRepositoryProvider);

      if (_isEditing) {
        await repository.updateGoal(
          id: widget.goal!.id,
          name: _nameController.text,
          targetPaise: amount,
          description: _descriptionController.text,
          targetDate: _targetDate,
          color: _style.color.toARGB32(),
          icon: _style.id,
        );
      } else {
        await repository.createGoal(
          name: _nameController.text,
          targetPaise: amount,
          description: _descriptionController.text,
          targetDate: _targetDate,
          color: _style.color.toARGB32(),
          icon: _style.id,
        );
      }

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
                : 'Unable to save goal.',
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
              Text(
                _isEditing ? 'Edit goal' : 'New savings goal',
                style: AppTypography.heading,
              ),

              const SizedBox(height: 8),

              Text(
                'Give your savings a purpose.',
                style: AppTypography.body.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 28),

              TextFormField(
                controller: _nameController,
                maxLength: 100,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Goal name',
                  hintText: 'e.g. New laptop',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a goal name.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Target amount',
                  prefixText: '\u20B9 ',
                  hintText: '0.00',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  final amount = MoneyParser.parsePaise(value ?? '');

                  if (amount == null || amount <= 0) {
                    return 'Enter a valid positive amount.';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              const Text('Choose a category', style: AppTypography.subtitle),

              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final style in GoalStyle.options)
                    ChoiceChip(
                      avatar: Icon(style.icon, size: 18, color: style.color),
                      label: Text(style.label),
                      selected: _style.id == style.id,
                      onSelected: (_) {
                        HapticFeedback.selectionClick();

                        setState(() => _style = style);
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),

              const Text('Target date', style: AppTypography.subtitle),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickDate,
                      icon: const Icon(Icons.calendar_today_outlined),
                      label: Text(
                        _targetDate == null
                            ? 'Choose a deadline'
                            : DateFormat('dd MMM yyyy').format(_targetDate!),
                      ),
                    ),
                  ),

                  if (_targetDate != null)
                    IconButton(
                      tooltip: 'Remove deadline',
                      onPressed: () {
                        setState(() => _targetDate = null);
                      },
                      icon: const Icon(Icons.close),
                    ),
                ],
              ),

              const SizedBox(height: 24),

              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                maxLength: 500,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  hintText: 'Why are you saving for this?',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(_isEditing ? 'Save changes' : 'Create goal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

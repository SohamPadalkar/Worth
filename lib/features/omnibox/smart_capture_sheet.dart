import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/currency_formatter.dart';
import '../../shared/widgets/glass_container.dart';

import '../transactions/transaction_style.dart';

import 'transaction_draft.dart';
import 'transaction_parser.dart';

class SmartCaptureSheet extends StatefulWidget {
  const SmartCaptureSheet({super.key});

  @override
  State<SmartCaptureSheet> createState() => _SmartCaptureSheetState();
}

class _SmartCaptureSheetState extends State<SmartCaptureSheet> {
  final _controller = TextEditingController();

  static const _examples = [
    'Spent 120 on lunch',
    'Paid 80 for train',
    'Received 5000 allowance',
    'Coffee 45 yesterday',
    'Netflix 199',
    'Transferred 1000 from bank to cash',
  ];

  TransactionDraft? get _draft {
    final text = _controller.text.trim();

    if (text.isEmpty) return null;

    return TransactionParser.parse(text);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _continue() {
    final draft = _draft;

    if (draft == null) return;

    HapticFeedback.selectionClick();

    Navigator.of(context).pop(draft);
  }

  void _manualEntry() {
    HapticFeedback.selectionClick();

    Navigator.of(context).pop(TransactionParser.parse(''));
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final dark = Theme.of(context).brightness == Brightness.dark;

    final accent = dark ? AppColors.mint : AppColors.forest;

    final draft = _draft;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          8,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(Icons.auto_awesome_rounded, color: accent),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Text('Quick capture.', style: AppTypography.heading),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'Tell Worth what happened.',
              style: AppTypography.body.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 24),

            TextField(
              controller: _controller,
              autofocus: true,
              minLines: 2,
              maxLines: 4,
              maxLength: 300,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Spent 120 on lunch yesterday...',
                filled: true,
                fillColor: colors.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              style: AppTypography.subtitle,
            ),

            if (draft != null) ...[
              const SizedBox(height: 12),

              _preview(context, draft, accent),

              const SizedBox(height: 20),
            ] else ...[
              const SizedBox(height: 12),

              Text(
                'TRY SAYING',
                style: AppTypography.label.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final example in _examples)
                    ActionChip(
                      label: Text(example),
                      onPressed: () {
                        HapticFeedback.selectionClick();

                        setState(() {
                          _controller.text = example;

                          _controller.selection = TextSelection.collapsed(
                            offset: example.length,
                          );
                        });
                      },
                    ),
                ],
              ),

              const SizedBox(height: 24),
            ],

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: draft == null ? null : _continue,
                icon: const Icon(Icons.arrow_forward_rounded),
                label: const Text('Review transaction'),
              ),
            ),

            const SizedBox(height: 8),

            Center(
              child: TextButton(
                onPressed: _manualEntry,
                child: const Text('Enter manually instead'),
              ),
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: colors.onSurfaceVariant,
                ),

                const SizedBox(width: 8),

                Text(
                  'Processed privately on your device',
                  style: AppTypography.caption.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(BuildContext context, TransactionDraft draft, Color accent) {
    final colors = Theme.of(context).colorScheme;

    final transactionColor = draft.type.accentColor;

    return GlassContainer(
      radius: 24,
      glowColor: accent,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(draft.type.iconData, color: transactionColor),

              const SizedBox(width: 10),

              Text(
                'SUGGESTED TRANSACTION',
                style: AppTypography.label.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          Text(
            draft.hasValidAmount
                ? CurrencyFormatter.format(draft.amountPaise!)
                : 'Amount needed',
            style: AppTypography.heading.copyWith(
              color: draft.hasValidAmount
                  ? transactionColor
                  : AppColors.warning,
            ),
          ),

          const SizedBox(height: 8),

          Text(draft.title, style: AppTypography.title),

          const SizedBox(height: 16),

          const Divider(),

          const SizedBox(height: 12),

          _detail(context, 'Type', draft.type.label),

          if (draft.suggestedCategoryId != null) ...[
            const SizedBox(height: 12),

            _detail(
              context,
              'Suggested category',
              _categoryLabel(draft.suggestedCategoryId!),
            ),
          ],

          const SizedBox(height: 12),

          _detail(
            context,
            'Date',
            '${draft.occurredAt.day}/'
                '${draft.occurredAt.month}/'
                '${draft.occurredAt.year}',
          ),

          if (draft.accountHint != null) ...[
            const SizedBox(height: 12),

            _detail(context, 'Account hint', draft.accountHint!),
          ],

          if (draft.destinationAccountHint != null) ...[
            const SizedBox(height: 12),

            _detail(context, 'Destination hint', draft.destinationAccountHint!),
          ],

          const SizedBox(height: 16),

          Text(
            'Review all details before saving.',
            style: AppTypography.caption.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _categoryLabel(String id) {
    return id
        .split('_')
        .map(
          (word) =>
              word.isEmpty ? word : word[0].toUpperCase() + word.substring(1),
        )
        .join(' ');
  }

  Widget _detail(BuildContext context, String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.caption.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.body,
          ),
        ),
      ],
    );
  }
}

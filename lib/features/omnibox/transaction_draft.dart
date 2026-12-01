import '../../core/database/tables.dart';

class TransactionDraft {
  const TransactionDraft({
    required this.originalText,
    required this.title,
    required this.type,
    required this.amountPaise,
    required this.occurredAt,
    this.suggestedCategoryId,
    this.accountHint,
    this.destinationAccountHint,
  });

  final String originalText;
  final String title;

  final TransactionType type;

  final int? amountPaise;

  final DateTime occurredAt;

  final String? suggestedCategoryId;
  final String? accountHint;
  final String? destinationAccountHint;

  bool get hasValidAmount => amountPaise != null && amountPaise! > 0;

  bool get isTransfer => type == TransactionType.transfer;
}

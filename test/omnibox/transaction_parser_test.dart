import 'package:flutter_test/flutter_test.dart';

import 'package:worth/core/database/tables.dart';
import 'package:worth/features/omnibox/transaction_parser.dart';

void main() {
  final now = DateTime(2026, 12, 1, 14, 30);

  group('Transaction parser', () {
    test('Parses food expense', () {
      final draft = TransactionParser.parse('Spent 120 on lunch', now: now);

      expect(draft.amountPaise, 12000);
      expect(draft.type, TransactionType.expense);
      expect(draft.title, 'Lunch');
      expect(draft.suggestedCategoryId, 'food');
    });

    test('Parses transport expense', () {
      final draft = TransactionParser.parse('Paid 80 for train');

      expect(draft.amountPaise, 8000);
      expect(draft.suggestedCategoryId, 'transport');
    });

    test('Parses allowance income', () {
      final draft = TransactionParser.parse('Received 5000 allowance');

      expect(draft.amountPaise, 500000);
      expect(draft.type, TransactionType.income);
      expect(draft.suggestedCategoryId, 'allowance');
    });

    test('Parses amount at end', () {
      final draft = TransactionParser.parse('Bought headphones for 2500');

      expect(draft.amountPaise, 250000);
      expect(draft.title, 'Headphones');
      expect(draft.suggestedCategoryId, 'shopping');
    });

    test('Parses decimal amount', () {
      final draft = TransactionParser.parse('Coffee 45.50');

      expect(draft.amountPaise, 4550);
    });

    test('Parses currency symbol and commas', () {
      final draft = TransactionParser.parse('Received ₹1,500 freelance');

      expect(draft.amountPaise, 150000);
      expect(draft.type, TransactionType.income);
    });

    test('Parses yesterday across month boundary', () {
      final draft = TransactionParser.parse('Coffee 45 yesterday', now: now);

      expect(draft.occurredAt, DateTime(2026, 11, 30, 14, 30));
    });

    test('Parses relative date', () {
      final draft = TransactionParser.parse(
        'Spent 120 on lunch 3 days ago',
        now: now,
      );

      expect(draft.amountPaise, 12000);

      expect(draft.occurredAt, DateTime(2026, 11, 28, 14, 30));
    });

    test('Parses transfer account hints', () {
      final draft = TransactionParser.parse(
        'Transferred 1000 from bank to cash',
      );

      expect(draft.type, TransactionType.transfer);
      expect(draft.amountPaise, 100000);
      expect(draft.accountHint, 'bank');
      expect(draft.destinationAccountHint, 'cash');
      expect(draft.suggestedCategoryId, isNull);
    });

    test('Handles missing amount', () {
      final draft = TransactionParser.parse('Bought lunch');

      expect(draft.hasValidAmount, isFalse);
    });

    test('Does not guess ambiguous amounts', () {
      final draft = TransactionParser.parse('Bought 2 coffees for 120');

      expect(draft.amountPaise, isNull);
    });

    test('Rejects zero as valid amount', () {
      final draft = TransactionParser.parse('Spent 0 on lunch');

      expect(draft.hasValidAmount, isFalse);
    });

    test('Detects subscription category', () {
      final draft = TransactionParser.parse('Netflix 199');

      expect(draft.suggestedCategoryId, 'subscriptions');
    });

    test('Extracts source account hint', () {
      final draft = TransactionParser.parse('Paid 100 for lunch using cash');

      expect(draft.accountHint, 'cash');
      expect(draft.title, 'Lunch');
    });
  });
}

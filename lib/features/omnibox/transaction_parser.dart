import '../../core/database/tables.dart';
import '../../core/utils/money_parser.dart';

import 'category_detector.dart';
import 'transaction_draft.dart';

class TransactionParser {
  TransactionParser._();

  static final _numberPattern = RegExp(
    r'(?<![\w.,])'
    r'(\d{1,3}(?:,\d{2,3})+|\d+)'
    r'(?:\.\d{1,2})?'
    r'(?![\w.,])',
  );

  static final _currencyPattern = RegExp(
    r'(?:₹|rs\.?|inr)\s*'
    r'(\d[\d,]*(?:\.\d{1,2})?)'
    r'(?![\d.,])',
    caseSensitive: false,
  );

  static TransactionDraft parse(String input, {DateTime? now}) {
    final reference = now ?? DateTime.now();

    final text = input.trim().replaceAll(RegExp(r'\s+'), ' ');

    final type = _detectType(text);

    final occurredAt = _detectDate(text, reference);

    final withoutDate = _removeDateWords(text);

    final amountMatch = _findAmount(withoutDate);

    final amountPaise = amountMatch == null
        ? null
        : MoneyParser.parsePaise(amountMatch.amount.replaceAll(',', ''));

    final accountHints = _detectAccounts(withoutDate, type);

    final title = _extractTitle(withoutDate, amountMatch, type);

    return TransactionDraft(
      originalText: input,
      title: title,
      type: type,
      amountPaise: amountPaise,
      occurredAt: occurredAt,
      suggestedCategoryId: CategoryDetector.detect(title, type),
      accountHint: accountHints.source,
      destinationAccountHint: accountHints.destination,
    );
  }

  // --------------------------------------------------
  // TRANSACTION TYPE
  // --------------------------------------------------

  static TransactionType _detectType(String text) {
    final normalized = text.toLowerCase();

    if (RegExp(
      r'^(transferred?|transfer|moved|withdrew|'
      r'withdraw|deposited|deposit)\b',
    ).hasMatch(normalized)) {
      return TransactionType.transfer;
    }

    if (RegExp(
      r'^(received|receive|earned|earn|'
      r'got|credited|income|salary|refund|'
      r'allowance|stipend)\b',
    ).hasMatch(normalized)) {
      return TransactionType.income;
    }

    return TransactionType.expense;
  }

  // --------------------------------------------------
  // DATE
  // --------------------------------------------------

  static DateTime _detectDate(String text, DateTime now) {
    final normalized = text.toLowerCase();

    var daysAgo = 0;

    if (RegExp(r'\bday before yesterday\b').hasMatch(normalized)) {
      daysAgo = 2;
    } else if (RegExp(r'\byesterday\b').hasMatch(normalized)) {
      daysAgo = 1;
    } else {
      final match = RegExp(r'\b(\d{1,3})\s+days?\s+ago\b')
          .firstMatch(normalized);

      if (match != null) {
        daysAgo = int.tryParse(match.group(1)!) ?? 0;
      }
    }

    return DateTime(
      now.year,
      now.month,
      now.day - daysAgo,
      now.hour,
      now.minute,
      now.second,
    );
  }

  static String _removeDateWords(String text) {
    return text
        .replaceAll(
          RegExp(
            r'\bday before yesterday\b|'
            r'\byesterday\b|'
            r'\btoday\b|'
            r'\b\d{1,3}\s+days?\s+ago\b',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  // --------------------------------------------------
  // AMOUNT
  // --------------------------------------------------

  static _AmountMatch? _findAmount(String text) {
    final currencyMatches = _currencyPattern.allMatches(text).toList();

    if (currencyMatches.length == 1) {
      final match = currencyMatches.first;

      return _AmountMatch(
        amount: match.group(1)!,
        start: match.start,
        end: match.end,
      );
    }

    if (currencyMatches.length > 1) {
      return null;
    }

    final matches = _numberPattern.allMatches(text).toList();

    // Multiple numbers are ambiguous.
    // Ask the user to enter the amount manually.
    if (matches.length != 1) {
      return null;
    }

    final match = matches.first;

    return _AmountMatch(
      amount: match.group(0)!,
      start: match.start,
      end: match.end,
    );
  }

  // --------------------------------------------------
  // ACCOUNT HINTS
  // --------------------------------------------------

  static ({String? source, String? destination}) _detectAccounts(
    String text,
    TransactionType type,
  ) {
    if (type == TransactionType.transfer) {
      final match = RegExp(
        r'\bfrom\s+(.+?)\s+to\s+(.+)$',
        caseSensitive: false,
      ).firstMatch(text);

      if (match != null) {
        return (
          source: match.group(1)?.trim(),
          destination: match.group(2)?.trim(),
        );
      }
    }

    final match = RegExp(
      r'\b(?:using|via|from)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(text);

    return (source: match?.group(1)?.trim(), destination: null);
  }

  // --------------------------------------------------
  // TITLE
  // --------------------------------------------------

  static String _extractTitle(
    String text,
    _AmountMatch? amount,
    TransactionType type,
  ) {
    if (type == TransactionType.transfer) {
      return 'Transfer';
    }

    var result = text;

    if (amount != null) {
      result = result.replaceRange(amount.start, amount.end, ' ');
    }

    result = result.replaceFirst(
      RegExp(
        r'^(spent|spend|paid|pay|bought|buy|'
        r'purchased|purchase|received|receive|'
        r'earned|earn|got|credited|expense|income)\b',
        caseSensitive: false,
      ),
      '',
    );

    result = result.replaceFirst(
      RegExp(r'\b(?:using|via|from)\s+.+$', caseSensitive: false),
      '',
    );

    result = result.trim();

    result = result.replaceFirst(
      RegExp(r'^(on|for|at|of)\s+', caseSensitive: false),
      '',
    );

    result = result.replaceFirst(
      RegExp(r'\s+(on|for|at|of|rupees|rs\.?|inr)$', caseSensitive: false),
      '',
    );

    result = result.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (result.isEmpty) {
      return type == TransactionType.income ? 'Income' : 'Expense';
    }

    result = result[0].toUpperCase() + result.substring(1);

    if (result.length > 200) {
      result = result.substring(0, 200);
    }

    return result;
  }
}

class _AmountMatch {
  const _AmountMatch({
    required this.amount,
    required this.start,
    required this.end,
  });

  final String amount;
  final int start;
  final int end;
}

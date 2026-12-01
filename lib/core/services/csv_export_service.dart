import '../database/app_database.dart';
import '../database/tables.dart';

class CsvExportService {
  CsvExportService(this._db);

  final AppDatabase _db;

  Future<String> exportTransactions() async {
    return _db.transaction(() async {
      final accounts = await _db.select(_db.accounts).get();

      final categories = await _db.select(_db.categories).get();

      final transactions = await _db.select(_db.transactions).get();

      final accountNames = {
        for (final account in accounts) account.id: account.name,
      };

      final categoryNames = {
        for (final category in categories) category.id: category.name,
      };

      transactions.sort((a, b) => b.occurredAt.compareTo(a.occurredAt));

      final rows = <List<String>>[
        [
          'Date',
          'Type',
          'Description',
          'Amount (INR)',
          'Net cash flow (INR)',
          'Account',
          'Destination account',
          'Category',
          'Note',
        ],
      ];

      for (final transaction in transactions) {
        final signedAmount = switch (transaction.type) {
          TransactionType.expense => -transaction.amountPaise,
          TransactionType.income => transaction.amountPaise,
          TransactionType.transfer => 0,
        };

        rows.add([
          transaction.occurredAt.toLocal().toIso8601String(),
          transaction.type.name,
          _safeText(transaction.title),
          _formatMoney(transaction.amountPaise),
          _formatMoney(signedAmount),
          _safeText(accountNames[transaction.accountId] ?? ''),
          _safeText(accountNames[transaction.destinationAccountId] ?? ''),
          _safeText(categoryNames[transaction.categoryId] ?? ''),
          _safeText(transaction.note ?? ''),
        ]);
      }

      return '\uFEFF${rows.map((row) => row.map(_escape).join(',')).join('\r\n')}';
    });
  }

  String _formatMoney(int paise) {
    final absolute = paise.abs();

    final rupees = absolute ~/ 100;
    final remainder = absolute % 100;

    final sign = paise < 0 ? '-' : '';

    return '$sign$rupees.'
        '${remainder.toString().padLeft(2, '0')}';
  }

  String _safeText(String value) {
    // Prevent user-entered text from being interpreted
    // as spreadsheet formulas.
    if (RegExp(r'^\s*[=+\-@]|^[\t\r\n]').hasMatch(value)) {
      return "'$value";
    }

    return value;
  }

  String _escape(String value) {
    return '"${value.replaceAll('"', '""')}"';
  }
}

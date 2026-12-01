import 'dart:convert';

import '../database/app_database.dart';

class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  static const int backupVersion = 1;

  Future<String> createBackup() async {
    return _db.transaction(() async {
      final accounts = await _db.select(_db.accounts).get();

      final categories = await _db.select(_db.categories).get();

      final transactions = await _db.select(_db.transactions).get();

      final budgets = await _db.select(_db.budgets).get();

      final goals = await _db.select(_db.savingsGoals).get();

      final contributions = await _db.select(_db.goalContributions).get();

      final backup = {
        'application': 'worth',
        'backupVersion': backupVersion,
        'schemaVersion': _db.schemaVersion,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
        'currency': 'INR',
        'data': {
          'accounts': accounts.map((item) => item.toJson()).toList(),
          'categories': categories.map((item) => item.toJson()).toList(),
          'transactions': transactions.map((item) => item.toJson()).toList(),
          'budgets': budgets.map((item) => item.toJson()).toList(),
          'savingsGoals': goals.map((item) => item.toJson()).toList(),
          'goalContributions': contributions
              .map((item) => item.toJson())
              .toList(),
        },
      };

      return const JsonEncoder.withIndent('  ').convert(backup);
    });
  }

  Map<String, dynamic> _decode(String content) {
    final decoded = jsonDecode(content);

    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Invalid backup file.');
    }

    if (decoded['application'] != 'worth') {
      throw const FormatException('This is not a Worth backup.');
    }

    if (decoded['backupVersion'] != backupVersion) {
      throw const FormatException('Unsupported backup version.');
    }

    if (decoded['schemaVersion'] != _db.schemaVersion) {
      throw const FormatException('Incompatible database version.');
    }

    if (decoded['currency'] != 'INR') {
      throw const FormatException('Unsupported backup currency.');
    }

    final data = decoded['data'];

    if (data is! Map<String, dynamic>) {
      throw const FormatException('Backup data is missing.');
    }

    const requiredTables = [
      'accounts',
      'categories',
      'transactions',
      'budgets',
      'savingsGoals',
      'goalContributions',
    ];

    for (final table in requiredTables) {
      if (data[table] is! List) {
        throw FormatException('Missing or invalid table: $table');
      }
    }

    return decoded;
  }

  List<Map<String, dynamic>> _rows(Map<String, dynamic> data, String table) {
    return (data[table] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  BackupPreview inspectBackup(String content) {
    final decoded = _decode(content);

    final data = decoded['data'] as Map<String, dynamic>;

    return BackupPreview(
      createdAt: DateTime.parse(decoded['createdAt'] as String).toLocal(),
      accountCount: (data['accounts'] as List).length,
      transactionCount: (data['transactions'] as List).length,
      budgetCount: (data['budgets'] as List).length,
      goalCount: (data['savingsGoals'] as List).length,
    );
  }

  Future<void> restoreBackup(String content) async {
    final decoded = _decode(content);

    final data = decoded['data'] as Map<String, dynamic>;

    // Deserialize everything before modifying the database.
    final accounts = _rows(
      data,
      'accounts',
    ).map((row) => Account.fromJson(row)).toList();

    final categories = _rows(
      data,
      'categories',
    ).map((row) => Category.fromJson(row)).toList();

    final transactions = _rows(
      data,
      'transactions',
    ).map((row) => Transaction.fromJson(row)).toList();

    final budgets = _rows(
      data,
      'budgets',
    ).map((row) => Budget.fromJson(row)).toList();

    final goals = _rows(
      data,
      'savingsGoals',
    ).map((row) => SavingsGoal.fromJson(row)).toList();

    final contributions = _rows(
      data,
      'goalContributions',
    ).map((row) => GoalContribution.fromJson(row)).toList();

    await _db.transaction(() async {
      // Delete children before their parent records.
      await _db.delete(_db.goalContributions).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.savingsGoals).go();
      await _db.delete(_db.categories).go();
      await _db.delete(_db.accounts).go();

      // Restore parents before dependent records.
      await _db.batch((batch) {
        batch.insertAll(_db.accounts, accounts);
        batch.insertAll(_db.categories, categories);
        batch.insertAll(_db.savingsGoals, goals);
        batch.insertAll(_db.transactions, transactions);
        batch.insertAll(_db.budgets, budgets);
        batch.insertAll(_db.goalContributions, contributions);
      });

      final violations = await _db
          .customSelect('PRAGMA foreign_key_check')
          .get();

      if (violations.isNotEmpty) {
        throw const FormatException(
          'Backup contains invalid record references.',
        );
      }
    });
  }
}

class BackupPreview {
  const BackupPreview({
    required this.createdAt,
    required this.accountCount,
    required this.transactionCount,
    required this.budgetCount,
    required this.goalCount,
  });

  final DateTime createdAt;

  final int accountCount;
  final int transactionCount;
  final int budgetCount;
  final int goalCount;
}

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';

class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;

  static const _uuid = Uuid();

  Stream<List<Transaction>> watchTransactions() {
    return (_db.select(_db.transactions)..orderBy([
          (t) => OrderingTerm.desc(t.occurredAt),
          (t) => OrderingTerm.desc(t.createdAt),
        ]))
        .watch();
  }

  Stream<List<Category>> watchCategories(CategoryType type) {
    return (_db.select(_db.categories)
          ..where((c) => c.type.equals(type.index) & c.isArchived.equals(false))
          ..orderBy([(c) => OrderingTerm.asc(c.name)]))
        .watch();
  }

  Future<void> createTransaction({
    required String accountId,
    required TransactionType type,
    required int amountPaise,
    required String title,
    required DateTime occurredAt,
    String? categoryId,
    String? destinationAccountId,
    String? note,
    String? transactionId,
  }) async {
    final cleanTitle = title.trim();

    if (amountPaise <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }

    if (cleanTitle.isEmpty || cleanTitle.length > 200) {
      throw ArgumentError('Invalid transaction title');
    }

    if (occurredAt.isAfter(DateTime.now())) {
      throw ArgumentError('Future transactions are not supported yet');
    }

    await _db.transaction(() async {
      await _validateAccount(accountId);

      if (type == TransactionType.transfer) {
        if (destinationAccountId == null) {
          throw ArgumentError('Destination account is required');
        }

        if (accountId == destinationAccountId) {
          throw ArgumentError('Cannot transfer to the same account');
        }

        if (categoryId != null) {
          throw ArgumentError('Transfers cannot have categories');
        }

        await _validateAccount(destinationAccountId);
      } else {
        if (destinationAccountId != null) {
          throw ArgumentError('Only transfers have destination accounts');
        }

        if (categoryId == null) {
          throw ArgumentError('A category is required');
        }

        final category = await (_db.select(
          _db.categories,
        )..where((c) => c.id.equals(categoryId))).getSingleOrNull();

        if (category == null || category.isArchived) {
          throw ArgumentError('Invalid category');
        }

        final expectedType = type == TransactionType.expense
            ? CategoryType.expense
            : CategoryType.income;

        if (category.type != expectedType) {
          throw ArgumentError('Category does not match transaction type');
        }
      }

      final cleanNote = note?.trim();

      if (transactionId == null) {
        await _db
            .into(_db.transactions)
            .insert(
              TransactionsCompanion.insert(
                id: _uuid.v4(),
                accountId: accountId,
                categoryId: Value(categoryId),
                destinationAccountId: Value(destinationAccountId),
                amountPaise: amountPaise,
                type: type,
                title: cleanTitle,
                occurredAt: occurredAt,
                note: Value(
                  cleanNote == null || cleanNote.isEmpty ? null : cleanNote,
                ),
              ),
            );
      } else {
        final updated =
            await (_db.update(
              _db.transactions,
            )..where((t) => t.id.equals(transactionId))).write(
              TransactionsCompanion(
                accountId: Value(accountId),
                categoryId: Value(categoryId),
                destinationAccountId: Value(destinationAccountId),
                amountPaise: Value(amountPaise),
                type: Value(type),
                title: Value(cleanTitle),
                occurredAt: Value(occurredAt),
                updatedAt: Value(DateTime.now()),
                note: Value(
                  cleanNote == null || cleanNote.isEmpty ? null : cleanNote,
                ),
              ),
            );

        if (updated == 0) {
          throw ArgumentError('Transaction not found');
        }
      }
    });
  }

  Future<void> _validateAccount(String id) async {
    final account = await (_db.select(
      _db.accounts,
    )..where((a) => a.id.equals(id))).getSingleOrNull();

    if (account == null || account.isArchived) {
      throw ArgumentError('Invalid account');
    }
  }

  Future<void> deleteTransaction(String id) async {
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }
}

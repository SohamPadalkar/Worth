import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';

class BudgetRepository {
  BudgetRepository(this._db);

  final AppDatabase _db;

  static const _uuid = Uuid();

  Stream<List<Budget>> watchBudgets({required int year, required int month}) {
    return (_db.select(_db.budgets)..where(
          (budget) => budget.year.equals(year) & budget.month.equals(month),
        ))
        .watch();
  }

  Future<void> setBudget({
    required int year,
    required int month,
    required int amountPaise,
    String? categoryId,
  }) async {
    if (amountPaise <= 0) {
      throw ArgumentError('Budget must be greater than zero.');
    }

    if (month < 1 || month > 12) {
      throw ArgumentError('Invalid month.');
    }

    if (year < 1900 || year > 9999) {
      throw ArgumentError('Invalid year.');
    }

    await _db.transaction(() async {
      if (categoryId != null) {
        final category = await (_db.select(
          _db.categories,
        )..where((c) => c.id.equals(categoryId))).getSingleOrNull();

        if (category == null ||
            category.isArchived ||
            category.type != CategoryType.expense) {
          throw ArgumentError('Invalid expense category.');
        }
      }

      final existing =
          await (_db.select(_db.budgets)..where(
                (budget) =>
                    budget.year.equals(year) &
                    budget.month.equals(month) &
                    (categoryId == null
                        ? budget.categoryId.isNull()
                        : budget.categoryId.equals(categoryId)),
              ))
              .getSingleOrNull();

      if (existing == null) {
        await _db
            .into(_db.budgets)
            .insert(
              BudgetsCompanion.insert(
                id: _uuid.v4(),
                categoryId: Value(categoryId),
                amountPaise: amountPaise,
                year: year,
                month: month,
              ),
            );
      } else {
        await (_db.update(
          _db.budgets,
        )..where((b) => b.id.equals(existing.id))).write(
          BudgetsCompanion(
            amountPaise: Value(amountPaise),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    });
  }

  Future<void> deleteBudget(String id) async {
    await (_db.delete(
      _db.budgets,
    )..where((budget) => budget.id.equals(id))).go();
  }
}

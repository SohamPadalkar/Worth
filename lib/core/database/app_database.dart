import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';
import 'default_categories.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Accounts,
    Categories,
    Transactions,
    Budgets,
    SavingsGoals,
    GoalContributions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'worth'));

  @override
  int get schemaVersion => 3;

  Future<void> _createBudgetIndexes() async {
    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS unique_monthly_budget
      ON budgets (year, month)
      WHERE category_id IS NULL
      ''');

    await customStatement('''
      CREATE UNIQUE INDEX IF NOT EXISTS unique_category_budget
      ON budgets (year, month, category_id)
      WHERE category_id IS NOT NULL
      ''');
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createBudgetIndexes();
    },

    onUpgrade: (migrator, from, to) async {
      await transaction(() async {
        // Version 2: Budgets.
        if (from < 2) {
          await migrator.createTable(budgets);
        }

        // Version 3: Savings goals.
        if (from < 3) {
          await migrator.createTable(savingsGoals);
          await migrator.createTable(goalContributions);
        }

        await _createBudgetIndexes();
      });
    },

    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');

      await _createBudgetIndexes();

      await DefaultCategories.seed(this);
    },
  );
}

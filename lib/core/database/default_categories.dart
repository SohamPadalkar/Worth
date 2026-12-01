import 'package:drift/drift.dart';

import 'app_database.dart';
import 'tables.dart';

class DefaultCategories {
  DefaultCategories._();

  static Future<void> seed(AppDatabase db) async {
    const categories = [
      ('food', 'Food & Dining', CategoryType.expense, 'food', 0xFFF2C879),
      ('transport', 'Transport', CategoryType.expense, 'transport', 0xFF8BB8FF),
      ('shopping', 'Shopping', CategoryType.expense, 'shopping', 0xFFB8A9E8),
      ('groceries', 'Groceries', CategoryType.expense, 'groceries', 0xFF6DD6A0),
      ('education', 'Education', CategoryType.expense, 'education', 0xFF8BB8FF),
      (
        'entertainment',
        'Entertainment',
        CategoryType.expense,
        'entertainment',
        0xFFFF9AC1,
      ),
      (
        'subscriptions',
        'Subscriptions',
        CategoryType.expense,
        'subscriptions',
        0xFFB8A9E8,
      ),
      ('health', 'Health', CategoryType.expense, 'health', 0xFFFF8B8B),
      ('bills', 'Bills & Utilities', CategoryType.expense, 'bills', 0xFFF2C879),
      (
        'personal',
        'Personal Care',
        CategoryType.expense,
        'personal',
        0xFFFF9AC1,
      ),
      ('travel', 'Travel', CategoryType.expense, 'travel', 0xFF8BB8FF),
      ('gifts', 'Gifts & Donations', CategoryType.expense, 'gifts', 0xFFB8A9E8),
      ('other_expense', 'Other', CategoryType.expense, 'other', 0xFF98989F),
      ('allowance', 'Allowance', CategoryType.income, 'allowance', 0xFFA8E6CF),
      ('salary', 'Salary', CategoryType.income, 'salary', 0xFF6DD6A0),
      ('freelance', 'Freelance', CategoryType.income, 'freelance', 0xFF8BB8FF),
      ('refund', 'Refund', CategoryType.income, 'refund', 0xFFF2C879),
      ('interest', 'Interest', CategoryType.income, 'interest', 0xFFA8E6CF),
      ('gift_income', 'Gifts', CategoryType.income, 'gifts', 0xFFB8A9E8),
      (
        'other_income',
        'Other Income',
        CategoryType.income,
        'other',
        0xFF98989F,
      ),
    ];

    await db.batch((batch) {
      for (final category in categories) {
        batch.insert(
          db.categories,
          CategoriesCompanion.insert(
            id: category.$1,
            name: category.$2,
            type: category.$3,
            icon: category.$4,
            color: category.$5,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }
}

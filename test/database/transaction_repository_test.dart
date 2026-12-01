import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:worth/core/database/app_database.dart';
import 'package:worth/core/database/tables.dart';
import 'package:worth/features/accounts/account_repository.dart';
import 'package:worth/features/transactions/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late AccountRepository accounts;
  late TransactionRepository transactions;

  late String bankId;
  late String cashId;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());

    accounts = AccountRepository(db);
    transactions = TransactionRepository(db);

    await accounts.createAccount(
      name: 'Bank',
      type: AccountType.bank,
      openingBalancePaise: 500000,
      color: 0xFFA8E6CF,
      icon: 'bank',
    );

    await accounts.createAccount(
      name: 'Cash',
      type: AccountType.cash,
      openingBalancePaise: 50000,
      color: 0xFFF2C879,
      icon: 'cash',
    );

    final items = await accounts.watchAccounts().first;

    bankId = items.firstWhere((a) => a.account.name == 'Bank').account.id;

    cashId = items.firstWhere((a) => a.account.name == 'Cash').account.id;
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> balance(String id) async {
    final items = await accounts.watchAccounts().first;

    return items.firstWhere((a) => a.account.id == id).balancePaise;
  }

  test('Default categories are seeded', () async {
    final categories = await transactions
        .watchCategories(CategoryType.expense)
        .first;

    expect(categories.any((c) => c.id == 'food'), isTrue);
  });

  test('Expense reduces account balance', () async {
    await transactions.createTransaction(
      accountId: bankId,
      type: TransactionType.expense,
      amountPaise: 12000,
      title: 'Lunch',
      categoryId: 'food',
      occurredAt: DateTime.now(),
    );

    expect(await balance(bankId), 488000);
  });

  test('Income increases account balance', () async {
    await transactions.createTransaction(
      accountId: bankId,
      type: TransactionType.income,
      amountPaise: 100000,
      title: 'Allowance',
      categoryId: 'allowance',
      occurredAt: DateTime.now(),
    );

    expect(await balance(bankId), 600000);
  });

  test('Transfer preserves total balance', () async {
    await transactions.createTransaction(
      accountId: bankId,
      destinationAccountId: cashId,
      type: TransactionType.transfer,
      amountPaise: 50000,
      title: 'Cash withdrawal',
      occurredAt: DateTime.now(),
    );

    expect(await balance(bankId), 450000);
    expect(await balance(cashId), 100000);

    expect(await balance(bankId) + await balance(cashId), 550000);
  });

  test('Zero amount is rejected', () async {
    await expectLater(
      transactions.createTransaction(
        accountId: bankId,
        type: TransactionType.expense,
        amountPaise: 0,
        title: 'Invalid expense',
        categoryId: 'food',
        occurredAt: DateTime.now(),
      ),
      throwsArgumentError,
    );
  });

  test('Self transfer is rejected', () async {
    await expectLater(
      transactions.createTransaction(
        accountId: bankId,
        destinationAccountId: bankId,
        type: TransactionType.transfer,
        amountPaise: 10000,
        title: 'Invalid transfer',
        occurredAt: DateTime.now(),
      ),
      throwsArgumentError,
    );
  });

  test('Incorrect category type is rejected', () async {
    await expectLater(
      transactions.createTransaction(
        accountId: bankId,
        type: TransactionType.expense,
        amountPaise: 10000,
        title: 'Invalid category',
        categoryId: 'salary',
        occurredAt: DateTime.now(),
      ),
      throwsArgumentError,
    );
  });

  test('Deleting expense restores balance', () async {
    await transactions.createTransaction(
      accountId: bankId,
      type: TransactionType.expense,
      amountPaise: 12000,
      title: 'Lunch',
      categoryId: 'food',
      occurredAt: DateTime.now(),
    );

    final items = await transactions.watchTransactions().first;

    await transactions.deleteTransaction(items.first.id);

    expect(await balance(bankId), 500000);
  });
}

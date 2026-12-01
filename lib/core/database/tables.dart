import 'package:drift/drift.dart';

enum AccountType { cash, bank, wallet, creditCard, investment, other }

enum TransactionType { expense, income, transfer }

enum CategoryType { expense, income }

class Accounts extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  IntColumn get type => intEnum<AccountType>()();

  IntColumn get openingBalancePaise =>
      integer().withDefault(const Constant(0))();

  IntColumn get color => integer()();

  TextColumn get icon => text()();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Categories extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  IntColumn get type => intEnum<CategoryType>()();

  TextColumn get icon => text()();

  IntColumn get color => integer()();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}

class Transactions extends Table {
  TextColumn get id => text()();

  @ReferenceName('outgoingTransactions')
  TextColumn get accountId => text().references(Accounts, #id)();

  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  @ReferenceName('incomingTransfers')
  TextColumn get destinationAccountId =>
      text().nullable().references(Accounts, #id)();

  IntColumn get amountPaise =>
      integer().customConstraint('NOT NULL CHECK (amount_paise > 0)')();

  IntColumn get type => intEnum<TransactionType>()();

  TextColumn get title => text().withLength(min: 1, max: 200)();

  TextColumn get note => text().nullable()();

  DateTimeColumn get occurredAt => dateTime()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Budgets extends Table {
  TextColumn get id => text()();

  // Null represents the overall monthly budget.
  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  IntColumn get amountPaise =>
      integer().customConstraint('NOT NULL CHECK (amount_paise > 0)')();

  IntColumn get year => integer()();

  IntColumn get month =>
      integer().customConstraint('NOT NULL CHECK (month BETWEEN 1 AND 12)')();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

enum GoalStatus { active, completed, archived }

enum GoalContributionType { deposit, withdrawal }

class SavingsGoals extends Table {
  TextColumn get id => text()();

  TextColumn get name => text().withLength(min: 1, max: 100)();

  TextColumn get description => text().nullable()();

  IntColumn get targetPaise =>
      integer().customConstraint('NOT NULL CHECK (target_paise > 0)')();

  DateTimeColumn get targetDate => dateTime().nullable()();

  IntColumn get color => integer()();

  TextColumn get icon => text()();

  IntColumn get status =>
      intEnum<GoalStatus>().withDefault(const Constant(0))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class GoalContributions extends Table {
  TextColumn get id => text()();

  TextColumn get goalId => text().references(SavingsGoals, #id)();

  IntColumn get amountPaise =>
      integer().customConstraint('NOT NULL CHECK (amount_paise > 0)')();

  IntColumn get type => intEnum<GoalContributionType>()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get occurredAt => dateTime()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

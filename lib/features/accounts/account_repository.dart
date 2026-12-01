import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import 'account_summary.dart';

class AccountRepository {
  AccountRepository(this._db);

  final AppDatabase _db;

  static const _uuid = Uuid();

  Stream<List<AccountSummary>> watchAccounts() {
    return _db
        .customSelect(
          '''
      SELECT
        a.id,
        a.opening_balance_paise
        + COALESCE((
          SELECT SUM(
            CASE
              WHEN t.type = 1
                AND t.account_id = a.id
                THEN t.amount_paise

              WHEN t.type = 0
                AND t.account_id = a.id
                THEN -t.amount_paise

              WHEN t.type = 2
                AND t.account_id = a.id
                THEN -t.amount_paise

              WHEN t.type = 2
                AND t.destination_account_id = a.id
                THEN t.amount_paise

              ELSE 0
            END
          )
          FROM transactions t
          WHERE t.account_id = a.id
             OR t.destination_account_id = a.id
        ), 0) AS balance_paise

      FROM accounts a
      WHERE a.is_archived = 0
      ORDER BY a.created_at ASC
      ''',
          readsFrom: {_db.accounts, _db.transactions},
        )
        .watch()
        .asyncMap((rows) async {
          final accounts = await (_db.select(
            _db.accounts,
          )..where((a) => a.isArchived.equals(false))).get();

          final accountMap = {
            for (final account in accounts) account.id: account,
          };

          return [
            for (final row in rows)
              if (accountMap.containsKey(row.read<String>('id')))
                AccountSummary(
                  account: accountMap[row.read<String>('id')]!,
                  balancePaise: row.read<int>('balance_paise'),
                ),
          ];
        });
  }

  Future<void> createAccount({
    required String name,
    required AccountType type,
    required int openingBalancePaise,
    required int color,
    required String icon,
  }) async {
    final cleanName = name.trim();

    if (cleanName.isEmpty || cleanName.length > 100) {
      throw ArgumentError('Invalid account name');
    }

    await _db
        .into(_db.accounts)
        .insert(
          AccountsCompanion.insert(
            id: _uuid.v4(),
            name: cleanName,
            type: type,
            openingBalancePaise: Value(openingBalancePaise),
            color: color,
            icon: icon,
          ),
        );
  }

  Future<void> archiveAccount(String id) async {
    await (_db.update(_db.accounts)..where((account) => account.id.equals(id)))
        .write(const AccountsCompanion(isArchived: Value(true)));
  }
}

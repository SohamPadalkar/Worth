import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/database/app_database.dart';
import '../../core/database/tables.dart';
import 'goal_summary.dart';

class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;

  static const _uuid = Uuid();

  Stream<List<GoalSummary>> watchGoals() {
    return _db
        .customSelect(
          '''
      SELECT
        g.id,
        COALESCE(
          SUM(
            CASE
              WHEN c.type = 0 THEN c.amount_paise
              WHEN c.type = 1 THEN -c.amount_paise
              ELSE 0
            END
          ),
          0
        ) AS saved_paise,
        COUNT(c.id) AS contribution_count
      FROM savings_goals g
      LEFT JOIN goal_contributions c
        ON c.goal_id = g.id
      WHERE g.status != 2
      GROUP BY g.id
      ORDER BY g.created_at DESC
      ''',
          readsFrom: {_db.savingsGoals, _db.goalContributions},
        )
        .watch()
        .asyncMap((rows) async {
          final goals = await _db.select(_db.savingsGoals).get();

          final goalMap = {for (final goal in goals) goal.id: goal};

          return [
            for (final row in rows)
              if (goalMap.containsKey(row.read<String>('id')))
                GoalSummary(
                  goal: goalMap[row.read<String>('id')]!,
                  savedPaise: row.read<int>('saved_paise'),
                  contributionCount: row.read<int>('contribution_count'),
                ),
          ];
        });
  }

  Stream<List<GoalContribution>> watchContributions(String goalId) {
    return (_db.select(_db.goalContributions)
          ..where((c) => c.goalId.equals(goalId))
          ..orderBy([
            (c) => OrderingTerm.desc(c.occurredAt),
            (c) => OrderingTerm.desc(c.createdAt),
          ]))
        .watch();
  }

  Future<void> createGoal({
    required String name,
    required int targetPaise,
    required int color,
    required String icon,
    String? description,
    DateTime? targetDate,
  }) async {
    _validateGoal(name, targetPaise);

    await _db
        .into(_db.savingsGoals)
        .insert(
          SavingsGoalsCompanion.insert(
            id: _uuid.v4(),
            name: name.trim(),
            targetPaise: targetPaise,
            color: color,
            icon: icon,
            description: Value(_clean(description)),
            targetDate: Value(targetDate),
          ),
        );
  }

  Future<void> updateGoal({
    required String id,
    required String name,
    required int targetPaise,
    required int color,
    required String icon,
    String? description,
    DateTime? targetDate,
  }) async {
    _validateGoal(name, targetPaise);

    await _db.transaction(() async {
      final goal = await _getGoal(id);
      final saved = await _savedAmount(id);

      if (goal.status == GoalStatus.archived) {
        throw ArgumentError('Archived goals cannot be edited.');
      }

      await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          name: Value(name.trim()),
          targetPaise: Value(targetPaise),
          color: Value(color),
          icon: Value(icon),
          description: Value(_clean(description)),
          targetDate: Value(targetDate),
          status: Value(
            saved >= targetPaise ? GoalStatus.completed : GoalStatus.active,
          ),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> addContribution({
    required String goalId,
    required int amountPaise,
    required GoalContributionType type,
    String? note,
  }) async {
    if (amountPaise <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    await _db.transaction(() async {
      final goal = await _getGoal(goalId);

      if (goal.status == GoalStatus.archived) {
        throw ArgumentError('Archived goals cannot receive contributions.');
      }

      final saved = await _savedAmount(goalId);

      if (type == GoalContributionType.withdrawal && amountPaise > saved) {
        throw ArgumentError('Withdrawal exceeds saved amount.');
      }

      if (type == GoalContributionType.deposit) {
        final available = await _unreservedLiquidBalance();

        if (amountPaise > available) {
          throw ArgumentError('Insufficient unreserved liquid funds.');
        }
      }

      final newSaved = type == GoalContributionType.deposit
          ? saved + amountPaise
          : saved - amountPaise;

      await _db
          .into(_db.goalContributions)
          .insert(
            GoalContributionsCompanion.insert(
              id: _uuid.v4(),
              goalId: goalId,
              amountPaise: amountPaise,
              type: type,
              note: Value(_clean(note)),
              occurredAt: DateTime.now(),
            ),
          );

      await (_db.update(
        _db.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          status: Value(
            newSaved >= goal.targetPaise
                ? GoalStatus.completed
                : GoalStatus.active,
          ),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<int> _unreservedLiquidBalance() async {
    final row = await _db
        .customSelect(
          '''
      SELECT
        COALESCE(
          (
            SELECT SUM(
              a.opening_balance_paise +
              COALESCE(
                (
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
                ),
                0
              )
            )
            FROM accounts a
            WHERE a.is_archived = 0
              AND a.type IN (0, 1, 2)
          ),
          0
        ) -
        COALESCE(
          (
            SELECT SUM(
              CASE
                WHEN c.type = 0 THEN c.amount_paise
                ELSE -c.amount_paise
              END
            )
            FROM goal_contributions c
            INNER JOIN savings_goals g
              ON g.id = c.goal_id
            WHERE g.status != 2
          ),
          0
        ) AS available
      ''',
          readsFrom: {
            _db.accounts,
            _db.transactions,
            _db.savingsGoals,
            _db.goalContributions,
          },
        )
        .getSingle();

    final available = row.read<int>('available');

    return available < 0 ? 0 : available;
  }

  Future<int> _savedAmount(String goalId) async {
    final row = await _db
        .customSelect(
          '''
      SELECT COALESCE(
        SUM(
          CASE
            WHEN type = 0 THEN amount_paise
            ELSE -amount_paise
          END
        ),
        0
      ) AS saved
      FROM goal_contributions
      WHERE goal_id = ?
      ''',
          variables: [Variable.withString(goalId)],
          readsFrom: {_db.goalContributions},
        )
        .getSingle();

    return row.read<int>('saved');
  }

  Future<SavingsGoal> _getGoal(String id) async {
    final goal = await (_db.select(
      _db.savingsGoals,
    )..where((g) => g.id.equals(id))).getSingleOrNull();

    if (goal == null) {
      throw ArgumentError('Goal not found.');
    }

    return goal;
  }

  Future<void> archiveGoal(String id) async {
    await _db.transaction(() async {
      await _getGoal(id);

      final saved = await _savedAmount(id);

      if (saved != 0) {
        throw ArgumentError('Withdraw reserved savings before archiving.');
      }

      await (_db.update(_db.savingsGoals)..where((g) => g.id.equals(id))).write(
        SavingsGoalsCompanion(
          status: const Value(GoalStatus.archived),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> deleteGoal(String id) async {
    await _db.transaction(() async {
      await _getGoal(id);

      final saved = await _savedAmount(id);

      if (saved != 0) {
        throw ArgumentError('Withdraw reserved savings before deleting.');
      }

      await (_db.delete(
        _db.goalContributions,
      )..where((c) => c.goalId.equals(id))).go();

      await (_db.delete(_db.savingsGoals)..where((g) => g.id.equals(id))).go();
    });
  }

  void _validateGoal(String name, int targetPaise) {
    if (name.trim().isEmpty || name.trim().length > 100) {
      throw ArgumentError('Invalid goal name.');
    }

    if (targetPaise <= 0) {
      throw ArgumentError('Target amount must be greater than zero.');
    }
  }

  String? _clean(String? value) {
    final cleaned = value?.trim();

    return cleaned == null || cleaned.isEmpty ? null : cleaned;
  }
}

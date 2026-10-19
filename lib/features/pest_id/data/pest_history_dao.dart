import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'tables/pest_info.dart';

/// Pest ID queries on the shared [AppDatabase].
class PestHistoryDao {
  PestHistoryDao(this._database);

  final AppDatabase _database;

  static const int pageSize = 15;

  Future<List<PestHistoryData>> historyPage({
    int limit = pageSize,
    int offset = 0,
  }) {
    return (_database.select(_database.pestHistory)
          ..orderBy(<OrderClauseGenerator<$PestHistoryTable>>[
            (t) => OrderingTerm(
              expression: t.createdAtMs,
              mode: OrderingMode.desc,
            ),
          ])
          ..limit(limit, offset: offset))
        .get();
  }

  Future<void> insertHistory(PestHistoryCompanion row) {
    return _database.into(_database.pestHistory).insert(row);
  }

  Future<PestInfoData?> info(String pestId, String locale) {
    return (_database.select(_database.pestInfo)..where(
          (PestInfo t) => t.pestId.equals(pestId) & t.locale.equals(locale),
        ))
        .getSingleOrNull();
  }

  Future<void> upsertInfo(PestInfoCompanion row) {
    return _database.into(_database.pestInfo).insertOnConflictUpdate(row);
  }

  Future<int> infoCount() async {
    final Expression<int> count = _database.pestInfo.pestId.count();
    final int? value =
        await (_database.selectOnly(_database.pestInfo)
              ..addColumns(<Expression<Object>>[count]))
            .map((TypedResult row) => row.read(count))
            .getSingle();
    return value ?? 0;
  }
}

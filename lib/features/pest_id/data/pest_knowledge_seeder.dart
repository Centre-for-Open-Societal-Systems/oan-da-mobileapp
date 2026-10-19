import '../../../core/database/app_database.dart';
import '../domain/pest_info.dart';
import 'pest_history_dao.dart';

/// Writes pest knowledge once. Later opens leave existing rows in place.
class PestKnowledgeSeeder {
  PestKnowledgeSeeder(this._dao);

  final PestHistoryDao _dao;

  Future<void> seedIfEmpty(List<PestInfo> rows) async {
    if (await _dao.infoCount() > 0 || rows.isEmpty) {
      return;
    }
    for (final PestInfo row in rows) {
      await _dao.upsertInfo(
        PestInfoCompanion.insert(
          pestId: row.pestId,
          locale: row.locale,
          commonName: row.commonName,
          scientificName: row.scientificName,
          summary: row.summary,
          severity: row.severity,
          actionsJson: row.actionsJson,
        ),
      );
    }
  }
}

import '../../../core/database/app_database.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/errors/result.dart';
import '../domain/pest_info.dart';
import '../domain/pest_prediction.dart';
import 'pest_history_dao.dart';

/// Maps Pest ID rows to plain models. Widgets do not see Drift types.
class PestHistoryRepository {
  PestHistoryRepository(this._dao);

  final PestHistoryDao _dao;

  Future<Result<List<PestHistoryEntry>>> page({
    required int limit,
    required int offset,
  }) async {
    try {
      final List<PestHistoryData> rows = await _dao.historyPage(
        limit: limit,
        offset: offset,
      );
      return Result<List<PestHistoryEntry>>.ok(<PestHistoryEntry>[
        for (final PestHistoryData row in rows)
          PestHistoryEntry(
            id: row.id,
            imagePath: row.imagePath,
            prediction: PestPrediction(
              classId: row.pestId,
              confidencePercent: row.confidencePercent,
            ),
            createdAtMs: row.createdAtMs,
          ),
      ]);
    } on Object catch (error) {
      return Result<List<PestHistoryEntry>>.err(StorageException('$error'));
    }
  }

  Future<Result<PestInfo?>> knowledge(String pestId, String locale) async {
    try {
      final PestInfoData? row = await _dao.info(pestId, locale);
      if (row == null) {
        return const Result<PestInfo?>.ok(null);
      }
      return Result<PestInfo?>.ok(
        PestInfo(
          pestId: row.pestId,
          locale: row.locale,
          commonName: row.commonName,
          scientificName: row.scientificName,
          summary: row.summary,
          severity: row.severity,
          actionsJson: row.actionsJson,
        ),
      );
    } on Object catch (error) {
      return Result<PestInfo?>.err(StorageException('$error'));
    }
  }

  Future<Result<void>> save(PestHistoryEntry entry) async {
    try {
      await _dao.insertHistory(
        PestHistoryCompanion.insert(
          id: entry.id,
          imagePath: entry.imagePath,
          pestId: entry.prediction.classId,
          confidencePercent: entry.prediction.confidencePercent,
          createdAtMs: entry.createdAtMs,
        ),
      );
      return const Result<void>.ok(null);
    } on Object catch (error) {
      return Result<void>.err(StorageException('$error'));
    }
  }
}

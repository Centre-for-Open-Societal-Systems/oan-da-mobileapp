import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

import '../constants/app_config.dart';
import '../../features/pest_id/data/tables/pest_history.dart';
import '../../features/pest_id/data/tables/pest_info.dart';
import 'sync_state.dart';

part 'app_database.g.dart';

class FarmRecords extends Table {
  TextColumn get id => text()();
  TextColumn get note => text()();
  IntColumn get updatedAtMs => integer()();
  TextColumn get syncState => text()();
  TextColumn get serverNote => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

/// One pending change per entity. Later edits replace the queued row.
class OutboxEntries extends Table {
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get action => text()();
  TextColumn get payloadJson => text()();
  IntColumn get revision => integer()();
  TextColumn get syncState => text()();
  TextColumn get serverPayloadJson => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{entityType, entityId};
}

class AppSettings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{key};
}

@DriftDatabase(
  tables: <Type>[
    FarmRecords,
    OutboxEntries,
    AppSettings,
    PestHistory,
    PestInfo,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openFile());

  AppDatabase.memory() : super(NativeDatabase.memory(setup: configureSqlite));

  @override
  int get schemaVersion => 2;

  /// Creates only the Pest ID tables. Existing farm, outbox, and settings
  /// tables are left as they are.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(pestHistory);
        await m.createTable(pestInfo);
      }
    },
  );

  /// Page cache of 1000 KiB, WAL, and NORMAL sync. A negative [cache_size]
  /// is KiB, not pages. WAL is set here because it cannot run inside the
  /// migration transaction. This function is sent to the background isolate.
  static void configureSqlite(Database database) {
    database.execute('PRAGMA journal_mode = WAL');
    database.execute('PRAGMA synchronous = NORMAL');
    database.execute('PRAGMA cache_size = -1000');
  }

  static QueryExecutor _openFile() {
    return LazyDatabase(() async {
      final Directory documents = await getApplicationDocumentsDirectory();
      final Directory cache = await getTemporaryDirectory();
      try {
        sqlite3.tempDirectory = cache.path;
      } on ArgumentError {
        // Some Android builds load a system libsqlite that does not export
        // sqlite3_temp_directory. The database file still opens.
      }
      return NativeDatabase.createInBackground(
        File(p.join(documents.path, 'open_agri_net.sqlite')),
        setup: configureSqlite,
      );
    });
  }

  static const String languageKey = 'language';
  static const String farmRecordType = 'farm_record';

  Future<String?> readLanguageCode() async {
    final AppSetting? row = await (select(
      appSettings,
    )..where((AppSettings t) => t.key.equals(languageKey))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeLanguageCode(String code) {
    return writeSetting(languageKey, code);
  }

  Future<String?> readSetting(String key) async {
    final AppSetting? row = await (select(
      appSettings,
    )..where((AppSettings t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Future<void> writeSetting(String key, String value) {
    return into(appSettings).insertOnConflictUpdate(
      AppSettingsCompanion.insert(key: key, value: value),
    );
  }

  Stream<List<FarmRecord>> watchLatest() {
    return (select(farmRecords)
          ..orderBy(<OrderClauseGenerator<$FarmRecordsTable>>[
            (t) => OrderingTerm(
              expression: t.updatedAtMs,
              mode: OrderingMode.desc,
            ),
          ])
          ..limit(AppConfig.recordReadLimit))
        .watch();
  }

  Future<void> upsertFarmRecord({
    required String id,
    required String note,
    required int updatedAtMs,
    required RecordSyncState state,
    String? serverNote,
  }) {
    return into(farmRecords).insertOnConflictUpdate(
      FarmRecordsCompanion.insert(
        id: id,
        note: note,
        updatedAtMs: updatedAtMs,
        syncState: state.name,
        serverNote: Value<String?>(serverNote),
      ),
    );
  }

  Future<void> upsertOutbox({
    required String entityType,
    required String entityId,
    required SyncAction action,
    required String payloadJson,
    required int revision,
    required RecordSyncState state,
    String? serverPayloadJson,
  }) {
    return into(outboxEntries).insertOnConflictUpdate(
      OutboxEntriesCompanion.insert(
        entityType: entityType,
        entityId: entityId,
        action: action.name,
        payloadJson: payloadJson,
        revision: revision,
        syncState: state.name,
        serverPayloadJson: Value<String?>(serverPayloadJson),
      ),
    );
  }

  Future<void> setOutboxState({
    required String entityType,
    required String entityId,
    required RecordSyncState state,
    String? serverPayloadJson,
    bool clearServerPayload = false,
  }) {
    return (update(outboxEntries)..where(
          (OutboxEntries t) =>
              t.entityType.equals(entityType) & t.entityId.equals(entityId),
        ))
        .write(
          OutboxEntriesCompanion(
            syncState: Value<String>(state.name),
            serverPayloadJson: clearServerPayload
                ? const Value<String?>(null)
                : serverPayloadJson == null
                ? const Value<String?>.absent()
                : Value<String?>(serverPayloadJson),
          ),
        );
  }

  Future<void> setFarmState({
    required String id,
    required RecordSyncState state,
    String? serverNote,
    bool clearServerNote = false,
    String? note,
    int? updatedAtMs,
  }) {
    return (update(
      farmRecords,
    )..where((FarmRecords t) => t.id.equals(id))).write(
      FarmRecordsCompanion(
        syncState: Value<String>(state.name),
        serverNote: clearServerNote
            ? const Value<String?>(null)
            : serverNote == null
            ? const Value<String?>.absent()
            : Value<String?>(serverNote),
        note: note == null ? const Value<String>.absent() : Value<String>(note),
        updatedAtMs: updatedAtMs == null
            ? const Value<int>.absent()
            : Value<int>(updatedAtMs),
      ),
    );
  }

  Future<void> deleteOutbox(String entityType, String entityId) {
    return (delete(outboxEntries)..where(
          (OutboxEntries t) =>
              t.entityType.equals(entityType) & t.entityId.equals(entityId),
        ))
        .go();
  }

  Future<void> deleteFarmRecord(String id) {
    return (delete(
      farmRecords,
    )..where((FarmRecords t) => t.id.equals(id))).go();
  }

  Future<FarmRecord?> farmById(String id) {
    return (select(
      farmRecords,
    )..where((FarmRecords t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<OutboxEntry?> outboxById(String entityType, String entityId) {
    return (select(outboxEntries)..where(
          (OutboxEntries t) =>
              t.entityType.equals(entityType) & t.entityId.equals(entityId),
        ))
        .getSingleOrNull();
  }

  /// Claims a small batch and marks it syncing inside one transaction.
  Future<List<OutboxEntry>> claimBatch(int limit) {
    return transaction(() async {
      final List<OutboxEntry> rows =
          await (select(outboxEntries)
                ..where(
                  (OutboxEntries t) => t.syncState.isIn(<String>[
                    RecordSyncState.savedOnDevice.name,
                    RecordSyncState.awaitingSync.name,
                  ]),
                )
                ..limit(limit))
              .get();
      for (final OutboxEntry row in rows) {
        await setOutboxState(
          entityType: row.entityType,
          entityId: row.entityId,
          state: RecordSyncState.syncing,
        );
        if (row.entityType == farmRecordType) {
          await setFarmState(id: row.entityId, state: RecordSyncState.syncing);
        }
      }
      return rows;
    });
  }

  Future<List<OutboxEntry>> allOutbox() {
    return select(outboxEntries).get();
  }

  Future<int> pendingCount() async {
    final Expression<int> count = outboxEntries.entityId.count();
    final int? value =
        await (selectOnly(outboxEntries)
              ..addColumns(<Expression<Object>>[count])
              ..where(
                outboxEntries.syncState.isIn(<String>[
                  RecordSyncState.savedOnDevice.name,
                  RecordSyncState.awaitingSync.name,
                  RecordSyncState.syncing.name,
                ]),
              ))
            .map((TypedResult row) => row.read(count))
            .getSingle();
    return value ?? 0;
  }
}

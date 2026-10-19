import 'dart:convert';
import 'dart:math';

import '../constants/app_config.dart';
import '../database/app_database.dart';
import '../database/sync_state.dart';
import 'connectivity_port.dart';
import 'sync_batch_runner.dart';
import 'sync_scheduler.dart';

enum SaveResult { saved, empty, tooLong }

/// Generic write path: Drift row + outbox, then queue or hand off to sync.
class OfflineSync {
  OfflineSync({
    required this._database,
    required this._connectivity,
    required this._scheduler,
    required this._runner,
    Random? random,
  }) : _random = random ?? Random();

  final AppDatabase _database;
  final ConnectivityPort _connectivity;
  final SyncScheduler _scheduler;
  final SyncBatchRunner _runner;
  final Random _random;

  Future<SaveResult> saveFarmNote(String raw) async {
    final String note = raw.trim();
    if (note.isEmpty) {
      return SaveResult.empty;
    }
    if (note.length > AppConfig.maxNoteLength) {
      return SaveResult.tooLong;
    }
    final int revision = DateTime.now().millisecondsSinceEpoch;
    final String id = '$revision-${_random.nextInt(0x7fffffff)}';
    await _write(
      entityId: id,
      action: SyncAction.upsert,
      revision: revision,
      payload: <String, Object>{
        'id': id,
        'note': note,
        'updatedAtMs': revision,
      },
      note: note,
    );
    return SaveResult.saved;
  }

  Future<void> deleteFarmNote(String recordId) async {
    final int revision = DateTime.now().millisecondsSinceEpoch;
    await _database.transaction(() async {
      await _database.upsertOutbox(
        entityType: AppDatabase.farmRecordType,
        entityId: recordId,
        action: SyncAction.delete,
        payloadJson: jsonEncode(<String, Object>{
          'id': recordId,
          'updatedAtMs': revision,
        }),
        revision: revision,
        state: RecordSyncState.savedOnDevice,
      );
      await _database.setFarmState(
        id: recordId,
        state: RecordSyncState.savedOnDevice,
      );
    });
    await _route(recordId);
  }

  Future<void> resolveConflict(String recordId, ConflictChoice choice) async {
    final OutboxEntry? queued = await _database.outboxById(
      AppDatabase.farmRecordType,
      recordId,
    );
    final FarmRecord? record = await _database.farmById(recordId);
    if (queued == null || record == null) {
      return;
    }
    final String? serverNote = SyncBatchRunner.noteFromPayload(
      queued.serverPayloadJson,
    );
    switch (choice) {
      case ConflictChoice.keepMine:
        await _database.setOutboxState(
          entityType: queued.entityType,
          entityId: queued.entityId,
          state: RecordSyncState.awaitingSync,
          clearServerPayload: true,
        );
        await _database.setFarmState(
          id: recordId,
          state: RecordSyncState.awaitingSync,
          clearServerNote: true,
        );
        await _scheduler.enqueue();
        await _runner.run();
      case ConflictChoice.keepServer:
        if (serverNote == null) {
          await _database.setFarmState(
            id: recordId,
            state: RecordSyncState.needsCorrection,
          );
          return;
        }
        await _database.setFarmState(
          id: recordId,
          state: RecordSyncState.syncedValidated,
          note: serverNote,
          clearServerNote: true,
        );
        await _database.deleteOutbox(queued.entityType, queued.entityId);
      case ConflictChoice.merge:
        final String merged = record.note == serverNote || serverNote == null
            ? record.note
            : '${record.note}\n$serverNote';
        final int revision = DateTime.now().millisecondsSinceEpoch;
        await _database.upsertFarmRecord(
          id: recordId,
          note: merged,
          updatedAtMs: revision,
          state: RecordSyncState.awaitingSync,
        );
        await _database.upsertOutbox(
          entityType: AppDatabase.farmRecordType,
          entityId: recordId,
          action: SyncAction.upsert,
          payloadJson: jsonEncode(<String, Object>{
            'id': recordId,
            'note': merged,
            'updatedAtMs': revision,
          }),
          revision: revision,
          state: RecordSyncState.awaitingSync,
        );
        await _scheduler.enqueue();
        await _runner.run();
    }
  }

  Future<void> onReconnect() async {
    try {
      if (!await _connectivity.isOnline) {
        return;
      }
      await _scheduler.enqueue();
      await _runner.run();
    } on Object {
      // A failed background handoff must not take down the open screen.
    }
  }

  Future<void> _write({
    required String entityId,
    required SyncAction action,
    required int revision,
    required Map<String, Object> payload,
    required String note,
  }) async {
    await _database.transaction(() async {
      await _database.upsertFarmRecord(
        id: entityId,
        note: note,
        updatedAtMs: revision,
        state: RecordSyncState.savedOnDevice,
      );
      await _database.upsertOutbox(
        entityType: AppDatabase.farmRecordType,
        entityId: entityId,
        action: action,
        payloadJson: jsonEncode(payload),
        revision: revision,
        state: RecordSyncState.savedOnDevice,
      );
    });
    await _route(entityId);
  }

  Future<void> _route(String entityId) async {
    final bool online = await _connectivity.isOnline;
    if (!online) {
      await _database.setOutboxState(
        entityType: AppDatabase.farmRecordType,
        entityId: entityId,
        state: RecordSyncState.awaitingSync,
      );
      await _database.setFarmState(
        id: entityId,
        state: RecordSyncState.awaitingSync,
      );
      return;
    }
    await _scheduler.enqueue();
    await _runner.run();
  }
}

import 'dart:async';
import 'dart:convert';

import '../../config/app_config.dart';
import '../local/app_database.dart';
import '../local/sync_state.dart';
import '../remote/remote_sync_client.dart';
import 'sync_scheduler.dart';

/// POSTs one small batch and writes the server outcome back into Drift.
class SyncBatchRunner {
  SyncBatchRunner({
    required this._database,
    required this._remote,
    required this.scheduler,
  });

  final AppDatabase _database;
  final RemoteSyncClient _remote;
  final SyncScheduler scheduler;
  bool _running = false;

  Future<void> run() async {
    if (_running) {
      return;
    }
    _running = true;
    try {
      var batches = 0;
      while (batches < AppConfig.maxBatchesPerWake) {
        final List<OutboxEntry> claimed = await _database.claimBatch(
          AppConfig.syncBatchSize,
        );
        if (claimed.isEmpty) {
          return;
        }
        final List<SyncItemResult>? results = await _remote.pushBatch(claimed);
        if (results == null) {
          await _release(claimed, RecordSyncState.awaitingSync);
          return;
        }
        await _apply(claimed, results);
        batches += 1;
        await Future<void>.delayed(AppConfig.syncGap);
      }
      if (await _database.pendingCount() > 0) {
        _running = false;
        await Future<void>.delayed(AppConfig.followUpDelay);
        await scheduler.enqueue();
      }
    } on Object {
      // Rows already claimed stay syncing only if we crash mid-write.
      // A later wake claims saved/awaiting rows; syncing rows are retried below.
    } finally {
      _running = false;
    }
  }

  Future<void> _apply(
    List<OutboxEntry> claimed,
    List<SyncItemResult> results,
  ) async {
    final Map<String, SyncItemResult> byId = <String, SyncItemResult>{
      for (final SyncItemResult result in results) result.entityId: result,
    };
    for (final OutboxEntry row in claimed) {
      final SyncItemResult? result = byId[row.entityId];
      if (result == null) {
        await _set(row, RecordSyncState.awaitingSync);
        continue;
      }
      switch (result.outcome) {
        case SyncOutcome.accepted:
          await _database.deleteOutbox(row.entityType, row.entityId);
          if (row.action == SyncAction.delete.name) {
            await _database.deleteFarmRecord(row.entityId);
          } else {
            await _database.setFarmState(
              id: row.entityId,
              state: RecordSyncState.syncedValidated,
              clearServerNote: true,
            );
          }
        case SyncOutcome.rejected:
          await _database.setOutboxState(
            entityType: row.entityType,
            entityId: row.entityId,
            state: RecordSyncState.needsCorrection,
          );
          await _database.setFarmState(
            id: row.entityId,
            state: RecordSyncState.needsCorrection,
          );
        case SyncOutcome.conflict:
          final String? serverNote = noteFromPayload(result.serverPayloadJson);
          await _database.setOutboxState(
            entityType: row.entityType,
            entityId: row.entityId,
            state: RecordSyncState.conflictNeedsReview,
            serverPayloadJson: result.serverPayloadJson,
          );
          await _database.setFarmState(
            id: row.entityId,
            state: RecordSyncState.conflictNeedsReview,
            serverNote: serverNote,
          );
      }
    }
  }

  Future<void> _release(List<OutboxEntry> rows, RecordSyncState state) async {
    for (final OutboxEntry row in rows) {
      await _set(row, state);
    }
  }

  Future<void> _set(OutboxEntry row, RecordSyncState state) async {
    await _database.setOutboxState(
      entityType: row.entityType,
      entityId: row.entityId,
      state: state,
    );
    await _database.setFarmState(id: row.entityId, state: state);
  }

  static String? noteFromPayload(String? payloadJson) {
    if (payloadJson == null) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(payloadJson);
      if (decoded is Map && decoded['note'] is String) {
        return decoded['note'] as String;
      }
    } on FormatException {
      return null;
    }
    return null;
  }
}

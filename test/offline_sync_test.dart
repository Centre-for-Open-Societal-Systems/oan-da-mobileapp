import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/database/sync_state.dart';
import 'package:open_agri_net/core/sync/remote_sync_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/sync/offline_sync.dart';
import 'package:open_agri_net/core/sync/sync_batch_runner.dart';
import 'package:open_agri_net/core/sync/sync_scheduler.dart';

class _Connectivity implements ConnectivityPort {
  _Connectivity(this.online);

  bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Remote implements RemoteSyncClient {
  _Remote(this.outcome);

  final SyncOutcome outcome;
  String? serverNote;

  @override
  bool get isConfigured => true;

  @override
  Future<List<SyncItemResult>?> pushBatch(List<OutboxEntry> batch) async {
    return <SyncItemResult>[
      for (final OutboxEntry row in batch)
        SyncItemResult(
          entityId: row.entityId,
          outcome: outcome,
          serverPayloadJson: serverNote == null
              ? null
              : jsonEncode(<String, String>{'note': serverNote!}),
        ),
    ];
  }
}

class _Scheduler implements SyncScheduler {
  _Scheduler(this.onEnqueue);

  final Future<void> Function() onEnqueue;

  @override
  Future<void> enqueue() => onEnqueue();
}

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.memory();
  });

  tearDown(() async {
    await database.close();
  });

  OfflineSync build({
    required bool online,
    required SyncOutcome outcome,
    String? serverNote,
  }) {
    final _Remote remote = _Remote(outcome)..serverNote = serverNote;
    late final SyncBatchRunner runner;
    final _Scheduler scheduler = _Scheduler(() => runner.run());
    runner = SyncBatchRunner(
      database: database,
      remote: remote,
      scheduler: scheduler,
    );
    return OfflineSync(
      database: database,
      connectivity: _Connectivity(online),
      scheduler: scheduler,
      runner: runner,
    );
  }

  test('offline write stays queued as awaiting sync', () async {
    final OfflineSync sync = build(
      online: false,
      outcome: SyncOutcome.accepted,
    );

    expect(await sync.saveFarmNote('Teff field'), SaveResult.saved);

    final FarmRecord row = await database.farmById(
      (await database.watchLatest().first).single.id,
    ).then((FarmRecord? value) => value!);
    expect(row.note, 'Teff field');
    expect(row.syncState, RecordSyncState.awaitingSync.name);
    expect(await database.pendingCount(), 1);
  });

  test('accepted batch marks the row synced and validated', () async {
    final OfflineSync sync = build(online: true, outcome: SyncOutcome.accepted);

    await sync.saveFarmNote('Maize');

    final FarmRecord row = (await database.watchLatest().first).single;
    expect(row.syncState, RecordSyncState.syncedValidated.name);
    expect(await database.pendingCount(), 0);
  });

  test('rejected batch needs correction and stays on device', () async {
    final OfflineSync sync = build(online: true, outcome: SyncOutcome.rejected);

    await sync.saveFarmNote('Barley');

    final FarmRecord row = (await database.watchLatest().first).single;
    expect(row.syncState, RecordSyncState.needsCorrection.name);
    expect(row.note, 'Barley');
  });

  test('conflict can keep the server copy', () async {
    final OfflineSync sync = build(
      online: true,
      outcome: SyncOutcome.conflict,
      serverNote: 'Server barley',
    );

    await sync.saveFarmNote('Local barley');
    final FarmRecord conflict = (await database.watchLatest().first).single;
    expect(conflict.syncState, RecordSyncState.conflictNeedsReview.name);
    expect(conflict.serverNote, 'Server barley');

    await sync.resolveConflict(conflict.id, ConflictChoice.keepServer);

    final FarmRecord resolved = (await database.farmById(conflict.id))!;
    expect(resolved.note, 'Server barley');
    expect(resolved.syncState, RecordSyncState.syncedValidated.name);
    expect(await database.pendingCount(), 0);
  });
}

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:workmanager/workmanager.dart';

import '../local/app_database.dart';
import '../remote/remote_sync_client.dart';
import 'sync_batch_runner.dart';
import 'sync_scheduler.dart';

const String syncBatchTaskName = 'syncBatch';
const String syncBatchUniqueName = 'open-agri-sync-batch';

/// OS entry point. Opens its own database because this isolate has no providers.
@pragma('vm:entry-point')
void syncCallbackDispatcher() {
  Workmanager().executeTask((String taskName, Map<String, dynamic>? inputData) async {
    if (taskName != syncBatchTaskName) {
      return true;
    }
    final AppDatabase database = AppDatabase();
    try {
      final SyncBatchRunner runner = SyncBatchRunner(
        database: database,
        remote: HttpRemoteSyncClient(),
        scheduler: _CallbackScheduler(),
      );
      await runner.run();
      return true;
    } on Object {
      return true;
    } finally {
      await database.close();
    }
  });
}

class _CallbackScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() {
    return enqueueSyncTask();
  }
}

class WorkManagerSyncScheduler implements SyncScheduler {
  @override
  Future<void> enqueue() {
    return enqueueSyncTask();
  }
}

Future<void> enqueueSyncTask() async {
  if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
    return;
  }
  try {
    await Workmanager().registerOneOffTask(
      syncBatchUniqueName,
      syncBatchTaskName,
      existingWorkPolicy: ExistingWorkPolicy.keep,
      constraints: Constraints(networkType: NetworkType.connected),
    );
  } on Object {
    // The plugin channel is missing until a full rebuild. In-app sync still runs.
  }
}

Future<void> registerSyncCallback() async {
  if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
    return;
  }
  try {
    await Workmanager().initialize(syncCallbackDispatcher);
  } on Object {
    // Desktop tests have no background worker. The in-app runner still syncs.
  }
}

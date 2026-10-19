import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/database/app_database.dart';
import '../core/database/farm_note_view.dart';
import '../core/sync/remote_sync_client.dart';
import '../core/sync/connectivity_port.dart';
import '../core/sync/offline_sync.dart';
import '../core/sync/plugin_connectivity_port.dart';
import '../core/sync/sync_batch_runner.dart';
import '../core/sync/sync_scheduler.dart';
import '../core/sync/workmanager_sync.dart';

part 'providers.g.dart';

@Riverpod(keepAlive: true)
AppDatabase appDatabase(Ref ref) {
  final AppDatabase database = AppDatabase();
  ref.onDispose(database.close);
  return database;
}

@Riverpod(keepAlive: true)
ConnectivityPort connectivityPort(Ref ref) {
  return PluginConnectivityPort(Connectivity());
}

@Riverpod(keepAlive: true)
RemoteSyncClient remoteSyncClient(Ref ref) {
  return HttpRemoteSyncClient();
}

@Riverpod(keepAlive: true)
SyncScheduler syncScheduler(Ref ref) {
  return WorkManagerSyncScheduler();
}

@Riverpod(keepAlive: true)
SyncBatchRunner syncBatchRunner(Ref ref) {
  return SyncBatchRunner(
    database: ref.watch(appDatabaseProvider),
    remote: ref.watch(remoteSyncClientProvider),
    scheduler: ref.watch(syncSchedulerProvider),
  );
}

@Riverpod(keepAlive: true)
OfflineSync offlineSync(Ref ref) {
  final OfflineSync sync = OfflineSync(
    database: ref.watch(appDatabaseProvider),
    connectivity: ref.watch(connectivityPortProvider),
    scheduler: ref.watch(syncSchedulerProvider),
    runner: ref.watch(syncBatchRunnerProvider),
  );
  final StreamSubscription<bool> subscription = ref
      .watch(connectivityPortProvider)
      .onStatusChanged
      .listen((bool online) {
        if (online) {
          sync.onReconnect();
        }
      });
  ref.onDispose(subscription.cancel);
  return sync;
}

@Riverpod(keepAlive: true)
Stream<List<FarmNoteView>> farmRecords(Ref ref) {
  ref.watch(offlineSyncProvider);
  return ref
      .watch(appDatabaseProvider)
      .watchLatest()
      .map(
        (List<FarmRecord> rows) => <FarmNoteView>[
          for (final FarmRecord row in rows)
            FarmNoteView(
              id: row.id,
              note: row.note,
              syncState: row.syncState,
              serverNote: row.serverNote,
            ),
        ],
      );
}

@Riverpod(keepAlive: true)
class AppLocale extends _$AppLocale {
  @override
  Locale build() {
    _restore();
    final String system =
        WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    if (system == 'am') {
      return const Locale('am');
    }
    return const Locale('en');
  }

  Future<void> _restore() async {
    final String? code = await ref.read(appDatabaseProvider).readLanguageCode();
    if (code == 'am') {
      state = const Locale('am');
    } else if (code == 'en') {
      state = const Locale('en');
    }
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    await ref.read(appDatabaseProvider).writeLanguageCode(locale.languageCode);
  }
}

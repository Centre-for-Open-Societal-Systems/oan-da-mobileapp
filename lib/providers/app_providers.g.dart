// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(appDatabase)
final appDatabaseProvider = AppDatabaseProvider._();

final class AppDatabaseProvider
    extends $FunctionalProvider<AppDatabase, AppDatabase, AppDatabase>
    with $Provider<AppDatabase> {
  AppDatabaseProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appDatabaseProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appDatabaseHash();

  @$internal
  @override
  $ProviderElement<AppDatabase> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppDatabase create(Ref ref) {
    return appDatabase(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppDatabase value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppDatabase>(value),
    );
  }
}

String _$appDatabaseHash() => r'79fbc893ebdcc6adbd4c31ca4e8922a8f9832d4d';

@ProviderFor(connectivityPort)
final connectivityPortProvider = ConnectivityPortProvider._();

final class ConnectivityPortProvider
    extends
        $FunctionalProvider<
          ConnectivityPort,
          ConnectivityPort,
          ConnectivityPort
        >
    with $Provider<ConnectivityPort> {
  ConnectivityPortProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'connectivityPortProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$connectivityPortHash();

  @$internal
  @override
  $ProviderElement<ConnectivityPort> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ConnectivityPort create(Ref ref) {
    return connectivityPort(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ConnectivityPort value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ConnectivityPort>(value),
    );
  }
}

String _$connectivityPortHash() => r'04e789a3f2129f86ab9fa1f93774ff643ed43d7a';

@ProviderFor(remoteSyncClient)
final remoteSyncClientProvider = RemoteSyncClientProvider._();

final class RemoteSyncClientProvider
    extends
        $FunctionalProvider<
          RemoteSyncClient,
          RemoteSyncClient,
          RemoteSyncClient
        >
    with $Provider<RemoteSyncClient> {
  RemoteSyncClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'remoteSyncClientProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$remoteSyncClientHash();

  @$internal
  @override
  $ProviderElement<RemoteSyncClient> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  RemoteSyncClient create(Ref ref) {
    return remoteSyncClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(RemoteSyncClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<RemoteSyncClient>(value),
    );
  }
}

String _$remoteSyncClientHash() => r'f3a4b69bbe0aab03d3d257ea238bcc0494f5c4c2';

@ProviderFor(syncScheduler)
final syncSchedulerProvider = SyncSchedulerProvider._();

final class SyncSchedulerProvider
    extends $FunctionalProvider<SyncScheduler, SyncScheduler, SyncScheduler>
    with $Provider<SyncScheduler> {
  SyncSchedulerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncSchedulerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncSchedulerHash();

  @$internal
  @override
  $ProviderElement<SyncScheduler> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncScheduler create(Ref ref) {
    return syncScheduler(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncScheduler value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncScheduler>(value),
    );
  }
}

String _$syncSchedulerHash() => r'a720d1cabc32000895e584c83a69949fe1efb42a';

@ProviderFor(syncBatchRunner)
final syncBatchRunnerProvider = SyncBatchRunnerProvider._();

final class SyncBatchRunnerProvider
    extends
        $FunctionalProvider<SyncBatchRunner, SyncBatchRunner, SyncBatchRunner>
    with $Provider<SyncBatchRunner> {
  SyncBatchRunnerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'syncBatchRunnerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$syncBatchRunnerHash();

  @$internal
  @override
  $ProviderElement<SyncBatchRunner> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SyncBatchRunner create(Ref ref) {
    return syncBatchRunner(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SyncBatchRunner value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SyncBatchRunner>(value),
    );
  }
}

String _$syncBatchRunnerHash() => r'5d9884268f237616eda3f59fa40f86d43a6948d3';

@ProviderFor(offlineSync)
final offlineSyncProvider = OfflineSyncProvider._();

final class OfflineSyncProvider
    extends $FunctionalProvider<OfflineSync, OfflineSync, OfflineSync>
    with $Provider<OfflineSync> {
  OfflineSyncProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'offlineSyncProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$offlineSyncHash();

  @$internal
  @override
  $ProviderElement<OfflineSync> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  OfflineSync create(Ref ref) {
    return offlineSync(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(OfflineSync value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<OfflineSync>(value),
    );
  }
}

String _$offlineSyncHash() => r'60884ad605b65e462938498d92cb3b5659120491';

@ProviderFor(farmRecords)
final farmRecordsProvider = FarmRecordsProvider._();

final class FarmRecordsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<FarmNoteView>>,
          List<FarmNoteView>,
          Stream<List<FarmNoteView>>
        >
    with
        $FutureModifier<List<FarmNoteView>>,
        $StreamProvider<List<FarmNoteView>> {
  FarmRecordsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'farmRecordsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$farmRecordsHash();

  @$internal
  @override
  $StreamProviderElement<List<FarmNoteView>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<FarmNoteView>> create(Ref ref) {
    return farmRecords(ref);
  }
}

String _$farmRecordsHash() => r'402c748d2a9ad16ec91145a7ae1a520e7fbee599';

@ProviderFor(AppLocale)
final appLocaleProvider = AppLocaleProvider._();

final class AppLocaleProvider extends $NotifierProvider<AppLocale, Locale> {
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  AppLocale create() => AppLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Locale value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Locale>(value),
    );
  }
}

String _$appLocaleHash() => r'856a47a0661bffb49e8c8db873a25d072f5d6d98';

abstract class _$AppLocale extends $Notifier<Locale> {
  Locale build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Locale, Locale>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Locale, Locale>,
              Locale,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

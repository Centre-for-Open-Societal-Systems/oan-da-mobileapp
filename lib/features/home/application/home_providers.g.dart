// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// In-memory home screen. Rebuilds only when the locale changes.

@ProviderFor(homeDashboard)
final homeDashboardProvider = HomeDashboardProvider._();

/// In-memory home screen. Rebuilds only when the locale changes.

final class HomeDashboardProvider
    extends $FunctionalProvider<HomeDashboard, HomeDashboard, HomeDashboard>
    with $Provider<HomeDashboard> {
  /// In-memory home screen. Rebuilds only when the locale changes.
  HomeDashboardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeDashboardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeDashboardHash();

  @$internal
  @override
  $ProviderElement<HomeDashboard> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  HomeDashboard create(Ref ref) {
    return homeDashboard(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeDashboard value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeDashboard>(value),
    );
  }
}

String _$homeDashboardHash() => r'4dbaa1766c4056f477bfb4fd63ad3641cbb18c6a';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/data/local_account.dart';
import '../data/profile_api.dart';

class ProfileSnapshot {
  const ProfileSnapshot({this.profile, this.dashboard, this.message});

  final RemoteProfile? profile;
  final FarmerDashboard? dashboard;
  final String? message;
}

final remoteProfileProvider =
    AsyncNotifierProvider<RemoteProfileNotifier, ProfileSnapshot>(
      RemoteProfileNotifier.new,
    );

class RemoteProfileNotifier extends AsyncNotifier<ProfileSnapshot> {
  @override
  Future<ProfileSnapshot> build() {
    ref.keepAlive();
    ref.watch(accountRevisionProvider);
    return _load();
  }

  Future<void> reload() async {
    state = AsyncData<ProfileSnapshot>(await _load());
  }

  Future<ProfileSnapshot> _load() async {
    if (!await ref.read(connectivityPortProvider).isOnline) {
      return const ProfileSnapshot();
    }
    final ProfileApi api = ProfileApi(ref.read(apiClientProvider));
    try {
      await ref.read(accountStoreProvider).keepSession(await api.refresh());
    } on Object {
      // The profile request still runs with the current session.
    }
    RemoteProfile? profile;
    FarmerDashboard? dashboard;
    String? message;
    try {
      final result = await api.load();
      profile = profileFromResponse(result.json);
      message = profile == null ? result.message : null;
    } on Object {
      profile = null;
    }
    try {
      dashboard = dashboardFromResponse((await api.dashboard()).json);
    } on Object {
      dashboard = null;
    }
    if (profile != null || dashboard != null) {
      return ProfileSnapshot(
        profile: profile,
        dashboard: dashboard,
        message: message,
      );
    }
    return ProfileSnapshot(message: message);
  }
}

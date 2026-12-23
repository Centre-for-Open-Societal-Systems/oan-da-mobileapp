import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../da/application/da_home.dart';
import '../../profile/application/farmer_profile.dart';
import '../../profile/application/remote_profile.dart';
import '../data/local_account.dart';

/// Clears the previous account's cached name, profile, and DA home snapshot.
Future<void> clearSignedInUser(WidgetRef ref) async {
  await ref.read(farmerProfileProvider.notifier).clear();
  await ref.read(accountStoreProvider).clearSession();
  ref.invalidate(daHomeProvider);
  ref.invalidate(remoteProfileProvider);
}

/// Whether this phone has an active farmer session.
///
/// Starts signed in so farmers who already use the app are not sent back to
/// sign-in. A saved `out` value, or [FarmerSessionNotifier.signOut], shows
/// the sign-in screen.
final farmerSessionProvider = NotifierProvider<FarmerSessionNotifier, bool>(
  FarmerSessionNotifier.new,
);

class FarmerSessionNotifier extends Notifier<bool> {
  static const String storageKey = 'farmer_session';
  static const String emailKey = 'farmer_sign_in_email';

  bool _dirty = false;

  @override
  bool build() {
    _restore();
    return true;
  }

  Future<void> signIn({required bool rememberEmail, String? email}) async {
    _dirty = true;
    state = true;
    final database = ref.read(appDatabaseProvider);
    await database.writeSetting(storageKey, 'in');
    final String trimmed = email?.trim() ?? '';
    await database.writeSetting(
      emailKey,
      rememberEmail && trimmed.isNotEmpty ? trimmed : '',
    );
  }

  Future<void> signOut() async {
    _dirty = true;
    state = false;
    await ref.read(appDatabaseProvider).writeSetting(storageKey, 'out');
  }

  Future<String?> rememberedEmail() {
    return ref.read(appDatabaseProvider).readSetting(emailKey);
  }

  Future<void> _restore() async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    if (_dirty || !ref.mounted) {
      return;
    }
    state = raw != 'out';
  }
}

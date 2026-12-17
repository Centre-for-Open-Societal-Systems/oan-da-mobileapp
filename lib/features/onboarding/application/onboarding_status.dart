import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

/// Whether the farmer has finished or skipped the intro.
///
/// `null` while the saved value is still loading, `false` on a first launch,
/// and `true` after Next on the last page or Skip.
final onboardingCompletedProvider = NotifierProvider<OnboardingNotifier, bool?>(
  OnboardingNotifier.new,
);

class OnboardingNotifier extends Notifier<bool?> {
  static const String storageKey = 'onboarding_complete';

  bool _dirty = false;

  @override
  bool? build() {
    _restore();
    return null;
  }

  Future<void> complete() async {
    _dirty = true;
    state = true;
    await ref.read(appDatabaseProvider).writeSetting(storageKey, 'true');
  }

  Future<void> _restore() async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    if (_dirty || !ref.mounted) {
      return;
    }
    state = raw == 'true';
  }
}

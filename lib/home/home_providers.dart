import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../l10n/app_localizations.dart';
import '../providers/app_providers.dart';
import 'home_dashboard.dart';

part 'home_providers.g.dart';

/// In-memory home screen. Rebuilds only when the locale changes.
@Riverpod(keepAlive: true)
HomeDashboard homeDashboard(Ref ref) {
  final Locale locale = ref.watch(appLocaleProvider);
  return HomeDashboard.from(lookupAppLocalizations(locale));
}

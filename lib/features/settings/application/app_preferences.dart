import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';

class AppPreferences {
  const AppPreferences({
    this.highContrast = false,
    this.darkMode = false,
    this.notifications = true,
    this.readScreen = true,
    this.homeColumns = 4,
  });

  final bool highContrast;
  final bool darkMode;
  final bool notifications;
  final bool readScreen;

  /// Services on Home. Only 3 or 4.
  final int homeColumns;

  AppPreferences copyWith({
    bool? highContrast,
    bool? darkMode,
    bool? notifications,
    bool? readScreen,
    int? homeColumns,
  }) {
    return AppPreferences(
      highContrast: highContrast ?? this.highContrast,
      darkMode: darkMode ?? this.darkMode,
      notifications: notifications ?? this.notifications,
      readScreen: readScreen ?? this.readScreen,
      homeColumns: homeColumns ?? this.homeColumns,
    );
  }

  String encode() {
    return jsonEncode(<String, Object>{
      'highContrast': highContrast,
      'darkMode': darkMode,
      'notifications': notifications,
      'readScreen': readScreen,
      'homeColumns': homeColumns,
    });
  }

  static AppPreferences decode(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return const AppPreferences();
      }
      return AppPreferences(
        highContrast: decoded['highContrast'] == true,
        darkMode: decoded['darkMode'] == true,
        notifications: decoded['notifications'] != false,
        readScreen: decoded['readScreen'] != false,
        homeColumns: decoded['homeColumns'] == 3 ? 3 : 4,
      );
    } on Object {
      return const AppPreferences();
    }
  }
}

final appPreferencesProvider =
    NotifierProvider<AppPreferencesNotifier, AppPreferences>(
      AppPreferencesNotifier.new,
    );

class AppPreferencesNotifier extends Notifier<AppPreferences> {
  static const String storageKey = 'app_preferences';

  bool _dirty = false;

  @override
  AppPreferences build() {
    _restore();
    return const AppPreferences();
  }

  Future<void> setHighContrast(bool value) {
    return _update(state.copyWith(highContrast: value));
  }

  Future<void> setDarkMode(bool value) {
    return _update(state.copyWith(darkMode: value));
  }

  Future<void> setNotifications(bool value) {
    return _update(state.copyWith(notifications: value));
  }

  Future<void> setReadScreen(bool value) {
    return _update(state.copyWith(readScreen: value));
  }

  Future<void> setHomeColumns(int value) {
    return _update(state.copyWith(homeColumns: value == 3 ? 3 : 4));
  }

  Future<void> _update(AppPreferences next) async {
    _dirty = true;
    state = next;
    await ref.read(appDatabaseProvider).writeSetting(storageKey, next.encode());
  }

  Future<void> _restore() async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    if (_dirty || raw == null || raw.trim().isEmpty) {
      return;
    }
    state = AppPreferences.decode(raw);
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';

/// Farmer photo links seen in farmer lists during this session.
///
/// Visit, assignment and beneficiary rows carry only a farmer id, so their
/// avatars look the photo up here. Links are signed and expire after an hour.
class FarmerPhotoCache extends ChangeNotifier {
  FarmerPhotoCache._();

  static final FarmerPhotoCache instance = FarmerPhotoCache._();

  static const Duration _fresh = Duration(minutes: 45);

  final Map<String, ({String url, DateTime at})> _photos =
      <String, ({String url, DateTime at})>{};
  DateTime? _loadedAt;
  Future<void>? _loading;

  /// Photo link for the first known id in [ids], or empty.
  String of(Iterable<String> ids) {
    final DateTime now = DateTime.now();
    for (final String id in ids) {
      final ({String url, DateTime at})? photo = _photos[id.trim()];
      if (photo != null &&
          photo.url.isNotEmpty &&
          now.difference(photo.at) < _fresh) {
        return photo.url;
      }
    }
    return '';
  }

  /// Records what one farmer row said. An empty [url] forgets an old link.
  void remember(Iterable<String> ids, String url) {
    final DateTime now = DateTime.now();
    bool changed = false;
    for (final String raw in ids) {
      final String id = raw.trim();
      if (id.isEmpty) {
        continue;
      }
      final String before = _photos[id]?.url ?? '';
      if (url.isEmpty) {
        _photos.remove(id);
      } else {
        _photos[id] = (url: url, at: now);
      }
      changed = changed || before != url;
    }
    if (changed) {
      scheduleMicrotask(notifyListeners);
    }
  }

  /// Runs [load] once while its links are fresh. [load] returns whether the
  /// farmer list arrived; a failed load is tried again next time.
  Future<void> ensureLoaded(Future<bool> Function() load) {
    final DateTime? loadedAt = _loadedAt;
    if (loadedAt != null && DateTime.now().difference(loadedAt) < _fresh) {
      return Future<void>.value();
    }
    return _loading ??= Future<void>.microtask(() => _run(load));
  }

  @visibleForTesting
  void clear() {
    _photos.clear();
    _loadedAt = null;
    _loading = null;
  }

  Future<void> _run(Future<bool> Function() load) async {
    try {
      if (await load()) {
        _loadedAt = DateTime.now();
      }
    } on Object {
      // Avatars keep their initials.
    } finally {
      _loading = null;
    }
  }
}

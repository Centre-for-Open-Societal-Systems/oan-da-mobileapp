import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/database/app_database.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/list_paging.dart';
import '../../../core/sync/connectivity_port.dart';
import '../../auth/application/auth_providers.dart';
import '../data/notification_catalog.dart';
import '../data/notifications_api.dart';

/// Loads the inbox from the gateway and keeps the last list on this phone.
class NotificationInbox {
  NotificationInbox({
    required this.api,
    required this.database,
    required this.connectivity,
  });

  static const String storageKey = 'notifications_cache';

  final NotificationsApi api;
  final AppDatabase database;
  final ConnectivityPort connectivity;

  Future<List<FarmerNotice>> load() async {
    final List<FarmerNotice>? cached = await _read();
    if (!await connectivity.isOnline) {
      return cached ?? const <FarmerNotice>[];
    }
    final List<FarmerNotice> remote = <FarmerNotice>[];
    const int limit = 20;
    var start = 0;
    for (var page = 0; page < 50; page++) {
      final ApiResult result = await api.list(limit: limit, start: start);
      if (!result.ok) {
        if (remote.isEmpty) {
          return cached ?? const <FarmerNotice>[];
        }
        break;
      }
      final List<FarmerNotice> batch = noticesFromResponse(result.json);
      remote.addAll(batch);
      if (!shouldFetchNextPage(
        pageLength: batch.length,
        pageSize: limit,
        loaded: remote.length,
        total: listTotalFromMeta(result.json),
      )) {
        break;
      }
      start += batch.length;
    }
    await _write(remote);
    return remote;
  }

  Future<void> markRead(String id) {
    return markAll(<String>[id]);
  }

  Future<void> markAll(List<String> ids) async {
    final Set<String> marked = ids.where((String id) => id.isNotEmpty).toSet();
    if (marked.isEmpty) {
      return;
    }
    final List<FarmerNotice> current = await _read() ?? <FarmerNotice>[];
    await _write(<FarmerNotice>[
      for (final FarmerNotice notice in current)
        if (marked.contains(notice.id)) notice.copyWith(read: true) else notice,
    ]);
    if (!await connectivity.isOnline) {
      return;
    }
    await api.markRead(marked.toList());
  }

  Future<void> deleteAll() async {
    await _write(const <FarmerNotice>[]);
    if (!await connectivity.isOnline) {
      return;
    }
    await api.deleteAll();
  }

  Future<List<FarmerNotice>?> _read() async {
    final String? raw = await database.readSetting(storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }
      final List<FarmerNotice> notices = <FarmerNotice>[];
      for (final Object? item in decoded) {
        final FarmerNotice? notice = _fromCache(item);
        if (notice != null) {
          notices.add(notice);
        }
      }
      return notices;
    } on Object {
      return null;
    }
  }

  Future<void> _write(List<FarmerNotice> notices) {
    return database.writeSetting(
      storageKey,
      jsonEncode(<Object?>[
        for (final FarmerNotice notice in notices) _toCache(notice),
      ]),
    );
  }
}

Map<String, Object?> _toCache(FarmerNotice notice) {
  return <String, Object?>{
    'id': notice.id,
    'kind': notice.kind.name,
    'title': notice.title,
    'message': notice.message,
    'action': notice.action,
    'read': notice.read,
    'createdAt': notice.createdAt,
  };
}

FarmerNotice? _fromCache(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final String id = raw['id'] is String ? (raw['id'] as String).trim() : '';
  final String title = raw['title'] is String
      ? (raw['title'] as String).trim()
      : '';
  if (id.isEmpty || title.isEmpty) {
    return null;
  }
  final String kindName = raw['kind'] is String ? raw['kind'] as String : '';
  return FarmerNotice(
    id: id,
    kind: NoticeKind.values.asNameMap()[kindName] ?? NoticeKind.system,
    title: title,
    message: raw['message'] is String ? raw['message'] as String : '',
    action: raw['action'] == true,
    read: raw['read'] == true,
    createdAt: raw['createdAt'] is String ? raw['createdAt'] as String : '',
  );
}

final notificationInboxProvider = Provider<NotificationInbox>((Ref ref) {
  return NotificationInbox(
    api: NotificationsApi(ref.watch(apiClientProvider)),
    database: ref.watch(appDatabaseProvider),
    connectivity: ref.watch(connectivityPortProvider),
  );
});

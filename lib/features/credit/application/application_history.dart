import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../data/applications_api.dart';
import '../data/credit_catalog.dart';

/// Application history from the proxy, with the bundled list kept offline.
class ApplicationHistory extends Notifier<List<CreditApplication>> {
  static const String storageKey = 'application_history_cache';

  @override
  List<CreditApplication> build() {
    ref.keepAlive();
    unawaited(_refresh());
    return creditApplications;
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final List<CreditApplication>? cached = await _read();
    if (!await ref.read(connectivityPortProvider).isOnline) {
      _show(cached);
      return;
    }
    final ApiResult result = await ApplicationsApi(
      ref.read(apiClientProvider),
    ).list();
    if (!result.ok) {
      _show(cached);
      return;
    }
    final List<CreditApplication> remote = applicationsFromResponse(result.json);
    if (remote.isEmpty) {
      _show(cached);
      return;
    }
    _show(remote);
    await _write(remote);
  }

  void _show(List<CreditApplication>? applications) {
    if (applications == null || applications.isEmpty) {
      return;
    }
    state = applications;
  }

  Future<List<CreditApplication>?> _read() async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return null;
      }
      final List<CreditApplication> applications = <CreditApplication>[];
      for (final Object? item in decoded) {
        final CreditApplication? application = _fromCache(item);
        if (application != null) {
          applications.add(application);
        }
      }
      return applications;
    } on Object {
      return null;
    }
  }

  Future<void> _write(List<CreditApplication> applications) {
    return ref.read(appDatabaseProvider).writeSetting(
      storageKey,
      jsonEncode(<Object?>[
        for (final CreditApplication item in applications)
          <String, Object?>{
            'id': item.id,
            'title': item.title,
            'subtitle': item.subtitle,
            'status': item.status,
            'statusLabel': item.statusLabel,
          },
      ]),
    );
  }
}

CreditApplication? _fromCache(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final String id = raw['id'] is String ? (raw['id'] as String).trim() : '';
  if (id.isEmpty) {
    return null;
  }
  return CreditApplication(
    id: id,
    title: raw['title'] is String ? raw['title'] as String : '',
    subtitle: raw['subtitle'] is String ? raw['subtitle'] as String : '',
    status: raw['status'] is String ? raw['status'] as String : 'open',
    statusLabel: raw['statusLabel'] is String ? raw['statusLabel'] as String : '',
  );
}

final applicationHistoryProvider =
    NotifierProvider<ApplicationHistory, List<CreditApplication>>(
      ApplicationHistory.new,
    );

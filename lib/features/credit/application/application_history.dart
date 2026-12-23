import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/list_paging.dart';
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
    return const <CreditApplication>[];
  }

  /// True until the first history read finishes.
  bool loading = true;

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    try {
      final List<CreditApplication>? cached = await _read();
      if (!ref.mounted) {
        return;
      }
      if (!await ref.read(connectivityPortProvider).isOnline) {
        _show(cached);
        return;
      }
      final ApplicationsApi api = ApplicationsApi(ref.read(apiClientProvider));
      final List<CreditApplication> remote = <CreditApplication>[];
      const int pageSize = 100;
      var failed = false;
      for (var page = 1; page <= 50; page++) {
        final ApiResult result = await api.list(page: page, pageSize: pageSize);
        if (!ref.mounted) {
          return;
        }
        if (!result.ok) {
          failed = remote.isEmpty;
          break;
        }
        final List<CreditApplication> batch = applicationsFromResponse(
          result.json,
        );
        remote.addAll(batch);
        if (!shouldFetchNextPage(
          pageLength: batch.length,
          pageSize: pageSize,
          loaded: remote.length,
          total: listTotalFromMeta(result.json),
        )) {
          break;
        }
      }
      await api.metadata();
      if (!ref.mounted) {
        return;
      }
      if (failed) {
        _show(cached);
        return;
      }
      if (remote.isEmpty) {
        _show(cached);
        return;
      }
      _show(remote);
      await _write(remote);
    } on Object {
      if (!ref.mounted) {
        return;
      }
      _show(await _read());
    }
  }

  void _show(List<CreditApplication>? applications) {
    if (!ref.mounted) {
      return;
    }
    loading = false;
    if (applications == null || applications.isEmpty) {
      state = const <CreditApplication>[];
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
    return ref
        .read(appDatabaseProvider)
        .writeSetting(
          storageKey,
          jsonEncode(<Object?>[
            for (final CreditApplication item in applications)
              <String, Object?>{
                'id': item.id,
                'title': item.title,
                'subtitle': item.subtitle,
                'status': item.status,
                'statusLabel': item.statusLabel,
                'amount': item.amount,
                'productName': item.productName,
                'loanProduct': item.loanProduct,
                'loanType': item.loanType,
                'bank': item.bank,
                'created': item.created,
                'purpose': item.purpose,
                'currentStep': item.currentStep,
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
    statusLabel: raw['statusLabel'] is String
        ? raw['statusLabel'] as String
        : '',
    amount: raw['amount'] is String ? raw['amount'] as String : '',
    productName: raw['productName'] is String
        ? raw['productName'] as String
        : '',
    loanProduct: raw['loanProduct'] is String
        ? raw['loanProduct'] as String
        : '',
    loanType: raw['loanType'] is String ? raw['loanType'] as String : '',
    bank: raw['bank'] is String ? raw['bank'] as String : '',
    created: raw['created'] is String ? raw['created'] as String : '',
    purpose: raw['purpose'] is String ? raw['purpose'] as String : '',
    currentStep: raw['currentStep'] is num
        ? (raw['currentStep'] as num).round()
        : 0,
  );
}

final applicationHistoryProvider =
    NotifierProvider<ApplicationHistory, List<CreditApplication>>(
      ApplicationHistory.new,
    );

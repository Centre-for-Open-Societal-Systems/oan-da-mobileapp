import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/network/api_result.dart';
import '../../auth/application/auth_providers.dart';
import '../data/catalog_api.dart';
import '../data/credit_catalog.dart';

/// Loan offers from the catalog, with the bundled list kept for offline use.
class LoanOffers extends Notifier<List<LoanProduct>> {
  static const String storageKey = 'loan_offers_cache';

  /// True until the first catalog read finishes. The sample list stays hidden.
  bool loading = true;

  @override
  List<LoanProduct> build() {
    ref.keepAlive();
    unawaited(_refresh());
    return const <LoanProduct>[];
  }

  Future<void> refresh() => _refresh();

  Future<void> _refresh() async {
    final List<LoanProduct>? cached = await _read();
    if (!ref.mounted) {
      return;
    }
    if (!await ref.read(connectivityPortProvider).isOnline) {
      _show(cached);
      return;
    }
    if (cached != null && cached.isNotEmpty) {
      _show(cached, stillLoading: true);
    }
    final ApiResult result = await CatalogApi(ref.read(apiClientProvider))
        .products();
    if (!ref.mounted) {
      return;
    }
    if (!result.ok) {
      _show(cached);
      return;
    }
    final List<LoanProduct> remote = productsFromResponse(result.json);
    if (remote.isEmpty) {
      _show(cached);
      return;
    }
    await _write(remote);
    _show(remote);
  }

  void _show(List<LoanProduct>? products, {bool stillLoading = false}) {
    if (!ref.mounted) {
      return;
    }
    loading = stillLoading;
    if (products == null || products.isEmpty) {
      state = <LoanProduct>[];
      return;
    }
    rememberLoanOffers(products);
    state = List<LoanProduct>.of(products);
  }

  Future<List<LoanProduct>?> _read() async {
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
      final List<LoanProduct> products = <LoanProduct>[];
      for (final Object? item in decoded) {
        final LoanProduct? product = _fromCache(item);
        if (product != null) {
          products.add(product);
        }
      }
      return products;
    } on Object {
      return null;
    }
  }

  Future<void> _write(List<LoanProduct> products) {
    return ref
        .read(appDatabaseProvider)
        .writeSetting(
          storageKey,
          jsonEncode(<Object?>[
            for (final LoanProduct product in products)
              <String, Object?>{
                'id': product.id,
                'name': product.name,
                'shortName': product.shortName,
                'categoryId': product.categoryId,
                'amount': product.amount,
                'apr': product.apr,
                'interest': product.interest,
                'tenure': product.tenure,
                'needsIncomeConsent': product.needsIncomeConsent,
              },
          ]),
        );
  }
}

LoanProduct? _fromCache(Object? raw) {
  if (raw is! Map) {
    return null;
  }
  final String id = raw['id'] is String ? (raw['id'] as String).trim() : '';
  final String name = raw['name'] is String
      ? (raw['name'] as String).trim()
      : '';
  if (id.isEmpty || name.isEmpty) {
    return null;
  }
  return LoanProduct(
    id: id,
    name: name,
    shortName: raw['shortName'] is String ? raw['shortName'] as String : name,
    categoryId: raw['categoryId'] is String
        ? raw['categoryId'] as String
        : 'other',
    amount: raw['amount'] is String ? raw['amount'] as String : '',
    apr: raw['apr'] is String ? raw['apr'] as String : '',
    interest: raw['interest'] is String ? raw['interest'] as String : '',
    tenure: raw['tenure'] is String ? raw['tenure'] as String : '',
    needsIncomeConsent: raw['needsIncomeConsent'] == true,
  );
}

final loanOffersProvider = NotifierProvider<LoanOffers, List<LoanProduct>>(
  LoanOffers.new,
);

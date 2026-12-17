import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/l10n/app_localizations.dart';
import '../data/market_catalog.dart';

class CartLine {
  const CartLine({
    required this.title,
    required this.quantity,
    required this.unitPrice,
    this.marketplaceId,
    this.photoBase64,
  });

  final String title;
  final int quantity;
  final int unitPrice;
  final String? marketplaceId;
  final String? photoBase64;

  int get total => quantity * unitPrice;

  CartLine copyWith({int? quantity}) {
    return CartLine(
      title: title,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice,
      marketplaceId: marketplaceId,
      photoBase64: photoBase64,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'title': title,
      'quantity': quantity,
      'unitPrice': unitPrice,
      'marketplaceId': marketplaceId,
      'photo': photoBase64,
    };
  }

  static CartLine? fromJson(Object? raw) {
    if (raw is! Map) {
      return null;
    }
    final String? title = raw['title'] as String?;
    final int? quantity = raw['quantity'] as int?;
    final int? unitPrice = raw['unitPrice'] as int?;
    if (title == null ||
        title.isEmpty ||
        quantity == null ||
        quantity < 1 ||
        unitPrice == null ||
        unitPrice < 1) {
      return null;
    }
    return CartLine(
      title: title,
      quantity: quantity,
      unitPrice: unitPrice,
      marketplaceId: raw['marketplaceId'] as String?,
      photoBase64: raw['photo'] as String?,
    );
  }
}

/// Posted listings stay on this phone. The sample lines stay behind them.
class MarketCart extends Notifier<List<CartLine>> {
  static const String storageKey = 'market_listings';

  List<CartLine> _posted = <CartLine>[];
  Future<void>? _loading;
  bool _changed = false;

  @override
  List<CartLine> build() {
    ref.keepAlive();
    final List<CartLine> sample = _sample();
    _loading = _restore(sample);
    return <CartLine>[..._posted, ...sample];
  }

  List<CartLine> _sample() {
    final AppLocalizations l10n = lookupAppLocalizations(
      ref.watch(appLocaleProvider),
    );
    return <CartLine>[
      _line(l10n, gradeById('teff-white')!, 2),
      _line(l10n, gradeById('coffee-washed')!, 1),
    ];
  }

  Future<void> add({
    required String title,
    required int quantity,
    required int price,
    String? marketplaceId,
    String? photoBase64,
  }) {
    _changed = true;
    final CartLine line = CartLine(
      title: title,
      quantity: quantity,
      unitPrice: price,
      marketplaceId: marketplaceId,
      photoBase64: photoBase64,
    );
    _posted = <CartLine>[line, ..._posted];
    state = <CartLine>[line, ...state];
    return _commit();
  }

  Future<void> _commit() async {
    await _loading;
    await _writePosted();
  }

  Future<void> setQuantity(int index, int quantity) async {
    await _loading;
    if (quantity < 1 || index < 0 || index >= state.length) {
      return;
    }
    state = <CartLine>[
      for (int i = 0; i < state.length; i++)
        if (i == index) state[i].copyWith(quantity: quantity) else state[i],
    ];
    if (index < _posted.length) {
      _posted = state.take(_posted.length).toList();
      await _writePosted();
    }
  }

  Future<void> _restore(List<CartLine> sample) async {
    final String? raw = await ref
        .read(appDatabaseProvider)
        .readSetting(storageKey);
    if (_changed) {
      return;
    }
    _posted = _decode(raw);
    state = <CartLine>[..._posted, ...sample];
  }

  Future<void> _writePosted() {
    return ref
        .read(appDatabaseProvider)
        .writeSetting(
          storageKey,
          jsonEncode(<Object?>[for (final CartLine line in _posted) line.toJson()]),
        );
  }

  List<CartLine> _decode(String? raw) {
    if (raw == null || raw.isEmpty) {
      return <CartLine>[];
    }
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) {
        return <CartLine>[];
      }
      return <CartLine>[
        for (final Object? item in decoded)
          if (CartLine.fromJson(item) != null) CartLine.fromJson(item)!,
      ];
    } on Object {
      return <CartLine>[];
    }
  }
}

CartLine _line(AppLocalizations l10n, MarketGrade grade, int quantity) {
  return CartLine(
    title: gradeTitle(l10n, grade),
    quantity: quantity,
    unitPrice: grade.price,
  );
}

final marketCartProvider = NotifierProvider<MarketCart, List<CartLine>>(
  MarketCart.new,
);

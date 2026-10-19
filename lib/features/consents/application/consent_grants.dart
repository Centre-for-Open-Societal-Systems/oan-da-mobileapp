import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which organization shares are on, apart from income consent.
///
/// Income stays on [incomeConsentProvider] so a grant here also unlocks the
/// CBE input loan.
class ConsentGrants extends Notifier<ConsentGrantState> {
  @override
  ConsentGrantState build() => ConsentGrantState.initial();

  void setShare(String orgId, String shareId, bool value) {
    state = state.copyWith(
      shares: <String, bool>{...state.shares, '$orgId.$shareId': value},
    );
  }

  void markActive(String orgId, bool value) {
    state = state.copyWith(
      active: <String, bool>{...state.active, orgId: value},
    );
  }

  void revoke(String orgId) {
    final Map<String, bool> shares = <String, bool>{
      for (final MapEntry<String, bool> entry in state.shares.entries)
        entry.key: entry.key.startsWith('$orgId.') ? false : entry.value,
    };
    state = state.copyWith(
      shares: shares,
      active: <String, bool>{...state.active, orgId: false},
    );
  }

  void grantAwashTransaction() {
    setShare('awash', 'transaction', true);
  }

  void setCategory(String id, bool value) {
    state = state.copyWith(
      categories: <String, bool>{...state.categories, id: value},
    );
  }
}

class ConsentGrantState {
  const ConsentGrantState({
    required this.shares,
    required this.active,
    required this.categories,
  });

  factory ConsentGrantState.initial() {
    return const ConsentGrantState(
      shares: <String, bool>{
        'cbo.crop': true,
        'cbo.land': true,
        'awash.fayda': true,
        'awash.transaction': false,
        'ata.buyer': true,
        'ata.commodity': true,
        'ata.contact': false,
        'ethio.phone': true,
        'ethio.alerts': true,
        'nmis.prices': false,
        'nmis.location': false,
      },
      active: <String, bool>{
        'cbo': true,
        'awash': true,
        'ata': false,
        'ethio': true,
        'nmis': false,
      },
      categories: <String, bool>{'credit': true, 'market': true, 'sms': false},
    );
  }

  final Map<String, bool> shares;
  final Map<String, bool> active;
  final Map<String, bool> categories;

  bool share(String orgId, String shareId) =>
      shares['$orgId.$shareId'] ?? false;

  bool isActive(String orgId) => active[orgId] ?? false;

  bool category(String id) => categories[id] ?? false;

  int grantedCount(String orgId, {required bool income}) {
    final int own = shares.entries
        .where(
          (MapEntry<String, bool> entry) =>
              entry.key.startsWith('$orgId.') && entry.value,
        )
        .length;
    return orgId == 'cbo' ? own + (income ? 1 : 0) : own;
  }

  ConsentGrantState copyWith({
    Map<String, bool>? shares,
    Map<String, bool>? active,
    Map<String, bool>? categories,
  }) {
    return ConsentGrantState(
      shares: shares ?? this.shares,
      active: active ?? this.active,
      categories: categories ?? this.categories,
    );
  }
}

final consentGrantsProvider =
    NotifierProvider<ConsentGrants, ConsentGrantState>(ConsentGrants.new);

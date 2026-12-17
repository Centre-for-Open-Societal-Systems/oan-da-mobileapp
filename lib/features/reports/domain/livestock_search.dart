import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'crop_geo.dart';

/// Farmer and place ids taken from `GET /farmers/{id}/livestock`.
class LivestockSearch {
  const LivestockSearch({
    required this.farmerId,
    required this.name,
    required this.place,
    required this.regionId,
    required this.zoneId,
    required this.woredaId,
    this.values = const <String, String>{},
  });

  final String farmerId;
  final String name;
  final String place;
  final String regionId;
  final String zoneId;
  final String woredaId;

  /// Scalar strings from the first placed livestock record, keyed by field name.
  final Map<String, String> values;
}

/// First farmer name and region, zone, and woreda ids in a livestock payload.
LivestockSearch? livestockSearchFromResponse(
  Map<String, Object?>? json,
  String fallbackId,
) {
  final Object? data = json?['data'];
  final Object? livestock = data is Map ? data['livestock'] : null;
  if (livestock is! List) {
    return null;
  }
  final _Hit hit = _Hit();
  _walk(livestock, hit);
  if (hit.farmerId.isEmpty &&
      hit.name.isEmpty &&
      hit.regionId.isEmpty &&
      hit.zoneId.isEmpty &&
      hit.woredaId.isEmpty) {
    return null;
  }
  final String id = hit.farmerId.isNotEmpty ? hit.farmerId : fallbackId;
  final String place = <String>[
    hit.kebele,
    hit.woreda,
    hit.region,
  ].where((String part) => part.isNotEmpty).join(' · ');
  return LivestockSearch(
    farmerId: id,
    name: hit.name.isEmpty ? id : hit.name,
    place: place,
    regionId: hit.regionId,
    zoneId: hit.zoneId,
    woredaId: hit.woredaId,
    values: <String, String>{'farmer_id': id, ...hit.values},
  );
}

/// Values copied from the livestock search so Edit can lock auto-filled fields.
class LivestockPrefillNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() => const <String, String>{};

  void save(Map<String, String> next) {
    state = Map<String, String>.unmodifiable(next);
  }

  void clear() => state = const <String, String>{};
}

final livestockPrefillProvider =
    NotifierProvider<LivestockPrefillNotifier, Map<String, String>>(
      LivestockPrefillNotifier.new,
    );

class LivestockGeoListsNotifier extends Notifier<CropGeoLists> {
  @override
  CropGeoLists build() => const CropGeoLists();

  void save(CropGeoLists next) => state = next;
}

final livestockGeoListsProvider =
    NotifierProvider<LivestockGeoListsNotifier, CropGeoLists>(
      LivestockGeoListsNotifier.new,
    );

class _Hit {
  String farmerId = '';
  String name = '';
  String region = '';
  String zone = '';
  String woreda = '';
  String kebele = '';
  String regionId = '';
  String zoneId = '';
  String woredaId = '';
  bool placed = false;
  final Map<String, String> values = <String, String>{};
}

const List<String> _prefillKeys = <String>[
  'fayda_id',
  'surveyor_name',
  'surveyor_mobile_number',
  'supervisor_name',
  'supervisor_mobile_number',
  'latitude',
  'longitude',
];

void _walk(Object? node, _Hit hit) {
  if (node is List) {
    for (final Object? item in node) {
      _walk(item, hit);
    }
    return;
  }
  if (node is! Map) {
    return;
  }
  _consider(node, hit);
  for (final Object? value in node.values) {
    if (value is List || value is Map) {
      _walk(value, hit);
    }
  }
}

void _consider(Map<dynamic, dynamic> row, _Hit hit) {
  hit.farmerId = hit.farmerId.isEmpty ? _text(row['farmer_id']) : hit.farmerId;
  hit.name = hit.name.isEmpty ? _text(row['farmer_name']) : hit.name;
  if (hit.placed || _text(row['region_id']).isEmpty) {
    return;
  }
  hit.placed = true;
  hit.regionId = _text(row['region_id']);
  hit.zoneId = _text(row['zone_id']);
  hit.woredaId = _text(row['woreda_id']);
  hit.region = _text(row['region']);
  hit.zone = _text(row['zone']);
  hit.woreda = _text(row['woreda']);
  hit.kebele = _text(row['kebele']);
  _put(hit, 'region', hit.region);
  _put(hit, 'zone', hit.zone);
  _put(hit, 'woreda', hit.woreda);
  _put(hit, 'kebele', hit.kebele);
  for (final String key in _prefillKeys) {
    final String text = _text(row[key]);
    _put(hit, key, text);
  }
}

void _put(_Hit hit, String key, String value) {
  if (value.isNotEmpty) {
    hit.values[key] = value;
  }
}

String _text(Object? value) {
  if (value is num) {
    return value.toString();
  }
  if (value is! String) {
    return '';
  }
  final String text = value.trim();
  if (text.isEmpty || text == 'null') {
    return '';
  }
  return text;
}

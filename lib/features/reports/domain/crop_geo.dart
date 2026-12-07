import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One region, zone, woreda, or kebele from crop-sown geo levels.
class CropGeoValue {
  const CropGeoValue({required this.id, required this.name});

  final String id;
  final String name;
}

/// Places loaded when Edit opens, kept for the crop farmer screens.
class CropGeoLists {
  const CropGeoLists({
    this.regions = const <CropGeoValue>[],
    this.zones = const <CropGeoValue>[],
    this.woredas = const <CropGeoValue>[],
    this.kebeles = const <CropGeoValue>[],
  });

  final List<CropGeoValue> regions;
  final List<CropGeoValue> zones;
  final List<CropGeoValue> woredas;
  final List<CropGeoValue> kebeles;
}

class CropGeoListsNotifier extends Notifier<CropGeoLists> {
  int epoch = 0;

  @override
  CropGeoLists build() => const CropGeoLists();

  void save(CropGeoLists next) {
    epoch++;
    state = next;
  }
}

final cropGeoListsProvider =
    NotifierProvider<CropGeoListsNotifier, CropGeoLists>(
      CropGeoListsNotifier.new,
    );

/// `values` on `GET /crop-sown/geo-level-values`.
List<CropGeoValue> cropGeoValuesFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is Map ? data['values'] : null;
  if (rows is! List) {
    return const <CropGeoValue>[];
  }
  return <CropGeoValue>[
    for (final Object? row in rows)
      if (row is Map)
        if (_text(row['level_value_mnemonic']) ?? _text(row['level_value_id'])
            case final String name)
          CropGeoValue(id: _text(row['level_value_id']) ?? '', name: name),
  ];
}

String? _text(Object? value) {
  if (value is! String) {
    return null;
  }
  final String text = value.trim();
  if (text.isEmpty || text == 'null') {
    return null;
  }
  return text;
}

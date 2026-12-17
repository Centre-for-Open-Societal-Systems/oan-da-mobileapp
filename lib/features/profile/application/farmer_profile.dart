import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../app/providers.dart';

const List<String> cropCatalog = <String>[
  'teff',
  'maize',
  'wheat',
  'sorghum',
  'barley',
  'coffee',
  'sesame',
  'chickpea',
];

const List<String> livestockCatalog = <String>[
  'cattle',
  'sheep',
  'goat',
  'poultry',
];

class FarmerProfile {
  const FarmerProfile({
    required this.name,
    required this.faydaId,
    required this.location,
    required this.landHectares,
    required this.cropIds,
    required this.livestockIds,
    required this.saved,
  });

  static const FarmerProfile defaults = FarmerProfile(
    name: 'Abebe Kebede',
    faydaId: 'FY-2026-XXXX',
    location: 'Akaki Kality, Addis Ababa',
    landHectares: '2.5',
    cropIds: <String>['teff', 'wheat'],
    livestockIds: <String>['cattle'],
    saved: false,
  );

  final String name;
  final String faydaId;
  final String location;
  final String landHectares;
  final List<String> cropIds;
  final List<String> livestockIds;
  final bool saved;

  FarmerProfile copyWith({
    String? name,
    String? faydaId,
    String? location,
    String? landHectares,
    List<String>? cropIds,
    List<String>? livestockIds,
    bool? saved,
  }) {
    return FarmerProfile(
      name: name ?? this.name,
      faydaId: faydaId ?? this.faydaId,
      location: location ?? this.location,
      landHectares: landHectares ?? this.landHectares,
      cropIds: cropIds ?? this.cropIds,
      livestockIds: livestockIds ?? this.livestockIds,
      saved: saved ?? this.saved,
    );
  }

  /// Values shown on screen. Unsaved profiles follow the active language.
  FarmerProfile resolved(AppLocalizations l10n) {
    if (saved) {
      return this;
    }
    return copyWith(
      name: l10n.farmerName,
      faydaId: l10n.faydaIdValue,
      location: l10n.farmerPlace,
    );
  }

  String encode() {
    return jsonEncode(<String, Object>{
      'name': name,
      'faydaId': faydaId,
      'location': location,
      'landHectares': landHectares,
      'crops': cropIds,
      'livestock': livestockIds,
    });
  }

  static FarmerProfile decode(String raw) {
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return FarmerProfile.defaults;
      }
      final Map<String, Object?> json = <String, Object?>{
        for (final MapEntry<Object?, Object?> entry in decoded.entries)
          if (entry.key is String) entry.key! as String: entry.value,
      };
      return FarmerProfile(
        name: _text(json['name']) ?? FarmerProfile.defaults.name,
        faydaId: _text(json['faydaId']) ?? FarmerProfile.defaults.faydaId,
        location: _text(json['location']) ?? FarmerProfile.defaults.location,
        landHectares:
            _text(json['landHectares']) ?? FarmerProfile.defaults.landHectares,
        cropIds: _ids(
          json['crops'],
          cropCatalog,
          FarmerProfile.defaults.cropIds,
        ),
        livestockIds: _ids(
          json['livestock'],
          livestockCatalog,
          FarmerProfile.defaults.livestockIds,
        ),
        saved: true,
      );
    } on Object {
      return FarmerProfile.defaults;
    }
  }
}

String cropLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'teff' => l10n.cropTeff,
    'maize' => l10n.cropMaize,
    'wheat' => l10n.cropWheat,
    'sorghum' => l10n.cropSorghum,
    'barley' => l10n.cropBarley,
    'coffee' => l10n.cropCoffee,
    'sesame' => l10n.cropSesame,
    'chickpea' => l10n.cropChickpea,
    _ => id,
  };
}

String livestockLabel(AppLocalizations l10n, String id) {
  return switch (id) {
    'cattle' => l10n.livestockCattle,
    'sheep' => l10n.livestockSheep,
    'goat' => l10n.livestockGoat,
    'poultry' => l10n.livestockPoultry,
    _ => id,
  };
}

String joinOptionLabels(
  AppLocalizations l10n,
  List<String> catalog,
  List<String> selected,
  String Function(AppLocalizations, String) label,
) {
  return <String>[
    for (final String id in catalog)
      if (selected.contains(id)) label(l10n, id),
  ].join(', ');
}

String? _text(Object? value) {
  if (value is! String) {
    return null;
  }
  final String trimmed = value.trim();
  if (trimmed.isEmpty) {
    return null;
  }
  return trimmed;
}

List<String> _ids(Object? value, List<String> allowed, List<String> fallback) {
  if (value is! List) {
    return fallback;
  }
  final List<String> ids = <String>[
    for (final Object? item in value)
      if (item is String && allowed.contains(item)) item,
  ];
  return ids;
}

final farmerProfileProvider =
    AsyncNotifierProvider<FarmerProfileNotifier, FarmerProfile>(
      FarmerProfileNotifier.new,
    );

class FarmerProfileNotifier extends AsyncNotifier<FarmerProfile> {
  static const String storageKey = 'farmer_profile';

  @override
  Future<FarmerProfile> build() {
    return _read();
  }

  Future<void> clear() async {
    await ref.read(appDatabaseProvider).writeSetting(storageKey, '');
    state = const AsyncData<FarmerProfile>(FarmerProfile.defaults);
  }

  Future<void> save(FarmerProfile profile) async {
    final FarmerProfile stored = profile.copyWith(saved: true);
    await ref
        .read(appDatabaseProvider)
        .writeSetting(storageKey, stored.encode());
    state = AsyncData<FarmerProfile>(stored);
  }

  Future<FarmerProfile> _read() async {
    final AppDatabase database = ref.read(appDatabaseProvider);
    final String? raw = await database.readSetting(storageKey);
    if (raw == null || raw.trim().isEmpty) {
      return FarmerProfile.defaults;
    }
    return FarmerProfile.decode(raw);
  }
}

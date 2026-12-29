import '../../../core/network/api_result.dart';
import '../../da/data/da_services.dart';

/// Farmer's name in the registry for a grievance's `farmer_id`, or null when
/// the registry has none for this agent.
Future<String?> grievanceFarmerName(DaServicesApi api, String farmerId) async {
  final String id = farmerId.trim();
  final ApiResult result = await api.farmers(searchText: id, pageSize: 5);
  if (result.ok) {
    for (final RegistryFarmer farmer in farmersFromResponse(result.json)) {
      if (farmer.name.trim().isNotEmpty &&
          (farmer.regId.trim().toLowerCase() == id.toLowerCase() ||
              farmer.farmerId.trim() == id)) {
        return farmer.name.trim();
      }
    }
  }
  if (!_uuid.hasMatch(id)) {
    return null;
  }
  final ApiResult profile = await api.farmerProfile(id);
  final Map<String, Object?>? body = profile.ok ? profile.json : null;
  final Object? data = body?['data'] ?? body;
  final Object? name = data is Map ? data['record_name'] : null;
  return name is String && name.trim().isNotEmpty ? name.trim() : null;
}

final RegExp _uuid = RegExp(
  r'^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$',
  caseSensitive: false,
);

final RegExp _areaValue = RegExp(
  r'^(?:(?:region|zone|woreda|kebele)-)?(ET\d{2,})$',
);

/// Names for the area codes in [values], such as `kebele-ET010308101005`.
/// Text that is already a name, or a code without one, is left out.
Future<Map<String, String>> grievanceAreaNames(
  DaServicesApi api,
  Iterable<String> values,
) async {
  final Map<String, String> codes = <String, String>{
    for (final String value in values)
      if (_areaValue.firstMatch(value.trim()) case final Match match)
        value: match[1]!,
  };
  final Map<String, (String, String)> parents = <String, (String, String)>{
    for (final String code in codes.values)
      code: switch (code.length) {
        <= 4 => ('region', 'ET'),
        <= 6 => ('zone', code.substring(0, 4)),
        <= 8 => ('woreda', code.substring(0, 6)),
        _ => ('kebele', code.substring(0, 8)),
      },
  };
  final Map<String, String> names = <String, String>{};
  await Future.wait(<Future<void>>[
    for (final (String level, String parent) in parents.values.toSet())
      () async {
        final ApiResult result = await api.masterData(
          dataType: 'geo',
          fieldName: level,
          parent: parent,
        );
        if (result.ok) {
          for (final MasterValue row in masterDataFromResponse(result.json)) {
            names[row.code.isNotEmpty ? row.code : row.id] = row.name;
          }
        }
      }(),
  ]);
  return <String, String>{
    for (final MapEntry<String, String> entry in codes.entries)
      if (names[entry.value] case final String name) entry.key: name,
  };
}

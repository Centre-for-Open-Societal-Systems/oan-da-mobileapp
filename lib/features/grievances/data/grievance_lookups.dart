import '../../../core/network/api_result.dart';
import '../../da/data/da_services.dart';

/// Farmer's name in the registry for a grievance's `farmer_id`, searched the
/// way web does: over every record status, then by the detail record for a
/// UUID. `name` is empty when the registry has none for this agent. `failed`
/// is true when the registry could not answer, so asking again may help.
Future<({String name, bool failed})> grievanceFarmerName(
  DaServicesApi api,
  String farmerId,
) async {
  final String id = farmerId.trim();
  ApiResult result = await api.farmers(
    searchText: id,
    pageSize: 5,
    allStatuses: true,
  );
  if (result.status == ApiStatus.badRequest ||
      result.status == ApiStatus.invalid) {
    result = await api.farmers(searchText: id, pageSize: 5);
  }
  bool failed = !result.ok;
  if (result.ok) {
    for (final RegistryFarmer farmer in farmersFromResponse(result.json)) {
      final String name = _realName(farmer.name, farmer.regId, farmer.farmerId);
      if (name.isNotEmpty &&
          (farmer.regId.trim().toLowerCase() == id.toLowerCase() ||
              farmer.farmerId.trim() == id)) {
        return (name: name, failed: false);
      }
    }
  }
  if (!_uuid.hasMatch(id)) {
    return (name: '', failed: failed);
  }
  final ApiResult details = await api.farmerDetails(id);
  if (!details.ok) {
    failed =
        failed ||
        (details.status != ApiStatus.notFound &&
            details.status != ApiStatus.forbidden);
    return (name: '', failed: failed);
  }
  final FarmerRegistryProfile? farmer = farmerDetailsFromResponse(details.json);
  return (
    name: farmer == null
        ? ''
        : _realName(farmer.name, farmer.regId, farmer.farmerId),
    failed: false,
  );
}

/// Empty when [name] is only an id, which the farmers list uses for a farmer
/// without a name.
String _realName(String name, String regId, String farmerId) {
  final String trimmed = name.trim();
  final String lower = trimmed.toLowerCase();
  return lower == regId.trim().toLowerCase() ||
          lower == farmerId.trim().toLowerCase()
      ? ''
      : trimmed;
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

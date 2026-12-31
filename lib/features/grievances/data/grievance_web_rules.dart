import '../../../core/network/api_result.dart';
import '../../auth/data/local_account.dart';
import '../../da/data/da_services.dart';

/// Grievance rules shared with the web portal.

/// `+251911234567` for an Ethiopian mobile in any usual spelling, or null.
String? grievanceMobile(String value) {
  final Match? match = RegExp(r'^(?:\+?251|0)?([79]\d{8})$')
      .firstMatch(value.replaceAll(RegExp(r'[\s().-]'), ''));
  return match == null ? null : '+251${match[1]}';
}

bool grievanceEmailValid(String value) {
  return RegExp(r'^[^\s@]+@[^\s@.]+(?:\.[^\s@.]+)+$').hasMatch(value.trim());
}

enum GrievanceRole { agent, executive, other }

/// Roles in the order the portal checks them. Anyone else is an agent.
GrievanceRole grievanceRole(String role) {
  final String text = role.toLowerCase();
  if (text.contains('admin')) {
    return GrievanceRole.other;
  }
  if (text.contains('executive')) {
    return GrievanceRole.executive;
  }
  if (text.contains('supervisor') || text.contains('comms')) {
    return GrievanceRole.other;
  }
  return GrievanceRole.agent;
}

/// What the registry answered to a raised grievance.
class GrievanceReceipt {
  const GrievanceReceipt({
    required this.ticket,
    this.pending = false,
    this.message = '',
    this.queueReference = '',
    this.statusPin = '',
  });

  factory GrievanceReceipt.fromResponse(ApiResult result) {
    final Map<String, Object?>? json = result.json ?? jsonObject(result.body);
    final Object? inner = json?['data'];
    final Map<Object?, Object?> data = inner is Map
        ? inner
        : (json ?? const <String, Object?>{});
    final Object? sensitive = data['is_sensitive'];
    final bool showPin =
        sensitive == true ||
        sensitive == 1 ||
        (sensitive is String &&
            const <String>{
              '1',
              'true',
            }.contains(sensitive.trim().toLowerCase()));
    return GrievanceReceipt(
      ticket: _textOf(data['ticket_number']).isNotEmpty
          ? _textOf(data['ticket_number'])
          : _textOf(data['ticket_id']),
      pending: _textOf(data['sync_state']) == 'pending',
      message: _textOf(data['message']),
      queueReference: _textOf(data['queue_ref']),
      statusPin: showPin ? _textOf(data['status_pin']) : '',
    );
  }

  final String ticket;

  /// True while the registry holds the grievance for the Grievance Service.
  final bool pending;
  final String message;
  final String queueReference;

  /// Only for a sensitive grievance. It is shown once and never kept.
  final String statusPin;
}

String _textOf(Object? value) {
  if (value is num) {
    return value.toString();
  }
  return value is String ? value.trim() : '';
}

const List<String> grievanceAreaLevels = <String>[
  'region',
  'zone',
  'woreda',
  'kebele',
];

class GrievanceArea {
  const GrievanceArea({this.code = '', this.name = '', this.id = ''});

  final String code;
  final String name;

  /// Registry id when the account stores one, such as `20101888001`.
  final String id;

  bool get isEmpty => code.isEmpty && name.isEmpty && id.isEmpty;
}

final RegExp _areaCode = RegExp(r'^ET\d{2,}$');
final RegExp _registryId = RegExp(r'^\d{6,}$');

/// True when [value] is an area code or registry id, not a place name.
bool grievanceAreaIsCode(String value) {
  final String text = value.trim();
  return _areaCode.hasMatch(text) || _registryId.hasMatch(text);
}

/// Code of [level] inside a longer area code, such as `ET0304` in `ET030403`.
String grievanceAreaCodeAt(String code, String level) {
  final int length = switch (level) {
    'region' => 4,
    'zone' => 6,
    'woreda' => 8,
    _ => code.length,
  };
  if (!_areaCode.hasMatch(code) || code.length < length) {
    return '';
  }
  return level == 'kebele' && code.length <= 8 ? '' : code.substring(0, length);
}

/// Area levels the account is fixed to. A level without a code or name stays
/// out, and the raise form asks for it.
Map<String, GrievanceArea> grievanceAccountArea({
  required LocalAccount account,
  DaOwnProfile? profile,
  DaAssignment? assignment,
  Map<String, Object?>? me,
}) {
  final Map<String, List<String>> values = <String, List<String>>{
    'kebele': <String>[
      profile?.kebele ?? '',
      assignment?.kebele ?? '',
      account.kebele,
      agentKebeleCode(me),
      profile?.kebeleName ?? '',
      assignment?.kebeleName ?? '',
      agentKebeleName(me),
    ],
    'woreda': <String>[
      assignment?.woreda ?? '',
      account.woreda,
      grievanceWoredaParent(me) ?? '',
      profile?.woredaName ?? '',
    ],
    'zone': <String>[profile?.zoneName ?? ''],
    'region': <String>[account.region, profile?.regionName ?? ''],
  };
  final Map<String, String> codes = <String, String>{};
  final Map<String, String> names = <String, String>{};
  final Map<String, String> ids = <String, String>{};
  for (final MapEntry<String, List<String>> entry in values.entries) {
    for (final String value in entry.value) {
      final String text = value.trim().replaceFirst(
        RegExp('^(region|zone|woreda|kebele)-'),
        '',
      );
      if (_areaCode.hasMatch(text)) {
        if (grievanceAreaCodeAt(text, entry.key).isNotEmpty) {
          codes.putIfAbsent(entry.key, () => text);
        }
      } else if (entry.key == 'kebele' && _registryId.hasMatch(text)) {
        ids.putIfAbsent(entry.key, () => text);
      } else if (text.isNotEmpty) {
        names.putIfAbsent(entry.key, () => text);
      }
    }
  }
  // The deepest code decides the levels above it, so they always agree.
  for (final String level in const <String>['woreda', 'zone', 'region']) {
    for (final String deeper in const <String>['kebele', 'woreda', 'zone']) {
      final String code = grievanceAreaCodeAt(codes[deeper] ?? '', level);
      if (code.isNotEmpty) {
        codes[level] = code;
        break;
      }
    }
  }
  return <String, GrievanceArea>{
    for (final String level in grievanceAreaLevels)
      if (codes.containsKey(level) ||
          names.containsKey(level) ||
          ids.containsKey(level))
        level: GrievanceArea(
          code: codes[level] ?? '',
          name: names[level] ?? '',
          id: ids[level] ?? '',
        ),
  };
}

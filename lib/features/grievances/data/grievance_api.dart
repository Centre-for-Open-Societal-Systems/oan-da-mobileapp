import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import 'grievance_catalog.dart';

/// Grievance tickets from the grievance proxy.
class GrievanceApi {
  const GrievanceApi(this.client);

  final ApiClient client;

  static const int pageSize = 10;

  Future<ApiResult> regions() {
    return areas(level: 'Region');
  }

  Future<ApiResult> areas({required String level, String? parent}) {
    return client.get(
      ApiEndpoints.administrativeAreas,
      query: <String, String>{
        'level_name': level,
        'limit': '200',
        if (parent != null && parent.isNotEmpty) 'parent': parent,
      },
      baseUrl: ApiEndpoints.grievanceBaseUrl,
    );
  }

  Future<ApiResult> providers() {
    return client.get(
      ApiEndpoints.serviceProviders,
      query: const <String, String>{'page_size': '20'},
      baseUrl: ApiEndpoints.grievanceBaseUrl,
    );
  }

  Future<ApiResult> submit(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.grievances,
      body: body,
      baseUrl: ApiEndpoints.grievanceBaseUrl,
    );
  }

  Future<ApiResult> refresh() {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.authRefresh,
      baseUrl: ApiEndpoints.consentBaseUrl,
    );
  }

  Future<ApiResult> page(int page) {
    return client.get(
      ApiEndpoints.grievances,
      query: <String, String>{'page': '$page', 'page_size': '$pageSize'},
      baseUrl: ApiEndpoints.grievanceBaseUrl,
    );
  }

  Future<ApiResult> search(String reference) {
    return client.get(
      ApiEndpoints.grievances,
      query: <String, String>{
        'page': '1',
        'page_size': '$pageSize',
        'search': reference,
      },
      baseUrl: ApiEndpoints.grievanceBaseUrl,
    );
  }

  /// Follows `has_next` so the list is not limited to the first page.
  Future<List<GrievanceRecord>?> loadAll() async {
    final List<GrievanceRecord> items = <GrievanceRecord>[];
    for (int page = 1; page <= 20; page++) {
      final ApiResult result = await this.page(page);
      final GrievancePage? parsed = grievancesFromResponse(result.json);
      if (!result.ok || parsed == null) {
        return page == 1 ? null : items;
      }
      items.addAll(parsed.items);
      if (!parsed.hasNext) {
        return items;
      }
    }
    return items;
  }
}

class AdminArea {
  const AdminArea({required this.id, required this.name});

  final String id;
  final String name;
}

/// `data.areas` for a region, zone, woreda, or kebele list.
List<AdminArea> areasFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return const <AdminArea>[];
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return const <AdminArea>[];
  }
  final Map<String, Object?>? data = _map(json['data']);
  final Object? raw = data?['areas'];
  if (raw is! List) {
    return const <AdminArea>[];
  }
  return <AdminArea>[
    for (final Object? item in raw)
      if (_map(item) case final Map<String, Object?> area)
        if (_text(area['area_id']).isNotEmpty &&
            _text(area['area_name']).isNotEmpty)
          AdminArea(id: _text(area['area_id']), name: _text(area['area_name'])),
  ];
}

List<String> providersFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return const <String>[];
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return const <String>[];
  }
  final Object? raw = _map(json['data'])?['items'];
  if (raw is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? item in raw)
      if (_map(item) case final Map<String, Object?> provider)
        if (_providerName(provider).isNotEmpty) _providerName(provider),
  ];
}

String _providerName(Map<String, Object?> provider) {
  for (final String key in const <String>[
    'name',
    'provider_name',
    'branch_name',
    'title',
  ]) {
    final String text = _text(provider[key]);
    if (text.isNotEmpty) {
      return text;
    }
  }
  return '';
}

class SubmittedTicket {
  const SubmittedTicket({required this.ticket, required this.message});

  final String ticket;
  final String message;
}

/// `data.ticket_number` after a grievance is created.
SubmittedTicket? submittedFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return null;
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return null;
  }
  final String ticket = _text(_map(json['data'])?['ticket_number']);
  if (ticket.isEmpty) {
    return null;
  }
  return SubmittedTicket(ticket: ticket, message: _text(json['message']));
}

class GrievancePage {
  const GrievancePage({required this.items, required this.hasNext});

  final List<GrievanceRecord> items;
  final bool hasNext;
}

/// `data.items` from the grievance list. `status` may be success.
GrievancePage? grievancesFromResponse(Map<String, Object?>? json) {
  if (json == null) {
    return null;
  }
  final Object? status = json['status'];
  if (status is String &&
      status.trim().isNotEmpty &&
      status.trim().toLowerCase() != 'success') {
    return null;
  }
  final Map<String, Object?>? data = _map(json['data']);
  if (data == null) {
    return null;
  }
  final Object? rawItems = data['items'];
  if (rawItems is! List) {
    return null;
  }
  return GrievancePage(
    items: <GrievanceRecord>[
      for (final Object? item in rawItems)
        if (_map(item) != null) _record(_map(item)!),
    ],
    hasNext: _hasNext(json, data),
  );
}

bool _hasNext(Map<String, Object?> json, Map<String, Object?> data) {
  final Map<String, Object?>? page =
      _map(data['pagination']) ?? _map(json['pagination']);
  return page?['has_next'] == true;
}

GrievanceRecord _record(Map<String, Object?> item) {
  final Map<String, Object?> hierarchy =
      _map(item['administrative_hierarchy']) ?? const <String, Object?>{};
  final String ticket = _text(item['ticket_number']);
  final String name = _text(item['name']);
  final String typeName = _text(item['grievance_type_name']);
  final String description = _text(item['description']);
  final String id = ticket.isNotEmpty ? ticket : name;
  return GrievanceRecord(
    id: id,
    reference: ticket.isNotEmpty ? ticket : id,
    categoryId: _text(item['service_category']),
    typeId: typeName,
    regionId: _text(hierarchy['region']),
    woredaId: _text(hierarchy['woreda']),
    kebele: _text(hierarchy['kebele']),
    statusId: _statusId(_text(item['status'])),
    filed: _date(_text(item['submitted_on'])),
    updated: _date(_text(item['updated_at'])),
    title: typeName.isNotEmpty ? typeName : description,
    description: description,
    place: _text(item['location']),
  );
}

String _statusId(String status) {
  final String value = status.trim().toLowerCase();
  if (value.contains('progress')) {
    return 'inProgress';
  }
  if (value.contains('assign')) {
    return 'assigned';
  }
  if (value.contains('submit')) {
    return 'submitted';
  }
  if (value.contains('more')) {
    return 'moreInfo';
  }
  if (value.contains('resolv')) {
    return 'resolved';
  }
  if (value.contains('close')) {
    return 'closed';
  }
  if (value.contains('await')) {
    return 'awaitingYou';
  }
  return 'inProgress';
}

String _date(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  final DateTime? parsed = DateTime.tryParse(trimmed.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return trimmed;
  }
  const List<String> months = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}';
}

Map<String, Object?>? _map(Object? value) {
  if (value is! Map) {
    return null;
  }
  return <String, Object?>{
    for (final MapEntry<Object?, Object?> entry in value.entries)
      entry.key.toString(): entry.value,
  };
}

String _text(Object? value) {
  if (value is String) {
    return value.trim();
  }
  if (value is num) {
    return value.toString();
  }
  return '';
}

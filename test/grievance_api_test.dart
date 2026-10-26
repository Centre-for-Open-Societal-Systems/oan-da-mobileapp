import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/constants/api_endpoints.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/features/grievances/data/grievance_api.dart';

void main() {
  test('grievance list follows pages on the grievance host', () async {
    final _Script script = _Script();
    final GrievanceApi api = GrievanceApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final items = await api.loadAll();

    expect(script.calls, hasLength(2));
    expect(script.calls.first.method, 'GET');
    expect(script.calls.first.url.host, 'grievance-dev.oanstaging.com');
    expect(script.calls.first.url.path, ApiEndpoints.grievances);
    expect(script.calls.first.url.queryParameters, <String, String>{
      'page': '1',
      'page_size': '10',
    });
    expect(script.calls.last.url.queryParameters['page'], '2');
    expect(items, hasLength(2));
    expect(items?.first.reference, 'B-005-0001-0');
    expect(items?.first.title, 'Market Access Obstruction');
    expect(items?.first.categoryId, 'Market & Price');
    expect(items?.first.typeId, 'Market Access Obstruction');
    expect(items?.first.statusId, 'closed');
    expect(items?.first.regionId, 'Addis Ababa');
    expect(items?.first.woredaId, 'Wereda 02');
    expect(items?.first.kebele, '2');
    expect(
      items?.first.place,
      '2, Wereda 02, Addis Ketema Subcity, Addis Ababa',
    );
    expect(
      items?.first.description,
      'some issue with the product i bought in market',
    );
    expect(items?.first.filed, '12 Oct 2026');
    expect(items?.last.reference, '2-005-0001-0');
    expect(items?.last.statusId, 'inProgress');
    expect(items?.last.regionId, 'Amhara');
  });

  test('regions load from administrative areas', () async {
    final _RegionScript script = _RegionScript();
    final GrievanceApi api = GrievanceApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final List<AdminArea> areas = areasFromResponse((await api.regions()).json);

    expect(script.last!.method, 'GET');
    expect(script.last!.url.host, 'grievance-dev.oanstaging.com');
    expect(script.last!.url.path, ApiEndpoints.administrativeAreas);
    expect(script.last!.url.queryParameters, <String, String>{
      'level_name': 'Region',
      'limit': '200',
    });
    expect(areas, hasLength(2));
    expect(areas.first.id, 'region-ET14');
    expect(areas.first.name, 'Addis Ababa');
    expect(areas.last.id, 'region-ET04');
    expect(areas.last.name, 'Oromia');
  });

  test('child areas, providers, and submit use the grievance host', () async {
    final _CascadeScript script = _CascadeScript();
    final GrievanceApi api = GrievanceApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final List<AdminArea> zones = areasFromResponse(
      (await api.areas(level: 'Zone', parent: 'region-ET14')).json,
    );
    final List<AdminArea> woredas = areasFromResponse(
      (await api.areas(level: 'Woreda', parent: 'zone-ET1402')).json,
    );
    final List<AdminArea> kebeles = areasFromResponse(
      (await api.areas(level: 'Kebele', parent: 'woreda-ET140202')).json,
    );
    final List<String> providers = providersFromResponse(
      (await api.providers()).json,
    );
    final ticket = submittedFromResponse(
      (await api.submit(<String, Object?>{
        'client_submission_uuid': 'd0203a1d-42bf-49fc-b590-760f76a5f4d6',
        'description': 'testing',
        'administrative_area': 'kebele-ET140202102002',
      })).json,
    );

    expect(script.calls[0].url.queryParameters, <String, String>{
      'level_name': 'Zone',
      'limit': '200',
      'parent': 'region-ET14',
    });
    expect(zones.single.id, 'zone-ET1402');
    expect(zones.single.name, 'Addis Ketema Subcity');
    expect(script.calls[1].url.queryParameters['level_name'], 'Woreda');
    expect(script.calls[1].url.queryParameters['parent'], 'zone-ET1402');
    expect(woredas.first.name, 'Wereda 01');
    expect(script.calls[2].url.queryParameters['level_name'], 'Kebele');
    expect(script.calls[2].url.queryParameters['parent'], 'woreda-ET140202');
    expect(kebeles.single.id, 'kebele-ET140202102002');
    expect(kebeles.single.name, '2');
    expect(script.calls[3].method, 'GET');
    expect(script.calls[3].url.path, ApiEndpoints.serviceProviders);
    expect(script.calls[3].url.queryParameters, <String, String>{
      'page_size': '20',
    });
    expect(providers, isEmpty);
    expect(script.calls[4].method, 'POST');
    expect(script.calls[4].url.path, ApiEndpoints.grievances);
    expect(script.calls[4].url.host, 'grievance-dev.oanstaging.com');
    expect(ticket?.ticket, 'B-004-0003-0');
    expect(ticket?.message, 'Grievance submitted successfully');
  });

  test('track searches grievances by ticket number', () async {
    final _TrackScript script = _TrackScript();
    final GrievanceApi api = GrievanceApi(
      ApiClient(client: script, baseUrl: 'https://gateway.test'),
    );

    final GrievancePage? page = grievancesFromResponse(
      (await api.search('B-005-0001-0')).json,
    );

    expect(script.last!.method, 'GET');
    expect(script.last!.url.host, 'grievance-dev.oanstaging.com');
    expect(script.last!.url.path, ApiEndpoints.grievances);
    expect(script.last!.url.queryParameters, <String, String>{
      'page': '1',
      'page_size': '10',
      'search': 'B-005-0001-0',
    });
    expect(page?.items, hasLength(1));
    final item = page!.items.single;
    expect(item.reference, 'B-005-0001-0');
    expect(item.title, 'Market Access Obstruction');
    expect(item.categoryId, 'Market & Price');
    expect(item.statusId, 'closed');
    expect(item.regionId, 'Addis Ababa');
    expect(item.woredaId, 'Wereda 02');
    expect(item.kebele, '2');
    expect(item.place, '2, Wereda 02, Addis Ketema Subcity, Addis Ababa');
    expect(item.description, 'some issue with the product i bought in market');
    expect(item.filed, '12 Oct 2026');
    expect(item.updated, '12 Oct 2026');
  });
}

class _TrackScript extends http.BaseClient {
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(_tracked)),
      200,
    );
  }
}

const String _tracked = '''
{
  "data": {
    "items": [
      {
        "administrative_hierarchy": {
          "kebele": "2",
          "region": "Addis Ababa",
          "woreda": "Wereda 02",
          "zone": "Addis Ketema Subcity"
        },
        "description": "some issue with the product i bought in market",
        "grievance_type_name": "Market Access Obstruction",
        "location": "2, Wereda 02, Addis Ketema Subcity, Addis Ababa",
        "service_category": "Market & Price",
        "status": "Closed",
        "submitted_on": "2026-10-12 09:11:31.256568",
        "ticket_number": "B-005-0001-0",
        "updated_at": "2026-10-12 09:27:56.429766"
      }
    ],
    "pagination": { "has_next": false, "page": 1, "page_size": 10 }
  },
  "message": "Grievances retrieved successfully",
  "status": "success"
}
''';

class _CascadeScript extends http.BaseClient {
  final List<http.Request> calls = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    calls.add(sent);
    final String path = sent.url.path;
    final String level = sent.url.queryParameters['level_name'] ?? '';
    final String body = switch (level) {
      'Zone' => _zones,
      'Woreda' => _woredas,
      'Kebele' => _kebeles,
      _ => path.endsWith('grievances') ? _submitted : _providers,
    };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
    );
  }
}

const String _zones = '''
{
  "data": {
    "areas": [
      {"area_id": "zone-ET1402", "area_name": "Addis Ketema Subcity"}
    ]
  },
  "status": "success"
}
''';

const String _woredas = '''
{
  "data": {
    "areas": [
      {"area_id": "woreda-ET140201", "area_name": "Wereda 01"},
      {"area_id": "woreda-ET140202", "area_name": "Wereda 02"}
    ]
  },
  "status": "success"
}
''';

const String _kebeles = '''
{
  "data": {
    "areas": [
      {"area_id": "kebele-ET140202102002", "area_name": "2"}
    ]
  },
  "status": "success"
}
''';

const String _providers = '''
{
  "data": {
    "items": [],
    "pagination": {"has_next": false, "page": 1, "page_size": 20, "total_count": 0}
  },
  "message": "Service providers retrieved",
  "status": "success"
}
''';

const String _submitted = '''
{
  "data": {
    "status": "Submitted",
    "ticket_number": "B-004-0003-0"
  },
  "message": "Grievance submitted successfully",
  "status": "success"
}
''';

class _Script extends http.BaseClient {
  final List<http.Request> calls = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    calls.add(sent);
    final String body = calls.length == 1 ? _page1 : _page2;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
    );
  }
}

class _RegionScript extends http.BaseClient {
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(_regions)),
      200,
    );
  }
}

const String _regions = '''
{
  "data": {
    "areas": [
      {
        "area_id": "region-ET14",
        "area_name": "Addis Ababa",
        "level_name": "Region"
      },
      {
        "area_id": "region-ET04",
        "area_name": "Oromia",
        "level_name": "Region"
      }
    ],
    "level_name": "Region"
  },
  "status": "success"
}
''';

const String _page1 = '''
{
  "data": {
    "items": [
      {
        "administrative_hierarchy": {
          "kebele": "2",
          "region": "Addis Ababa",
          "woreda": "Wereda 02",
          "zone": "Addis Ketema Subcity"
        },
        "description": "some issue with the product i bought in market",
        "grievance_type_name": "Market Access Obstruction",
        "location": "2, Wereda 02, Addis Ketema Subcity, Addis Ababa",
        "service_category": "Market & Price",
        "status": "Closed",
        "submitted_on": "2026-10-12 09:11:31.256568",
        "ticket_number": "B-005-0001-0",
        "updated_at": "2026-10-12 09:27:56.429766"
      }
    ],
    "pagination": { "has_next": true, "page": 1, "page_size": 10 }
  },
  "status": "success"
}
''';

const String _page2 = '''
{
  "data": {
    "items": [
      {
        "administrative_hierarchy": {
          "region": "Amhara",
          "woreda": "Addis Kidame town",
          "zone": "Awi"
        },
        "description": "i am having some issue with market",
        "grievance_type_name": "Market Access Obstruction",
        "location": "Addis Kidame town, Awi, Amhara",
        "service_category": "Market & Price",
        "status": "In Progress",
        "submitted_on": "2026-10-12 09:16:16.037781",
        "ticket_number": "2-005-0001-0",
        "updated_at": "2026-10-23 14:02:11.453858"
      }
    ],
    "pagination": { "has_next": false, "page": 2, "page_size": 10 }
  },
  "status": "success"
}
''';

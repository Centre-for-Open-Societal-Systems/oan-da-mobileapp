import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../grievances/data/grievance_files.dart';

List<({String name, List<int> bytes})> _grievanceFiles(
  List<({String name, List<int> bytes})> files,
) {
  final List<({String name, List<int> bytes})> accepted =
      <({String name, List<int> bytes})>[];
  for (final ({String name, List<int> bytes}) file in files) {
    if (grievanceAttachmentAllowed(file.name) && file.bytes.isNotEmpty) {
      accepted.add(file);
      continue;
    }
    debugPrint('Grievance file skipped (type): ${file.name}');
  }
  return accepted;
}

/// Development-agent registry calls. Login is unauthenticated; the rest use
/// the bearer token saved from that login.
class DaServicesApi {
  const DaServicesApi(this.client);

  final ApiClient client;

  Future<ApiResult> summary({required String from, required String to}) {
    return client.get(
      ApiEndpoints.daDashboardSummary,
      query: <String, String>{'from': from, 'to': to},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  Future<ApiResult> today({required String date}) {
    return client.get(
      ApiEndpoints.daDashboardToday,
      query: <String, String>{'date': date},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Latest punch for today. [AttendanceToday.nextAction] is `Punch In` or `Punch Out`.
  Future<ApiResult> attendanceToday() {
    return client.get(
      ApiEndpoints.daAttendanceToday,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Punches between [fromDate] and [toDate] for one agent.
  /// [kebele] is sent only when the caller already has a registry code.
  Future<ApiResult> attendancePunches({
    required String user,
    required String fromDate,
    required String toDate,
    String kebele = '',
    int limit = 50,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.daAttendancePunches,
      query: <String, String>{
        'user': user,
        'from_date': fromDate,
        'to_date': toDate,
        if (kebele.isNotEmpty) 'kebele': kebele,
        'limit': '$limit',
        'start': '$start',
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Records a punch. Clock-in includes kebele; clock-out does not.
  Future<ApiResult> punchAttendance(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daAttendancePunches,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Visits for one day, a month window, or every visit when no filter is set.
  /// Completed counts use `status`, `visit_type`, `limit`, and `start`.
  Future<ApiResult> visits({
    String? date,
    String? from,
    String? to,
    String? daId,
    String? status,
    String? visitType,
    int? limit,
    int? start,
  }) {
    final Map<String, String> query = <String, String>{
      if (status != null && status.isNotEmpty) 'status': status,
      if (date != null) 'date': date,
      if (from != null) 'from': from,
      if (to != null) 'to': to,
      if (visitType != null && visitType.isNotEmpty) 'visit_type': visitType,
      if (daId != null && daId.isNotEmpty) 'da_id': daId,
      if (limit != null) 'limit': '$limit',
      if (start != null) 'start': '$start',
    };
    return client.get(
      ApiEndpoints.daVisits,
      query: query.isEmpty ? null : query,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Plans one field visit for a farmer.
  Future<ApiResult> createVisit(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daVisits,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// One gathering, including attendees. [name] is the registry id.
  Future<ApiResult> gathering(String name) {
    return client.get(
      ApiEndpoints.daGathering(name),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Gatherings on one day. [date] is `YYYY-MM-DD`.
  Future<ApiResult> gatherings({String? date}) {
    return client.get(
      ApiEndpoints.daGatherings,
      query: <String, String>{if (date != null) 'date': date},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Plans one gathering for the invited farmers.
  Future<ApiResult> createGathering(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daGatherings,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Crop sown places. `l1` is regions. `l2`, `l3`, and `l4` need the parent id.
  Future<ApiResult> cropGeoLevels({
    required String levelId,
    String parent = '',
  }) {
    return client.get(
      ApiEndpoints.daCropSownGeo,
      query: <String, String>{
        'level_id': levelId,
        if (parent.isNotEmpty) 'parent_level_value_id': parent,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Livestock places. `l2` is zones, `l3` woredas, and `l4` kebeles.
  Future<ApiResult> livestockGeoLevels({
    required String levelId,
    String parent = '',
  }) {
    return client.get(
      ApiEndpoints.daLivestockGeo,
      query: <String, String>{
        'level_id': levelId,
        if (parent.isNotEmpty) 'parent_level_value_id': parent,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Livestock intake schema used by the farmer edit screen.
  Future<ApiResult> livestockIntakeForm() {
    return client.get(
      ApiEndpoints.daLivestockIntake,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Crop sown intake schema. Planning is `form=planning`.
  Future<ApiResult> cropIntakeForm({String form = 'planning'}) {
    return client.get(
      ApiEndpoints.daCropSownIntake,
      query: <String, String>{'form': form},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// One visit, used when a plan location is selected.
  Future<ApiResult> visit(String name) {
    return client.get(
      ApiEndpoints.daVisit(name),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Checks the agent in at the farm for one planned visit.
  Future<ApiResult> startVisit(String name, Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daVisitStart(name),
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Saves the outcome of a visit that is already in progress.
  Future<ApiResult> submitVisit(String name, Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daVisitSubmit(name),
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Moves one visit to a new date and time.
  Future<ApiResult> rescheduleVisit(String name, Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daVisitReschedule(name),
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Cancels one planned visit. [reason] is the reason chosen on the form.
  Future<ApiResult> cancelVisit(String name, {required String reason}) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daVisitCancel(name),
      body: <String, Object?>{'reason': reason},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Surveys assigned to the signed-in agent.
  Future<ApiResult> surveys({int limit = 200, int start = 0}) {
    return client.get(
      ApiEndpoints.daSurveys,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// One survey, including its questionnaire parameters.
  Future<ApiResult> survey(String id) {
    return client.get(
      '${ApiEndpoints.daSurveys}/${Uri.encodeComponent(id)}',
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Saves one farmer's survey response.
  Future<ApiResult> submitSurveyResponse(String id, Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: '${ApiEndpoints.daSurveys}/${Uri.encodeComponent(id)}/responses',
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// The signed-in agent's current kebele assignment.
  Future<ApiResult> assignmentMe() {
    return client.get(
      ApiEndpoints.daAssignmentMe,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Kebele assignments for the signed-in scope.
  Future<ApiResult> assignments({int limit = 500}) {
    return client.get(
      ApiEndpoints.daAssignments,
      query: <String, String>{'limit': '$limit'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Farmers assigned to one agent. [agent] is the IAM user id.
  Future<ApiResult> farmerAssignments({
    required String agent,
    int limit = 500,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.daFarmerAssignments,
      query: <String, String>{
        'agent': agent,
        'limit': '$limit',
        'start': '$start',
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Peers and the supervisor for the signed-in agent.
  Future<ApiResult> myTeam({int limit = 500, int start = 0}) {
    return client.get(
      ApiEndpoints.daMyTeam,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Supervisor and the agents who report to them.
  Future<ApiResult> myTeamTree() {
    return client.get(
      ApiEndpoints.daMyTeamTree,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Administrative areas for one level, such as `Woreda`.
  ///
  /// [query] is sent as `q` and narrows the list by name.
  Future<ApiResult> masterAreas({required String level, String query = ''}) {
    return client.get(
      ApiEndpoints.daMasterAreas,
      query: <String, String>{'level': level, if (query.isNotEmpty) 'q': query},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// The signed-in agent's kebele. Assignment and profile win. Otherwise the
  /// name comes from the agent's farmers and the code is matched through the
  /// geo catalog, starting at regions for `parent=ET`.
  Future<AssignedKebele> assignedKebele({
    DaAssignment? assignment,
    DaOwnProfile? profile,
    String savedKebele = '',
    String savedRegion = '',
  }) async {
    String code = _geoCode(<String>[
      assignment?.kebele ?? '',
      profile?.kebele ?? '',
      savedKebele,
    ]);
    String name = _geoName(<String>[
      assignment?.kebeleName ?? '',
      assignment?.kebele ?? '',
      profile?.kebeleName ?? '',
      profile?.kebele ?? '',
      savedKebele,
    ]);
    RegistryFarmer? farmer;
    if (code.isEmpty || name.isEmpty) {
      try {
        final ApiResult listed = await farmers(searchText: '', pageSize: 1);
        if (listed.ok) {
          final List<RegistryFarmer> rows = farmersFromResponse(listed.json);
          if (rows.isNotEmpty) {
            farmer = rows.first;
          }
        }
      } on Object {
        farmer = null;
      }
    }
    if (name.isEmpty) {
      name = farmer?.kebele ?? '';
    }
    final String woredaCode = _geoWoreda(<String>[assignment?.woreda ?? '']);
    if (code.isEmpty && name.isNotEmpty) {
      code = await _catalogKebeleCode(
        regionName: _geoName(<String>[
          profile?.regionName ?? '',
          farmer?.region ?? '',
          savedRegion,
        ]),
        zoneName: _geoName(<String>[
          profile?.zoneName ?? '',
          farmer?.zone ?? '',
        ]),
        woredaName: _geoName(<String>[
          profile?.woredaName ?? '',
          farmer?.woreda ?? '',
          assignment?.woreda ?? '',
        ]),
        woredaCode: woredaCode,
        kebeleName: name,
      );
    } else if (name.isEmpty && code.isNotEmpty) {
      final String parent = woredaCode.isNotEmpty
          ? woredaCode
          : (code.length >= 8 ? code.substring(0, 8) : '');
      if (parent.isNotEmpty) {
        name = await _catalogKebeleName(parent: parent, code: code);
      }
    }
    return AssignedKebele(code: code, name: name);
  }

  Future<String> _catalogKebeleCode({
    required String regionName,
    required String zoneName,
    required String woredaName,
    required String woredaCode,
    required String kebeleName,
  }) async {
    if (woredaCode.isNotEmpty) {
      final String direct = await _matchCatalogCode(
        fieldName: 'kebele',
        parent: woredaCode,
        label: kebeleName,
      );
      if (direct.isNotEmpty) {
        return direct;
      }
    }
    if (regionName.isEmpty) {
      return '';
    }
    final String regionCode = await _matchCatalogCode(
      fieldName: 'region',
      parent: 'ET',
      label: regionName,
    );
    if (regionCode.isEmpty) {
      return '';
    }
    String parentWoreda = woredaCode;
    if (parentWoreda.isEmpty && zoneName.isNotEmpty) {
      final String zoneCode = await _matchCatalogCode(
        fieldName: 'zone',
        parent: regionCode,
        label: zoneName,
      );
      if (zoneCode.isEmpty || woredaName.isEmpty) {
        return '';
      }
      parentWoreda = await _matchCatalogCode(
        fieldName: 'woreda',
        parent: zoneCode,
        label: woredaName,
      );
    }
    if (parentWoreda.isEmpty) {
      return '';
    }
    return _matchCatalogCode(
      fieldName: 'kebele',
      parent: parentWoreda,
      label: kebeleName,
    );
  }

  Future<String> _catalogKebeleName({
    required String parent,
    required String code,
  }) async {
    final ApiResult result = await masterData(
      dataType: 'geo',
      fieldName: 'kebele',
      parent: parent,
    );
    if (!result.ok) {
      return '';
    }
    final MasterValue? match = _masterMatch(
      masterDataFromResponse(result.json),
      code,
    );
    return match?.name ?? '';
  }

  Future<String> _matchCatalogCode({
    required String fieldName,
    required String parent,
    required String label,
  }) async {
    if (label.isEmpty || parent.isEmpty) {
      return '';
    }
    final ApiResult result = await masterData(
      dataType: 'geo',
      fieldName: fieldName,
      parent: parent,
    );
    if (!result.ok) {
      return '';
    }
    return _masterCode(
      _masterMatch(masterDataFromResponse(result.json), label),
    );
  }

  /// Geo catalog rows. Regions use `field_name=region` and `parent=ET`.
  Future<ApiResult> masterData({
    required String dataType,
    required String fieldName,
    String parent = '',
  }) {
    return client.get(
      ApiEndpoints.daMasterData,
      query: <String, String>{
        'data_type': dataType,
        'field_name': fieldName,
        if (parent.isNotEmpty) 'parent': parent,
        'current_page': '1',
        'page_size': '500',
        'search': '',
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Woreda experts listed on My team. The registry pages with limit and start.
  Future<ApiResult> experts({int limit = 200, int start = 0}) {
    return client.get(
      ApiEndpoints.daExperts,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Advisor directory. An empty query loads `limit=500`. Search sends `q`.
  /// Filters send `status`, `woreda`, and `specialisation`.
  Future<ApiResult> advisors({
    String query = '',
    String status = '',
    String woreda = '',
    String specialisation = '',
  }) {
    final Map<String, String> params = <String, String>{};
    if (query.isNotEmpty) {
      params['q'] = query;
    }
    if (status.isNotEmpty) {
      params['status'] = status;
    }
    if (woreda.isNotEmpty) {
      params['woreda'] = woreda;
    }
    if (specialisation.isNotEmpty) {
      params['specialisation'] = specialisation;
    }
    if (params.isEmpty) {
      params['limit'] = '500';
      params['start'] = '0';
    }
    return client.get(
      ApiEndpoints.daAdvisors,
      query: params,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// One advisor directory record, such as `ADV-0424`.
  Future<ApiResult> advisor(String id) {
    return client.get(
      ApiEndpoints.daAdvisor(id),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Farmers whose registry id matches [searchText]. An empty search returns
  /// the agent's farmers. Schedule still searches `FR-`.
  Future<ApiResult> farmers({
    String searchText = 'FR-',
    int page = 1,
    int pageSize = 500,
  }) {
    return client.get(
      ApiEndpoints.daFarmers,
      query: <String, String>{
        'search_text': searchText,
        'current_page': '$page',
        'page_size': '$pageSize',
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Packages shown on Model farmer, with the linked-farmer count.
  Future<ApiResult> beneficiarySegments({int limit = 500}) {
    return client.get(
      ApiEndpoints.daBeneficiarySegments,
      query: <String, String>{'limit': '$limit', 'get_count': 'true'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Model farmers already linked to a package.
  Future<ApiResult> farmerBeneficiaries({int limit = 500, int start = 0}) {
    return client.get(
      ApiEndpoints.daFarmerBeneficiaries,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Links one farmer to a package.
  Future<ApiResult> addFarmerBeneficiary(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daFarmerBeneficiaries,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Resolves place names through `get_master_data`, then links [farmers]
  /// to [segment].
  ///
  /// Regions load under `ET`, zones under the region, and woredas under each
  /// zone until the farmer's woreda matches. Kebeles load under that woreda.
  /// Farmers who share a place go out in one `farmer_ids` list.
  Future<ApiResult> addModelFarmers({
    required List<RegistryFarmer> farmers,
    required String segment,
  }) async {
    final Map<String, List<String>> groups = <String, List<String>>{};
    final Map<String, RegistryFarmer> places = <String, RegistryFarmer>{};
    for (final RegistryFarmer farmer in farmers) {
      final String id = farmer.regId.isNotEmpty
          ? farmer.regId
          : farmer.farmerId;
      if (id.isEmpty) {
        continue;
      }
      final String key = <String>[
        farmer.region,
        farmer.zone,
        farmer.woreda,
        farmer.kebele,
      ].join('\n');
      (groups[key] ??= <String>[]).add(id);
      places[key] = farmer;
    }
    if (groups.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.badRequest,
        message: 'Select a farmer to add.',
      );
    }
    ApiResult? last;
    for (final MapEntry<String, List<String>> group in groups.entries) {
      final ApiResult resolved = await _postModelFarmers(
        farmer: places[group.key]!,
        farmerIds: group.value,
        segment: segment,
      );
      if (!resolved.ok) {
        return resolved;
      }
      last = resolved;
    }
    return last!;
  }

  Future<ApiResult> _postModelFarmers({
    required RegistryFarmer farmer,
    required List<String> farmerIds,
    required String segment,
  }) async {
    final ApiResult regions = await masterData(
      dataType: 'geo',
      fieldName: 'region',
      parent: 'ET',
    );
    if (!regions.ok) {
      return regions;
    }
    final MasterValue? region = _masterMatch(
      masterDataFromResponse(regions.json),
      farmer.region,
    );
    final String regionCode = _masterCode(region);
    if (regionCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Region could not be matched.',
      );
    }
    final ApiResult zones = await masterData(
      dataType: 'geo',
      fieldName: 'zone',
      parent: regionCode,
    );
    if (!zones.ok) {
      return zones;
    }
    final List<MasterValue> zoneRows = masterDataFromResponse(zones.json);
    final MasterValue? namedZone = _masterMatch(zoneRows, farmer.zone);
    final List<MasterValue> zoneTargets = namedZone == null
        ? zoneRows
        : <MasterValue>[namedZone];
    MasterValue? woreda;
    String zoneCode = '';
    for (final MasterValue zone in zoneTargets) {
      final String code = _masterCode(zone);
      if (code.isEmpty) {
        continue;
      }
      final ApiResult woredas = await masterData(
        dataType: 'geo',
        fieldName: 'woreda',
        parent: code,
      );
      if (!woredas.ok) {
        return woredas;
      }
      woreda = _masterMatch(
        masterDataFromResponse(woredas.json),
        farmer.woreda,
      );
      if (woreda != null) {
        zoneCode = code;
        break;
      }
    }
    final String woredaCode = _masterCode(woreda);
    if (zoneCode.isEmpty || woredaCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Woreda could not be matched.',
      );
    }
    final ApiResult kebeles = await masterData(
      dataType: 'geo',
      fieldName: 'kebele',
      parent: woredaCode,
    );
    if (!kebeles.ok) {
      return kebeles;
    }
    final String kebeleCode = _masterCode(
      _masterMatch(masterDataFromResponse(kebeles.json), farmer.kebele),
    );
    if (kebeleCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Kebele could not be matched.',
      );
    }
    return addFarmerBeneficiary(<String, Object?>{
      'farmer_ids': farmerIds,
      'beneficiary_segment': segment,
      'region': regionCode,
      'zone': zoneCode,
      'woreda': woredaCode,
      'kebele': kebeleCode,
    });
  }

  /// Creates one grievance.
  ///
  /// Without evidence this is a JSON body. `consent_given` and
  /// `is_anonymous` stay numbers. With evidence it is form-data, and each
  /// file is a `files` part. Only JPG, PNG, PDF, MP3, and WAV are sent.
  /// The recorded voice note is an MP3.
  Future<ApiResult> raiseGrievance(
    Map<String, Object?> body, {
    List<({String name, List<int> bytes})> files =
        const <({String name, List<int> bytes})>[],
  }) async {
    final String url =
        '${ApiEndpoints.daAppBaseUrl}${ApiEndpoints.daGrievances}';
    final Map<String, Object?> payload = <String, Object?>{
      for (final MapEntry<String, Object?> entry in body.entries)
        if (entry.value != null) entry.key: entry.value,
    };
    files = _grievanceFiles(files);
    final String fileLog = files.isEmpty
        ? 'json'
        : 'form-data files: ${files.map((({String name, List<int> bytes}) file) => '${file.name} (${file.bytes.length} bytes)').join(', ')}';
    debugPrint('POST $url $fileLog ${jsonEncode(payload)}');
    try {
      final ApiResult result = files.isEmpty
          ? await client.send(
              method: 'POST',
              path: ApiEndpoints.daGrievances,
              body: payload,
              baseUrl: ApiEndpoints.daAppBaseUrl,
            )
          : await client.postForm(
              ApiEndpoints.daGrievances,
              fields: <String, String>{
                for (final MapEntry<String, Object?> entry in payload.entries)
                  entry.key: '${entry.value}',
              },
              files: files,
              baseUrl: ApiEndpoints.daAppBaseUrl,
            );
      debugPrint('POST $url ${result.statusCode} ${result.body}');
      return result;
    } on Object catch (error) {
      debugPrint('POST $url failed: $error');
      rethrow;
    }
  }

  /// Grievance tickets. The registry returns `data.items` and `data.pagination`.
  Future<ApiResult> grievances({int page = 1, int pageSize = 100}) {
    return client.get(
      ApiEndpoints.daGrievances,
      query: <String, String>{'page': '$page', 'page_size': '$pageSize'},
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Status counts for the grievance queue cards.
  Future<ApiResult> grievanceSummary() {
    return client.get(
      ApiEndpoints.daGrievanceSummary,
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// One grievance ticket, including the timeline carried on the body.
  Future<ApiResult> grievance(String ticketId) {
    return client.get(
      ApiEndpoints.daGrievance(ticketId),
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Timeline for one grievance ticket.
  Future<ApiResult> grievanceTimeline(String ticketId) {
    return client.get(
      ApiEndpoints.daGrievanceTimeline(ticketId),
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Files already attached to one grievance. `data` is a list.
  Future<ApiResult> grievanceAttachments(String ticketId) {
    return client.get(
      ApiEndpoints.daGrievanceAttachments(ticketId),
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Uploads one evidence file. The body is form-data with a `files` part.
  ///
  /// The registry answers with `data` as a list. The new id is `attachment`,
  /// and `scan_status` may still be Pending.
  Future<ApiResult> uploadGrievanceAttachment({
    required String ticketId,
    required String fileName,
    required List<int> bytes,
    String? documentLabel,
  }) {
    if (!grievanceAttachmentAllowed(fileName) || bytes.isEmpty) {
      debugPrint('Grievance attachment skipped (type): $fileName');
      return Future<ApiResult>.value(
        const ApiResult(
          statusCode: 0,
          status: ApiStatus.invalid,
          message: 'Use JPG, PNG, PDF, MP3, or WAV.',
        ),
      );
    }
    final String label = documentLabel?.trim() ?? '';
    return client.postForm(
      ApiEndpoints.daGrievanceAttachments(ticketId),
      fields: label.isEmpty
          ? const <String, String>{}
          : <String, String>{'document_label': label},
      files: <({String name, List<int> bytes})>[(name: fileName, bytes: bytes)],
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// File bytes for one attachment. A JSON error body stays on [ApiResult].
  Future<ApiResult> viewGrievanceAttachment({
    required String ticketId,
    required String attachmentId,
  }) {
    return client.get(
      ApiEndpoints.daGrievanceAttachmentView(ticketId, attachmentId),
      baseUrl: ApiEndpoints.daAppBaseUrl,
      binary: true,
    );
  }

  /// Submitter types, categories, and grievance types for the raise form.
  Future<ApiResult> grievanceOptions() {
    return client.get(
      ApiEndpoints.daGrievanceOptions,
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Areas for the raise form. No [parent] returns regions. The selected
  /// `area_id` is the next parent: `region-ET14` returns zones, `zone-ET1401`
  /// returns woredas, and `woreda-ET140108` returns kebeles.
  Future<ApiResult> grievanceAreas([String parent = '']) {
    return client.get(
      ApiEndpoints.daGrievanceAreas,
      query: parent.isEmpty ? null : <String, String>{'parent': parent},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Registry profile for one farmer. [farmerId] is the farmer UUID.
  Future<ApiResult> farmerProfile(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerProfile(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Plots for one farmer. The registry keys this path by registration id.
  Future<ApiResult> farmerPlots(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerPlots(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Visit history for one farmer, keyed by registration id.
  Future<ApiResult> farmerVisits(
    String farmerId, {
    int limit = 50,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.daFarmerVisits(farmerId),
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Pending farmer-record updates, keyed by registration id.
  Future<ApiResult> farmerUpdateStatus(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerUpdateStatus(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Signed photo for one farmer, keyed by registration id.
  Future<ApiResult> farmerPhoto(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerPhoto(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Signed-in agent record from `/v1/da-services/me`.
  Future<ApiResult> me() {
    return client.get(
      ApiEndpoints.daMe,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Signed-in development agent profile, including pending change requests.
  Future<ApiResult> profileMe() {
    return client.get(
      ApiEndpoints.daProfileMe,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Profile used to prefill a grievance. `data.profile.mobile` is the number.
  Future<ApiResult> myProfile() {
    return client.get(
      ApiEndpoints.daMyProfile,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Profile change requests, newest page first.
  ///
  /// [userId] is the IAM id, such as `…@iam.internal`.
  Future<ApiResult> profileChangeRequests({
    int limit = 50,
    int start = 0,
    String userId = '',
  }) {
    final String user = userId.trim();
    return client.get(
      ApiEndpoints.daProfileChangeRequests,
      query: <String, String>{
        'limit': '$limit',
        'start': '$start',
        if (user.isNotEmpty) 'user_id': user,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Stores one certificate or document. The form part is named `file`.
  Future<ApiResult> uploadProfileDocument({
    required String fileName,
    required List<int> bytes,
  }) {
    final String name = fileName.trim();
    if (name.isEmpty || bytes.isEmpty) {
      return Future<ApiResult>.value(
        const ApiResult(
          statusCode: 0,
          status: ApiStatus.invalid,
          message: 'Use JPG, PNG, or PDF.',
        ),
      );
    }
    return client.postForm(
      ApiEndpoints.daProfileUploads,
      fileField: 'file',
      files: <({String name, List<int> bytes})>[(name: name, bytes: bytes)],
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Submits one profile addition for supervisor approval.
  Future<ApiResult> submitProfileChange(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daProfileChangeRequests,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Livestock records for one farmer, keyed by registration id.
  Future<ApiResult> farmerLivestock(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerLivestock(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Knowledge-base categories, in registry sort order.
  Future<ApiResult> knowledgeCategories() {
    return client.get(
      ApiEndpoints.daKnowledgeCategories,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Published knowledge articles. [language] is `EN` or `AM`.
  Future<ApiResult> knowledgeArticles({
    String language = 'EN',
    int limit = 100,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.daKnowledgeArticles,
      query: <String, String>{
        'limit': '$limit',
        'start': '$start',
        'language': language,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Knowledge-base videos for one category. Omit [category] for every category.
  Future<ApiResult> knowledgeVideos({
    String? category,
    int limit = 100,
    int start = 0,
  }) {
    return client.get(
      ApiEndpoints.daKnowledgeVideos,
      query: <String, String>{
        'limit': '$limit',
        'start': '$start',
        if (category != null && category.isNotEmpty) 'category': category,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Sends one broadcast. The registry may refuse the caller.
  Future<ApiResult> broadcast(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daBroadcast,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Notifications for this development agent, newest first.
  Future<ApiResult> notifications({int limit = 20, int start = 0}) {
    return client.get(
      ApiEndpoints.daNotifications,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Marks the given registry notifications as read.
  Future<ApiResult> markNotificationsRead(List<String> notificationIds) {
    return client.send(
      method: 'PATCH',
      path: '${ApiEndpoints.daNotifications}/read',
      body: <String, Object>{'notification_ids': notificationIds},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Marks every notification for this agent as read.
  Future<ApiResult> markAllNotificationsRead() {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daNotificationsReadAll,
      baseUrl: ApiEndpoints.daEnvironment == 'staging'
          ? ApiEndpoints.daAppQaBaseUrl
          : ApiEndpoints.daDevelopmentBaseUrl,
    );
  }

  /// One knowledge article, including the HTML body.
  Future<ApiResult> knowledgeArticle(String name) {
    return client.get(
      ApiEndpoints.daKnowledgeArticle(name),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Crop submissions for one farmer. The list uses `source=submission`.
  /// [submissionId] loads that one record.
  Future<ApiResult> farmerCrops(
    String farmerId, {
    String? submissionId,
    String? source,
  }) {
    final Map<String, String> query = <String, String>{
      if (submissionId != null && submissionId.isNotEmpty)
        'submission_id': submissionId,
      if (source != null && source.isNotEmpty) 'source': source,
    };
    return client.get(
      ApiEndpoints.daFarmerCrops(farmerId),
      query: query.isEmpty ? null : query,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Credit applications for one farmer. The list is `data.data`.
  Future<ApiResult> farmerCreditApplications(
    String farmerId, {
    int page = 1,
    int limit = 20,
  }) {
    return client.get(
      ApiEndpoints.daFarmerCreditApplications(farmerId),
      query: <String, String>{'page': '$page', 'limit': '$limit'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Full profile for one credit application. The body is `data.data`.
  Future<ApiResult> farmerCreditProfile({
    required String farmerId,
    required String applicationId,
  }) {
    return client.get(
      ApiEndpoints.daFarmerCreditProfile(farmerId, applicationId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Lead credit rows for one application. [leadId] comes from the list.
  Future<ApiResult> farmerLeadCredit({
    required String farmerId,
    required String leadId,
  }) {
    return client.get(
      ApiEndpoints.daFarmerLeadCredit(farmerId, leadId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Saves the Planning step for one farmer.
  Future<ApiResult> saveFarmerCrops(
    String farmerId,
    Map<String, Object?> body,
  ) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daFarmerCrops(farmerId),
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }
}

class DaAgent {
  const DaAgent({
    required this.name,
    required this.roleLabel,
    required this.daId,
    this.kebele = '',
    this.woreda = '',
    this.region = '',
  });

  final String name;
  final String roleLabel;
  final String daId;
  final String kebele;
  final String woreda;
  final String region;
}

/// Counts from `data.visits`, `data.tasks`, and `data.sync`.
///
/// Farm visits show completed of planned. Tasks show open and done, with
/// urgent and due today on the line under that. Sync is clear only when
/// pending, failed, and conflicts are all zero.
class DaSummary {
  const DaSummary({
    required this.visitsCompleted,
    required this.visitsPlanned,
    required this.tasksOpen,
    required this.tasksDone,
    required this.tasksUrgent,
    required this.tasksDueToday,
    required this.syncPending,
    required this.syncFailed,
    required this.syncConflicts,
    this.followUpsCompleted = 0,
    this.advisoriesCompleted = 0,
    this.grievancesRaised = 0,
    this.lastReceivedAt,
  });

  final int visitsCompleted;
  final int visitsPlanned;
  final int tasksOpen;
  final int tasksDone;
  final int tasksUrgent;
  final int tasksDueToday;
  final int syncPending;
  final int syncFailed;
  final int syncConflicts;
  final int followUpsCompleted;
  final int advisoriesCompleted;
  final int grievancesRaised;
  final DateTime? lastReceivedAt;

  bool get syncClear => syncPending + syncFailed + syncConflicts == 0;
}

class DaPlanItem {
  const DaPlanItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.time,
    required this.status,
  });

  final String id;
  final String title;
  final String subtitle;
  final String time;
  final String status;
}

enum SummarySpan { last7, last30, last90, quarter, year }

/// Inclusive window ending on [day]. Last 7 days on 4 Nov 2026 is 29 Oct–4 Nov.
({String from, String to}) dashboardRange(
  DateTime day, [
  SummarySpan span = SummarySpan.last30,
]) {
  final DateTime end = DateTime(day.year, day.month, day.day);
  final DateTime start = switch (span) {
    SummarySpan.last7 => end.subtract(const Duration(days: 6)),
    SummarySpan.last30 => end.subtract(const Duration(days: 29)),
    SummarySpan.last90 => end.subtract(const Duration(days: 89)),
    SummarySpan.quarter => DateTime(
      end.year,
      ((end.month - 1) ~/ 3) * 3 + 1,
      1,
    ),
    SummarySpan.year => DateTime(end.year, 1, 1),
  };
  return (from: formatIsoDate(start), to: formatIsoDate(end));
}

String formatIsoDate(DateTime day) {
  final String month = day.month.toString().padLeft(2, '0');
  final String date = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$date';
}

/// IAM user id from a saved sign-in body, such as `…@iam.internal`.
String registryUserId(String body) {
  final String trimmed = body.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  try {
    final Object? decoded = jsonDecode(trimmed);
    if (decoded is! Map) {
      return '';
    }
    return _text(_map(_map(decoded['data'])?['user'])?['user']) ?? '';
  } on Object {
    return '';
  }
}

DaAgent? agentFromLogin(Map<String, Object?>? json) {
  final Map<String, Object?>? user = _map(_map(json?['data'])?['user']);
  if (user == null) {
    return null;
  }
  final Map<String, Object?>? scope = _map(
    _map(_map(user['profiles'])?['da_services'])?['scope'],
  );
  final ({String kebele, String woreda, String region}) place = _place(
    null,
    scope,
  );
  return DaAgent(
    name: _personName(user),
    roleLabel: '',
    daId: '',
    kebele: place.kebele,
    woreda: place.woreda,
    region: place.region,
  );
}

DaAgent? agentFromMe(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final Map<String, Object?>? user = _map(data['user']);
  final Map<String, Object?>? agent = _map(data['agent']);
  final ({String kebele, String woreda, String region}) place = _place(
    agent,
    _map(data['scope']),
  );
  final String agentName = _personName(agent);
  return DaAgent(
    name: agentName.isNotEmpty ? agentName : _personName(user),
    roleLabel: _text(data['role_label']) ?? '',
    daId: _text(data['da_id']) ?? '',
    kebele: place.kebele,
    woreda: place.woreda,
    region: place.region,
  );
}

class AttendanceToday {
  const AttendanceToday({
    required this.id,
    required this.nextAction,
    required this.punchedDate,
    required this.punchedTime,
  });

  final String id;
  final String nextAction;
  final String punchedDate;
  final String punchedTime;

  bool get punchOut => nextAction.trim().toLowerCase() == 'punch out';

  bool get punchIn => nextAction.trim().toLowerCase() == 'punch in';

  DateTime? get punchedAt {
    final RegExpMatch? date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$')
        .firstMatch(punchedDate.trim());
    if (date == null) {
      return null;
    }
    final RegExpMatch? time = RegExp(r'^(\d{2}):(\d{2})(?::(\d{2}))?')
        .firstMatch(punchedTime.trim());
    return DateTime(
      int.parse(date.group(1)!),
      int.parse(date.group(2)!),
      int.parse(date.group(3)!),
      time == null ? 0 : int.parse(time.group(1)!),
      time == null ? 0 : int.parse(time.group(2)!),
      time == null || time.group(3) == null ? 0 : int.parse(time.group(3)!),
    );
  }
}

AttendanceToday? attendanceTodayFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final String next = _text(data['next_action']) ?? '';
  if (next.isEmpty) {
    return null;
  }
  return AttendanceToday(
    id: _text(data['id']) ?? '',
    nextAction: next,
    punchedDate: _text(data['punched_date']) ?? '',
    punchedTime: _text(data['punched_time']) ?? '',
  );
}

class AttendancePunch {
  const AttendancePunch({
    required this.checkIn,
    required this.checkOut,
    required this.daId,
    required this.hoursLogged,
    required this.kebele,
    required this.punchedDate,
    required this.status,
    required this.user,
    required this.userName,
  });

  final String checkIn;
  final String checkOut;
  final String daId;
  final String hoursLogged;
  final String kebele;
  final String punchedDate;
  final String status;
  final String user;
  final String userName;

  DateTime? get punchedOn {
    final RegExpMatch? date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
        .firstMatch(punchedDate.trim());
    if (date == null) {
      return null;
    }
    return DateTime(
      int.parse(date.group(1)!),
      int.parse(date.group(2)!),
      int.parse(date.group(3)!),
    );
  }
}

/// Reads `data` when it is a list of punches. A map, as on the today call,
/// yields an empty list.
List<AttendancePunch> attendancePunchesFromResponse(
  Map<String, Object?>? json,
) {
  final Object? rows = json?['data'];
  if (rows is! List) {
    return const <AttendancePunch>[];
  }
  final List<AttendancePunch> punches = <AttendancePunch>[];
  for (final Object? row in rows) {
    final Map<String, Object?>? data = _map(row);
    if (data == null) {
      continue;
    }
    final String date = _text(data['punched_date']) ?? '';
    if (date.isEmpty) {
      continue;
    }
    punches.add(
      AttendancePunch(
        checkIn: _text(data['check_in']) ?? '',
        checkOut: _text(data['check_out']) ?? '',
        daId: _text(data['da_id']) ?? '',
        hoursLogged: _text(data['hours_logged']) ?? '',
        kebele: _text(data['kebele']) ?? '',
        punchedDate: date,
        status: _text(data['status']) ?? '',
        user: _text(data['user']) ?? '',
        userName: _text(data['user_name']) ?? '',
      ),
    );
  }
  return punches;
}

int attendancePunchTotal(Map<String, Object?>? json) {
  return _int(_map(json?['meta'])?['total']);
}

class AttendancePlace {
  const AttendancePlace({
    required this.region,
    required this.zone,
    required this.woreda,
    required this.kebele,
  });

  final String region;
  final String zone;
  final String woreda;
  final String kebele;
}

AttendancePlace attendancePlaceFromProfile(Map<String, Object?>? json) {
  final Map<String, Object?> profile =
      _map(_map(json?['data'])?['profile']) ?? <String, Object?>{};
  String pick(List<String> keys) {
    for (final String key in keys) {
      final String? text = _text(profile[key]);
      if (text != null && text.isNotEmpty) {
        return text;
      }
    }
    return '';
  }

  return AttendancePlace(
    region: pick(<String>['region', 'region_code', 'region_name']),
    zone: pick(<String>['zone', 'zone_code', 'zone_name']),
    woreda: pick(<String>['woreda', 'woreda_code', 'woreda_name']),
    kebele: pick(<String>['kebele', 'kebele_code', 'kebele_name']),
  );
}

/// `meta.total` is the completed-visit count. An empty `data` list still
/// reports that total.
int visitListTotal(Map<String, Object?>? json) {
  final Map<String, Object?>? meta = _map(json?['meta']);
  if (meta != null && meta.containsKey('total')) {
    return _int(meta['total']);
  }
  final Object? data = json?['data'];
  if (data is List) {
    return data.length;
  }
  return 0;
}

/// Raised grievances are the `All` card on the grievance summary.
int grievanceRaisedCount(Map<String, Object?>? json) {
  for (final DaGrievanceCard card in grievanceCardsFromResponse(json)) {
    if (card.status == 'All' || card.label == 'All') {
      return card.count;
    }
  }
  return 0;
}

DaSummary? summaryFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final Map<String, Object?> visits =
      _map(data['visits']) ?? <String, Object?>{};
  final Map<String, Object?> tasks = _map(data['tasks']) ?? <String, Object?>{};
  final Map<String, Object?> sync = _map(data['sync']) ?? <String, Object?>{};
  return DaSummary(
    visitsCompleted: _int(visits['completed']),
    visitsPlanned: _int(visits['planned']),
    tasksOpen: _int(tasks['open']),
    tasksDone: _int(tasks['done']),
    tasksUrgent: _int(tasks['urgent']),
    tasksDueToday: _int(tasks['due_today']),
    syncPending: _int(sync['server_pending']),
    syncFailed: _int(sync['failed']),
    syncConflicts: _int(sync['conflicts']),
    lastReceivedAt: _time(sync['last_received_at']),
  );
}

enum ReceivedUnit { justNow, minutes, hours, days }

/// How long ago [at] was, measured from [now]. The registry timestamp has no
/// zone, so both values are compared as written.
({ReceivedUnit unit, int count})? receivedAgo(DateTime? at, DateTime now) {
  if (at == null) {
    return null;
  }
  final DateTime end = DateTime(
    now.year,
    now.month,
    now.day,
    now.hour,
    now.minute,
    now.second,
  );
  final DateTime start = DateTime(
    at.year,
    at.month,
    at.day,
    at.hour,
    at.minute,
    at.second,
  );
  final Duration delta = end.difference(start);
  if (delta.isNegative || delta.inMinutes < 1) {
    return (unit: ReceivedUnit.justNow, count: 0);
  }
  if (delta.inMinutes < 60) {
    return (unit: ReceivedUnit.minutes, count: delta.inMinutes);
  }
  if (delta.inHours < 24) {
    return (unit: ReceivedUnit.hours, count: delta.inHours);
  }
  return (unit: ReceivedUnit.days, count: delta.inDays);
}

class DaVisit {
  const DaVisit({
    required this.name,
    required this.farmerId,
    required this.kebele,
    required this.purpose,
    required this.uiStatus,
    required this.plannerStatus,
    required this.physicalStatus,
    required this.scheduledAt,
    this.crop = '',
    this.regId = '',
    this.farmerName = '',
    this.confirmation = '',
    this.latitude,
    this.longitude,
  });

  final String name;
  final String farmerId;
  final String farmerName;
  final String kebele;
  final String purpose;
  final String crop;
  final String uiStatus;
  final String plannerStatus;
  final String physicalStatus;
  final DateTime? scheduledAt;
  final String regId;
  final String confirmation;
  final double? latitude;
  final double? longitude;

  /// Registry id when the visit has one, otherwise the farmer id.
  String get farmerLabel {
    if (regId.isNotEmpty) {
      return regId;
    }
    return farmerId;
  }
}

class VisitCounts {
  const VisitCounts({
    required this.planned,
    required this.completed,
    required this.missed,
    required this.onTimePercent,
  });

  final int planned;
  final int completed;
  final int missed;

  /// Null when no visit is completed, which the board shows as a dash.
  final int? onTimePercent;
}

class DaVisitDetail {
  const DaVisitDetail({
    required this.name,
    required this.farmerId,
    required this.kebele,
    required this.woreda,
    required this.region,
    required this.purpose,
    required this.priority,
    required this.visitType,
    required this.durationMin,
    required this.scheduledAt,
    this.daId = '',
    this.farmerName = '',
    this.plotRef = '',
    this.physicalStatus = '',
    this.uiStatus = '',
    this.plannerStatus = '',
    this.latitude,
    this.longitude,
    this.outcome = '',
    this.nextActionType = '',
    this.nextActionDate,
    this.timeline = const <VisitEvent>[],
  });

  final String name;
  final String farmerId;
  final String kebele;
  final String woreda;
  final String region;
  final String purpose;
  final String priority;
  final String visitType;
  final int durationMin;
  final DateTime? scheduledAt;
  final String daId;
  final String farmerName;
  final String plotRef;
  final String physicalStatus;
  final String uiStatus;
  final String plannerStatus;
  final double? latitude;
  final double? longitude;

  /// Logged outcome text. Empty when the visit has none yet.
  final String outcome;

  /// Next-action label. "None" from the API is stored as empty.
  final String nextActionType;
  final DateTime? nextActionDate;
  final List<VisitEvent> timeline;

  /// Kebele, woreda, then region. Empty parts are left out.
  String get place {
    return <String>[
      kebele,
      woreda,
      region,
    ].where((String part) => part.isNotEmpty).join(' · ');
  }
}

DaVisitDetail? visitFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null || data.isEmpty) {
    return null;
  }
  return DaVisitDetail(
    name: _text(data['name']) ?? '',
    farmerId: _text(data['farmer_id']) ?? '',
    kebele: _text(data['kebele']) ?? '',
    woreda: _text(data['woreda']) ?? '',
    region: _text(data['region']) ?? '',
    purpose: _text(data['purpose']) ?? '',
    priority: _text(data['priority']) ?? '',
    visitType: _text(data['visit_type']) ?? '',
    durationMin: _int(data['duration_min']),
    scheduledAt: _time(data['scheduled_at']),
    daId: _text(data['da_id']) ?? '',
    farmerName: _text(data['farmer_name']) ?? '',
    plotRef: _text(data['plot_ref']) ?? '',
    physicalStatus: _text(data['physical_status']) ?? '',
    uiStatus: _text(data['ui_status']) ?? '',
    plannerStatus: _text(data['planner_status']) ?? '',
    latitude: _coord(data['location_lat']),
    longitude: _coord(data['location_lng']),
    outcome: _loggedText(data['outcome']),
    nextActionType: _nextActionType(data['next_action_type']),
    nextActionDate: _time(data['next_action_date']),
    timeline: <VisitEvent>[
      for (final Object? item in _list(data['timeline']))
        if (_map(item) case final Map<String, Object?> event)
          VisitEvent(
            by: _text(event['by']) ?? '',
            done: event['done'] == true,
            label: _text(event['label']) ?? '',
            when: _text(event['when']) ?? '',
          ),
    ],
  );
}

class VisitEvent {
  const VisitEvent({
    required this.by,
    required this.done,
    required this.label,
    required this.when,
  });

  final String by;
  final bool done;
  final String label;
  final String when;
}

List<DaVisit> visitsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is! List) {
    return const <DaVisit>[];
  }
  return <DaVisit>[
    for (final Object? item in data)
      if (_map(item) case final Map<String, Object?> row)
        DaVisit(
          name: _text(row['name']) ?? '',
          farmerId: _text(row['farmer_id']) ?? '',
          farmerName: _text(row['farmer_name']) ?? '',
          regId:
              _text(row['reg_id']) ??
              _text(row['farmer_reg_id']) ??
              _text(row['registration_id']) ??
              '',
          kebele: _text(row['kebele']) ?? '',
          purpose: _text(row['purpose']) ?? '',
          crop:
              _text(row['crop']) ??
              _text(row['crop_name']) ??
              _text(row['crop_type']) ??
              '',
          uiStatus: _text(row['ui_status']) ?? '',
          plannerStatus: _text(row['planner_status']) ?? '',
          physicalStatus: _text(row['physical_status']) ?? '',
          confirmation:
              _text(row['confirmation_status']) ??
              _text(row['farmer_confirmation']) ??
              '',
          scheduledAt: _time(row['scheduled_at']),
          latitude: _coord(
            row['location_lat'] ?? row['latitude'] ?? row['lat'],
          ),
          longitude: _coord(
            row['location_lng'] ?? row['longitude'] ?? row['lng'],
          ),
        ),
  ];
}

class DaGathering {
  const DaGathering({
    required this.name,
    required this.title,
    required this.place,
    required this.scheduledAt,
    this.uiStatus = '',
    this.physicalStatus = '',
    this.plannerStatus = '',
  });

  final String name;
  final String title;
  final String place;
  final DateTime? scheduledAt;
  final String uiStatus;
  final String physicalStatus;
  final String plannerStatus;

  String get label => title.isNotEmpty ? title : name;
}

List<DaGathering> gatheringsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is! List) {
    return const <DaGathering>[];
  }
  return <DaGathering>[
    for (final Object? item in data)
      if (_map(item) case final Map<String, Object?> row)
        if ((_text(row['title']) ?? _text(row['name']) ?? '').isNotEmpty)
          DaGathering(
            name: _text(row['name']) ?? '',
            title: _text(row['title']) ?? '',
            place: _gatheringPlace(row),
            scheduledAt: _time(row['scheduled_at']),
            uiStatus: _text(row['ui_status']) ?? '',
            physicalStatus: _text(row['physical_status']) ?? '',
            plannerStatus: _text(row['planner_status']) ?? '',
          ),
  ];
}

class GatheringAttendee {
  const GatheringAttendee({
    required this.farmerId,
    required this.name,
    required this.phone,
    required this.smsStatus,
  });

  final String farmerId;
  final String name;
  final String phone;
  final String smsStatus;
}

class GatheringDetail {
  const GatheringDetail({
    required this.name,
    required this.title,
    required this.venue,
    required this.status,
    required this.scheduledAt,
    required this.attendees,
  });

  final String name;
  final String title;
  final String venue;
  final String status;
  final DateTime? scheduledAt;
  final List<GatheringAttendee> attendees;

  String get label => title.isNotEmpty ? title : name;
}

/// One gathering from `data` when the registry returns the record, not a list.
GatheringDetail? gatheringDetailFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final String name = _text(data['name']) ?? '';
  final String title = _text(data['title']) ?? '';
  if (name.isEmpty && title.isEmpty) {
    return null;
  }
  final Map<String, Object?>? location = _map(data['location']);
  return GatheringDetail(
    name: name,
    title: title,
    venue: _gatheringVenue(data, location),
    status:
        _text(data['status']) ??
        _text(data['ui_status']) ??
        _text(data['physical_status']) ??
        '',
    scheduledAt: _time(data['scheduled_at']),
    attendees: <GatheringAttendee>[
      for (final Object? item in _list(data['attendees']))
        if (_map(item) case final Map<String, Object?> row)
          GatheringAttendee(
            farmerId: _text(row['farmer_id']) ?? '',
            name: _text(row['farmer_name']) ?? _text(row['name']) ?? '',
            phone: _text(row['phone']) ?? '',
            smsStatus: _text(row['sms_status']) ?? _text(row['status']) ?? '',
          ),
    ],
  );
}

String _gatheringVenue(
  Map<String, Object?> row,
  Map<String, Object?>? location,
) {
  final String named =
      _text(location?['name']) ?? _text(row['location_name']) ?? '';
  if (named.isNotEmpty) {
    return named;
  }
  final String address =
      _text(row['address']) ?? _text(location?['address']) ?? '';
  final String first = address.split(',').first.trim();
  return first;
}

String _gatheringPlace(Map<String, Object?> row) {
  final Map<String, Object?>? location = _map(row['location']);
  final String address =
      _text(row['address']) ?? _text(location?['address']) ?? '';
  final List<String> parts = address
      .split(',')
      .map((String part) => part.trim())
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.length >= 2) {
    return parts[1];
  }
  return _text(location?['name']) ??
      _text(row['location_name']) ??
      _text(row['kebele']) ??
      '';
}

/// Planned excludes overdue visits. On-time stays unknown until one is completed.
VisitCounts visitCounts(List<DaVisit> visits) {
  int planned = 0;
  int completed = 0;
  int missed = 0;
  int onTime = 0;
  for (final DaVisit visit in visits) {
    final String ui = visit.uiStatus.toLowerCase();
    final String physical = visit.physicalStatus.toLowerCase();
    final String planner = visit.plannerStatus.toLowerCase();
    final bool done = ui.contains('complete') || physical.contains('complete');
    final bool moved =
        ui == 'missed' ||
        ui == 'rescheduled' ||
        physical == 'missed' ||
        physical == 'rescheduled' ||
        planner == 'missed' ||
        planner == 'rescheduled';
    if (done) {
      completed += 1;
      if (planner == 'on_time' ||
          planner == 'ontime' ||
          planner == 'completed') {
        onTime += 1;
      }
    } else if (moved) {
      missed += 1;
    } else if ((ui == 'planned' || physical == 'planned') &&
        planner != 'overdue') {
      planned += 1;
    }
  }
  return VisitCounts(
    planned: planned,
    completed: completed,
    missed: missed,
    onTimePercent: completed == 0 ? null : ((onTime * 100) / completed).round(),
  );
}

class RegistryFarmer {
  const RegistryFarmer({
    required this.farmerId,
    required this.name,
    required this.regId,
    required this.kebele,
    required this.woreda,
    required this.region,
    required this.phone,
    this.zone = '',
    this.landHectares = 0,
    this.plotCount = 0,
    this.registeredAt = '',
  });

  final String farmerId;
  final String name;
  final String regId;
  final String kebele;
  final String woreda;
  final String region;
  final String zone;
  final String phone;
  final double landHectares;
  final int plotCount;
  final String registeredAt;

  /// `FR-… · kebele, woreda`, omitting any empty part.
  String get meta {
    final String place = <String>[
      kebele,
      woreda,
    ].where((String part) => part.isNotEmpty).join(', ');
    if (regId.isEmpty) {
      return place;
    }
    if (place.isEmpty) {
      return regId;
    }
    return '$regId · $place';
  }

  String get initials {
    final List<String> parts = name
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .take(2)
        .toList();
    if (parts.isEmpty) {
      return '';
    }
    return parts.map((String part) => part[0].toUpperCase()).join();
  }
}

class FarmerRegistryProfile {
  const FarmerRegistryProfile({
    required this.farmerId,
    required this.name,
    required this.regId,
    required this.phone,
    required this.email,
    required this.kebele,
    required this.woreda,
    required this.region,
    required this.totalLandArea,
    required this.lastVisitDate,
    required this.verificationState,
  });

  final String farmerId;
  final String name;
  final String regId;
  final String phone;
  final String email;
  final String kebele;
  final String woreda;
  final String region;
  final double totalLandArea;
  final String lastVisitDate;
  final String verificationState;

  bool get active {
    final String state = verificationState.toLowerCase();
    return state.isEmpty || state == 'active' || state == 'approved';
  }

  String get place {
    return <String>[
      woreda,
      region,
    ].where((String part) => part.isNotEmpty).join(', ');
  }

  String get phoneLabel => displayFarmerPhone(phone);
}

class FarmerPlot {
  const FarmerPlot({
    required this.plot,
    required this.landUse,
    required this.area,
    required this.soil,
    required this.kebele,
    required this.ownership,
  });

  final String plot;
  final String landUse;
  final String area;
  final String soil;
  final String kebele;
  final String ownership;
}

class FarmerVisitRecord {
  const FarmerVisitRecord({
    required this.visitType,
    required this.status,
    required this.outcome,
    required this.scheduledAt,
  });

  final String visitType;
  final String status;
  final String outcome;
  final String scheduledAt;

  String get title {
    if (visitType.isEmpty) {
      return status;
    }
    if (status.isEmpty) {
      return visitType;
    }
    return '$visitType · $status';
  }
}

class FarmerVisitPage {
  const FarmerVisitPage({required this.total, required this.visits});

  final int total;
  final List<FarmerVisitRecord> visits;
}

class FarmerLivestockEntry {
  const FarmerLivestockEntry({
    required this.id,
    required this.status,
    required this.headCount,
  });

  final String id;
  final String status;
  final int headCount;
}

class RegistrySchedule {
  const RegistrySchedule({required this.date, required this.time});

  final String date;
  final String time;
}

/// `05 Nov 2026` and `09:00` for a registry timestamp such as
/// `2026-11-05 09:00:00`.
RegistrySchedule registrySchedule(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return RegistrySchedule(date: raw, time: '');
  }
  final DateTime time = parsed.toLocal();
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
  return RegistrySchedule(
    date:
        '${time.day.toString().padLeft(2, '0')} ${months[time.month - 1]} ${time.year}',
    time:
        '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
  );
}

/// `20 Nov 2026, 12:36` for a registry timestamp such as
/// `2026-11-20 12:36:04`.
String registryDateTime(String raw) {
  if (raw.trim().isEmpty) {
    return '';
  }
  final RegistrySchedule schedule = registrySchedule(raw);
  if (schedule.time.isEmpty) {
    return schedule.date;
  }
  return '${schedule.date}, ${schedule.time}';
}

String displayFarmerPhone(String raw) {
  final String compact = raw.replaceAll(RegExp(r'[\s-]'), '');
  if (compact.isEmpty) {
    return '';
  }
  if (compact.startsWith('+')) {
    return compact;
  }
  if (compact.startsWith('251')) {
    return '+$compact';
  }
  if (compact.startsWith('0') && compact.length == 10) {
    return '+251${compact.substring(1)}';
  }
  if (RegExp(r'^9\d{8}$').hasMatch(compact)) {
    return '+251$compact';
  }
  return raw.trim();
}

class DaOwnProfile {
  const DaOwnProfile({
    required this.activeStatus,
    required this.salutation,
    required this.firstName,
    required this.fatherName,
    required this.fullName,
    required this.faydaId,
    required this.gender,
    required this.maritalStatus,
    required this.birthMonthName,
    required this.birthYearEc,
    required this.mobile,
    required this.email,
    required this.educationTier,
    required this.position,
    required this.specialisation,
    required this.country,
    required this.regionName,
    required this.zoneName,
    required this.woredaName,
    required this.kebeleName,
    required this.kebele,
    required this.daId,
    required this.joinedAt,
    required this.changes,
    this.photoUrl = '',
    this.family = const <DaFamilyMember>[],
    this.qualifications = const <DaQualification>[],
  });

  final String activeStatus;
  final String salutation;
  final String firstName;
  final String fatherName;
  final String fullName;
  final String faydaId;
  final String gender;
  final String maritalStatus;
  final String birthMonthName;
  final int birthYearEc;
  final String mobile;
  final String email;
  final String educationTier;
  final String position;
  final String specialisation;
  final String country;
  final String regionName;
  final String zoneName;
  final String woredaName;
  final String kebeleName;
  final String kebele;
  final String daId;
  final String joinedAt;
  final List<DaProfileChange> changes;
  final String photoUrl;
  final List<DaFamilyMember> family;
  final List<DaQualification> qualifications;

  bool get active => activeStatus.toLowerCase() == 'active';

  int get certificateCount {
    var count = 0;
    for (final DaQualification item in qualifications) {
      count += item.certificates.length;
    }
    return count;
  }

  int get kebeleCount => kebeleName.isNotEmpty || kebele.isNotEmpty ? 1 : 0;

  String get placeName {
    if (kebeleName.isNotEmpty) {
      return kebeleName;
    }
    if (woredaName.isNotEmpty) {
      return woredaName;
    }
    return '';
  }
}

class DaFieldChange {
  const DaFieldChange({
    required this.field,
    required this.fromValue,
    required this.toValue,
  });

  final String field;
  final String fromValue;
  final String toValue;
}

class DaProfileChange {
  const DaProfileChange({
    required this.name,
    required this.section,
    required this.status,
    required this.reason,
    required this.decisionNote,
    required this.approver,
    required this.decidedAt,
    required this.createdAt,
    required this.registryApproval,
    required this.registrySyncState,
    required this.registryReference,
    required this.fields,
    this.statusLabel = '',
  });

  final String name;
  final String section;
  final String status;
  final String statusLabel;
  final String reason;
  final String decisionNote;
  final String approver;
  final String decidedAt;
  final String createdAt;
  final String registryApproval;
  final String registrySyncState;
  final String registryReference;
  final List<DaFieldChange> fields;

  bool matchesStatus(String filter) {
    final String wanted = filter.toLowerCase();
    return status.toLowerCase() == wanted ||
        registryApproval.toLowerCase() == wanted;
  }
}

/// One-decimal years and `Oct 2019` for a join date. Null when it is missing.
ServiceTenure? serviceTenure(String joinedAt, DateTime today) {
  final DateTime? joined = DateTime.tryParse(joinedAt);
  if (joined == null) {
    return null;
  }
  int months = (today.year - joined.year) * 12 + today.month - joined.month;
  if (today.day < joined.day) {
    months -= 1;
  }
  if (months < 0) {
    months = 0;
  }
  const List<String> names = <String>[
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
  return ServiceTenure(
    years: (months / 12).toStringAsFixed(1),
    since: '${names[joined.month - 1]} ${joined.year}',
  );
}

class ServiceTenure {
  const ServiceTenure({required this.years, required this.since});

  final String years;
  final String since;
}

class KnowledgeCategory {
  const KnowledgeCategory({
    required this.name,
    required this.label,
    required this.labelAm,
    required this.sortOrder,
  });

  final String name;
  final String label;
  final String labelAm;
  final int sortOrder;

  String labelFor(String languageCode) {
    if (languageCode.toLowerCase().startsWith('am') && labelAm.isNotEmpty) {
      return labelAm;
    }
    return label.isNotEmpty ? label : name;
  }
}

class KnowledgeArticle {
  const KnowledgeArticle({
    required this.name,
    required this.title,
    required this.summary,
    required this.category,
    required this.source,
    required this.publishedOn,
    required this.sendCount,
    required this.languages,
    this.body = '',
  });

  final String name;
  final String title;
  final String summary;
  final String category;
  final String source;
  final String publishedOn;
  final int sendCount;
  final List<String> languages;
  final String body;

  String get smsText => summary.isNotEmpty ? summary : body;
}

class KnowledgeVideo {
  const KnowledgeVideo({
    required this.name,
    required this.title,
    required this.category,
    required this.publishedOn,
    required this.duration,
    required this.youtubeId,
    required this.thumbnailUrl,
  });

  final String name;
  final String title;
  final String category;
  final String publishedOn;
  final String duration;
  final String youtubeId;
  final String thumbnailUrl;
}

class KnowledgeVideoPage {
  const KnowledgeVideoPage({required this.videos, this.total = 0});

  final List<KnowledgeVideo> videos;
  final int total;
}

/// Plain text from a knowledge article HTML body.
String knowledgePlainText(String html) {
  final String broken = html.replaceAll(
    RegExp(r'</p>', caseSensitive: false),
    '\n\n',
  );
  final String stripped = broken.replaceAll(RegExp(r'<[^>]+>'), '');
  return stripped
      .replaceAll('&amp;', '&')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll(RegExp(r'[ \t]+\n'), '\n')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();
}

int knowledgeSegments(String text) {
  if (text.isEmpty) {
    return 0;
  }
  final int parts = (text.length / 160).ceil();
  return parts < 1 ? 1 : parts;
}

/// Calendar date for a knowledge article. A date-only value stays on that day.
String knowledgeDateLabel(String raw) {
  final Match? date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$')
      .firstMatch(raw.trim());
  if (date == null) {
    return grievanceDateLabel(raw);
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
  final int month = int.parse(date.group(2)!);
  if (month < 1 || month > 12) {
    return raw;
  }
  return '${int.parse(date.group(3)!)} ${months[month - 1]} ${date.group(1)}';
}

/// `04 Nov 2026, 17:08` for a registry timestamp.
String registryStamp(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw);
  if (parsed == null) {
    return raw;
  }
  final DateTime time = parsed.toLocal();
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
  final String date =
      '${time.day.toString().padLeft(2, '0')} ${months[time.month - 1]} ${time.year}';
  final String clock =
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  return '$date, $clock';
}

/// Whole years since [joinedAt] on [today]. Null when the date is missing.
int? serviceYears(String joinedAt, DateTime today) {
  final DateTime? joined = DateTime.tryParse(joinedAt);
  if (joined == null) {
    return null;
  }
  int years = today.year - joined.year;
  final DateTime anniversary = DateTime(today.year, joined.month, joined.day);
  if (today.isBefore(anniversary)) {
    years -= 1;
  }
  if (years < 0) {
    return 0;
  }
  return years;
}

String formatHectares(double area) {
  if (area == area.roundToDouble()) {
    return area.toStringAsFixed(1);
  }
  return area.toString();
}

class DaGrievanceTicket {
  const DaGrievanceTicket({
    required this.ticketId,
    required this.subject,
    required this.category,
    required this.complainant,
    required this.location,
    required this.status,
    required this.createdAt,
  });

  final String ticketId;
  final String subject;
  final String category;
  final String complainant;
  final String location;
  final String status;
  final String createdAt;

  /// `10 Nov 2026` when [createdAt] is a registry timestamp.
  String get submittedLabel => grievanceDateLabel(createdAt);
}

class DaGrievanceEvent {
  const DaGrievanceEvent({
    required this.action,
    required this.actor,
    required this.detail,
    required this.timestamp,
  });

  final String action;
  final String actor;
  final String detail;
  final String timestamp;
}

class DaGrievanceDetail {
  const DaGrievanceDetail({
    required this.ticketId,
    required this.subject,
    required this.category,
    required this.complainant,
    required this.role,
    required this.location,
    required this.status,
    required this.submittedAt,
    required this.slaDue,
    required this.timeline,
    this.attachments = const <DaGrievanceAttachment>[],
  });

  final String ticketId;
  final String subject;
  final String category;
  final String complainant;
  final String role;
  final String location;
  final String status;
  final String submittedAt;
  final String slaDue;
  final List<DaGrievanceEvent> timeline;
  final List<DaGrievanceAttachment> attachments;

  String get submittedLabel => grievanceDateLabel(submittedAt);

  String get slaDueLabel => grievanceDateLabel(slaDue);
}

class DaGrievanceChoice {
  const DaGrievanceChoice({required this.code, required this.label});

  final String code;
  final String label;
}

class DaGrievanceCategoryOption {
  const DaGrievanceCategoryOption({
    required this.code,
    required this.label,
    required this.subcategories,
    this.preferred = false,
  });

  final String code;
  final String label;
  final List<String> subcategories;
  final bool preferred;
}

class DaGrievanceOptions {
  const DaGrievanceOptions({
    required this.submitterTypes,
    required this.categories,
  });

  final List<DaGrievanceChoice> submitterTypes;
  final List<DaGrievanceCategoryOption> categories;
}

class DaKebeleArea {
  const DaKebeleArea({
    required this.id,
    required this.name,
    required this.code,
    this.aliases = const <String>[],
  });

  final String id;
  final String name;
  final String code;
  final List<String> aliases;
}

/// `10 Nov 2026` for a registry timestamp. Empty and unparsed text stay as given.
String grievanceDateLabel(String raw) {
  final DateTime? parsed = DateTime.tryParse(raw.replaceFirst(' ', 'T'));
  if (parsed == null) {
    return raw;
  }
  final DateTime time = parsed.toLocal();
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
  return '${time.day} ${months[time.month - 1]} ${time.year}';
}

class DaGrievanceAttachment {
  const DaGrievanceAttachment({
    required this.id,
    required this.name,
    required this.label,
    required this.sizeLabel,
    this.mimeType = '',
    this.createdAt = '',
    this.scanStatus = '',
  });

  final String id;
  final String name;
  final String label;
  final String sizeLabel;
  final String mimeType;
  final String createdAt;
  final String scanStatus;

  bool get isAudio {
    final String type = mimeType.toLowerCase();
    if (type.startsWith('audio/')) {
      return true;
    }
    final String lower = name.toLowerCase();
    return lower.endsWith('.mp3') ||
        lower.endsWith('.m4a') ||
        lower.endsWith('.wav') ||
        lower.endsWith('.aac');
  }

  bool get isReady {
    final String status = scanStatus.toLowerCase();
    return status.isEmpty || status == 'clean';
  }
}

/// Attachment list. The registry returns `data` as a list, which may be empty.
List<DaGrievanceAttachment> grievanceAttachmentsFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['items'] ?? _map(data)?['attachments'];
  if (rows is! List) {
    return const <DaGrievanceAttachment>[];
  }
  return <DaGrievanceAttachment>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> file)
        if (_attachmentId(file) case final String id)
          DaGrievanceAttachment(
            id: id,
            name: _attachmentName(file),
            label:
                _text(file['document_label']) ??
                _text(file['label']) ??
                _text(file['description']) ??
                '',
            sizeLabel: _attachmentSize(file),
            mimeType: _text(file['mime_type']) ?? '',
            createdAt:
                _text(file['creation']) ??
                _text(file['created_on']) ??
                _text(file['scanned_at']) ??
                '',
            scanStatus: _text(file['scan_status']) ?? '',
          ),
  ];
}

String? _attachmentId(Map<String, Object?> file) {
  return _scalar(
        file['attachment'] ??
            file['attachment_id'] ??
            file['id'] ??
            file['name'] ??
            file['file_id'],
      ) ??
      _text(file['file_name']) ??
      _text(file['filename']);
}

String _attachmentName(Map<String, Object?> file) {
  return _text(file['file_name']) ??
      _text(file['filename']) ??
      _text(file['name']) ??
      _text(file['document_label']) ??
      _text(file['label']) ??
      'Attachment';
}

String _attachmentSize(Map<String, Object?> file) {
  final Object? raw = file['file_size'] ?? file['size'] ?? file['size_bytes'];
  if (raw is num && raw > 0) {
    return _byteLabel(raw.round());
  }
  return _text(file['size_label']) ?? _text(file['file_size']) ?? '';
}

String? _scalar(Object? value) {
  if (value is num) {
    return value.toString();
  }
  return _text(value);
}

String _byteLabel(int bytes) {
  final double mb = bytes / (1024 * 1024);
  if (mb >= 0.1) {
    return '${mb.toStringAsFixed(1)} MB';
  }
  final double kb = bytes / 1024;
  if (kb >= 0.1) {
    return '${kb.toStringAsFixed(0)} KB';
  }
  return '$bytes B';
}

class DaGrievanceCard {
  const DaGrievanceCard({
    required this.status,
    required this.label,
    required this.count,
    required this.order,
  });

  final String status;
  final String label;
  final int count;
  final int order;
}

/// Ticket page. Older bodies put the list on `data`. The current registry
/// puts it on `data.items`.
List<DaGrievanceTicket> grievancesFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is List ? data : _map(data)?['items'];
  if (rows is! List) {
    return const <DaGrievanceTicket>[];
  }
  return <DaGrievanceTicket>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> ticket)
        if (_text(ticket['ticket_id']) ??
                _text(ticket['ticket_number']) ??
                _text(ticket['name'])
            case final String ticketId)
          DaGrievanceTicket(
            ticketId: ticketId,
            subject:
                _text(ticket['subject']) ??
                _text(ticket['description']) ??
                _text(ticket['grievance_type_name']) ??
                '',
            category:
                _text(ticket['category']) ??
                _text(ticket['service_category']) ??
                _text(ticket['grievance_type_name']) ??
                '',
            complainant:
                _text(ticket['complainant_name']) ??
                _text(ticket['submitter_name']) ??
                '',
            location: _text(ticket['location']) ?? '',
            status: _text(ticket['status']) ?? '',
            createdAt:
                _text(ticket['created_at']) ??
                _text(ticket['submitted_on']) ??
                '',
          ),
  ];
}

List<DaGrievanceCard> grievanceCardsFromResponse(Map<String, Object?>? json) {
  final Object? rows = _map(json?['data'])?['cards'];
  if (rows is! List) {
    return const <DaGrievanceCard>[];
  }
  final List<DaGrievanceCard> cards = <DaGrievanceCard>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> card)
        if (_text(card['status']) ?? _text(card['label'])
            case final String status)
          DaGrievanceCard(
            status: status,
            label: _text(card['label']) ?? status,
            count: _int(card['count']),
            order: _int(card['order']),
          ),
  ]..sort((DaGrievanceCard a, DaGrievanceCard b) => a.order.compareTo(b.order));
  return cards;
}

/// `data` is one ticket. Null strings are omitted. [created_at] falls back
/// to the first timeline timestamp.
DaGrievanceDetail? grievanceDetailFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final Map<String, Object?>? submitter = _map(data['submitter']);
  final Map<String, Object?>? sla = _map(data['sla']);
  final String? ticketId =
      _text(data['ticket_id']) ??
      _text(data['ticket_number']) ??
      _text(data['name']);
  if (ticketId == null) {
    return null;
  }
  final List<DaGrievanceEvent> timeline = grievanceEvents(data['timeline']);
  final String description = _text(data['description']) ?? '';
  final String submittedAt =
      _text(data['created_at']) ??
      _text(data['submitted_on']) ??
      _text(sla?['sla_start_at']) ??
      (timeline.isEmpty ? null : timeline.first.timestamp) ??
      '';
  return DaGrievanceDetail(
    ticketId: ticketId,
    subject:
        _text(data['subject']) ??
        _heading(description) ??
        _text(data['grievance_type_name']) ??
        '',
    category:
        _text(data['category']) ??
        _text(data['service_category']) ??
        _text(data['grievance_type_name']) ??
        '',
    complainant:
        _text(data['complainant_name']) ?? _text(submitter?['name']) ?? '',
    role:
        _text(data['complainant_role']) ??
        _text(submitter?['submitter_type']) ??
        '',
    location: _grievancePlace(data),
    status: _text(data['status']) ?? '',
    submittedAt: submittedAt,
    slaDue: _text(data['sla_due_date']) ?? _text(sla?['sla_due_date']) ?? '',
    timeline: timeline,
    attachments: grievanceAttachmentsFromResponse(<String, Object?>{
      'data': data,
    }),
  );
}

String? _heading(String description) {
  for (final String line in description.split('\n')) {
    final String trimmed = line.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
  }
  return null;
}

/// Timeline route returns `data` as a list. A ticket body uses `data.timeline`.
List<DaGrievanceEvent> grievanceTimelineFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  if (data is List) {
    return grievanceEvents(data);
  }
  return grievanceEvents(_map(data)?['timeline']);
}

List<DaGrievanceEvent> grievanceEvents(Object? rows) {
  if (rows is! List) {
    return const <DaGrievanceEvent>[];
  }
  return <DaGrievanceEvent>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> event)
        if (_text(event['action']) ??
                _text(event['entry_type']) ??
                _text(event['actor']) ??
                _text(event['author_name']) ??
                _text(event['detail']) ??
                _text(event['body'])
            case final String _)
          DaGrievanceEvent(
            action: _text(event['action']) ?? _text(event['entry_type']) ?? '',
            actor: _text(event['actor']) ?? _text(event['author_name']) ?? '',
            detail:
                _text(event['detail']) ??
                _text(event['body']) ??
                _text(event['action_taken']) ??
                '',
            timestamp:
                _text(event['timestamp']) ?? _text(event['created_on']) ?? '',
          ),
  ];
}

DaGrievanceOptions? grievanceOptionsFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final List<DaGrievanceChoice> submitters = <DaGrievanceChoice>[
    for (final Object? row in _list(data['submitter_types']))
      if (_map(row) case final Map<String, Object?> type)
        if (_text(type['type_name']) case final String label)
          DaGrievanceChoice(code: _text(type['code']) ?? '', label: label),
  ];
  final List<DaGrievanceCategoryOption> nested = <DaGrievanceCategoryOption>[
    for (final Object? row in _list(data['categories']))
      if (_map(row) case final Map<String, Object?> category)
        if (_categoryLabel(category) case final String label)
          DaGrievanceCategoryOption(
            code: _text(category['code']) ?? '',
            label: label,
            preferred:
                category['is_default'] == true ||
                category['default'] == true ||
                category['default'] == 1 ||
                category['selected'] == true,
            subcategories: _typeNames(
              category['subcategories'] ??
                  category['grievance_types'] ??
                  category['types'] ??
                  category['options'] ??
                  category['children'],
            ),
          ),
  ];
  final List<DaGrievanceCategoryOption> categories = _serviceCategories(
    data,
    nested,
  );
  if (submitters.isEmpty && categories.isEmpty) {
    return null;
  }
  return DaGrievanceOptions(submitterTypes: submitters, categories: categories);
}

String? _categoryLabel(Map<String, Object?> category) {
  return _text(category['category_name']) ??
      _text(category['label']) ??
      _text(category['value']) ??
      _text(category['name']) ??
      _text(category['service_category']) ??
      _text(category['title']);
}

List<String> _typeNames(Object? rows) {
  final List<String> names = <String>[];
  for (final Object? item in _list(rows)) {
    final String? name = _optionName(item);
    if (name != null && !names.contains(name)) {
      names.add(name);
    }
  }
  return names;
}

/// Categories from `service_categories`, with types from the flat
/// `grievance_types` list. A type stays on the category named by
/// `service_category`, including the difference between `Land and tenure`
/// and `Land and Tenure`.
List<DaGrievanceCategoryOption> _serviceCategories(
  Map<String, Object?> data,
  List<DaGrievanceCategoryOption> nested,
) {
  final List<Object?> rows = _list(data['service_categories']);
  if (rows.isEmpty) {
    return nested;
  }
  final Map<String, List<String>> types = <String, List<String>>{};
  for (final Object? row in _list(data['grievance_types'])) {
    final Map<String, Object?>? type = _map(row);
    if (type == null) {
      continue;
    }
    final String? category = _text(type['service_category']);
    final String? name = _text(type['type_name']) ?? _optionName(type);
    if (category == null || name == null) {
      continue;
    }
    final List<String> names = types.putIfAbsent(category, () => <String>[]);
    if (!names.contains(name)) {
      names.add(name);
    }
  }
  final List<({int order, int index, DaGrievanceCategoryOption option})>
  ranked = <({int order, int index, DaGrievanceCategoryOption option})>[];
  for (var index = 0; index < rows.length; index++) {
    final Map<String, Object?>? category = _map(rows[index]);
    if (category == null) {
      continue;
    }
    final String? label = _categoryLabel(category);
    if (label == null) {
      continue;
    }
    ranked.add((
      order: category.containsKey('sort_order')
          ? _int(category['sort_order'])
          : index,
      index: index,
      option: DaGrievanceCategoryOption(
        code: _text(category['code']) ?? '',
        label: label,
        subcategories: types[label] ?? const <String>[],
      ),
    ));
  }
  ranked.sort((
    ({int order, int index, DaGrievanceCategoryOption option}) a,
    ({int order, int index, DaGrievanceCategoryOption option}) b,
  ) {
    final int byOrder = a.order.compareTo(b.order);
    if (byOrder != 0) {
      return byOrder;
    }
    return a.index.compareTo(b.index);
  });
  return <DaGrievanceCategoryOption>[
    for (final ({int order, int index, DaGrievanceCategoryOption option}) item
        in ranked)
      item.option,
  ];
}

String? _optionName(Object? item) {
  final String? text = _text(item);
  if (text != null) {
    return text;
  }
  final Map<String, Object?>? data = _map(item);
  if (data == null) {
    return null;
  }
  return _text(data['label']) ??
      _text(data['name']) ??
      _text(data['type_name']) ??
      _text(data['grievance_type_name']) ??
      _text(data['grievance_type']) ??
      _text(data['title']) ??
      _text(data['value']) ??
      _text(data['type']);
}

/// `areas` is a top-level list on the registry kebele route.
List<DaKebeleArea> grievanceAreasFromResponse(Map<String, Object?>? json) {
  final Object? rows = json?['areas'] ?? _map(json?['data'])?['areas'];
  return <DaKebeleArea>[
    for (final Object? row in _list(rows))
      if (_map(row) case final Map<String, Object?> area)
        if (_text(area['area_name']) ?? _text(area['code'])
            case final String name)
          DaKebeleArea(
            id: _text(area['area_id']) ?? '',
            name: _text(area['area_name']) ?? name,
            code: _text(area['code']) ?? '',
            aliases: <String>[
              for (final Object? value in area.values)
                if (_text(value) case final String text) text,
            ],
          ),
  ];
}

/// First `woreda-…` id anywhere in a profile body.
String? grievanceWoredaParent(Object? value) {
  if (value is String) {
    final String text = value.trim();
    if (text.startsWith('woreda-')) {
      return text;
    }
    return null;
  }
  if (value is Map) {
    for (final Object? child in value.values) {
      final String? found = grievanceWoredaParent(child);
      if (found != null) {
        return found;
      }
    }
  } else if (value is List) {
    for (final Object? child in value) {
      final String? found = grievanceWoredaParent(child);
      if (found != null) {
        return found;
      }
    }
  }
  return null;
}

DaKebeleArea? matchGrievanceKebele(List<DaKebeleArea> areas, String kebele) {
  final String needle = kebele.trim().toLowerCase();
  if (needle.isEmpty) {
    return null;
  }
  final String bare = needle.startsWith('kebele-')
      ? needle.substring('kebele-'.length)
      : needle;
  for (final DaKebeleArea area in areas) {
    final List<String> values = <String>[
      area.name,
      area.code,
      area.id,
      ...area.aliases,
    ];
    for (final String value in values) {
      final String text = value.trim().toLowerCase();
      if (text.isEmpty) {
        continue;
      }
      final String id = text.startsWith('kebele-')
          ? text.substring('kebele-'.length)
          : text;
      if (text == needle || id == bare || text == 'kebele-$bare') {
        return area;
      }
    }
  }
  return null;
}

/// Woreda parents to try for `/api/grievance-areas`.
///
/// A profile may store `woreda-ET030403` or the bare code `ET030403`. A kebele
/// code such as `ET030403101001` or `ET01010805` uses its first six digits.
List<String> grievanceAreaParents({
  Object? profile,
  Object? saved,
  String woreda = '',
  String kebeleCode = '',
}) {
  final List<String> parents = <String>[];
  void add(String? value) {
    final String? id = woredaAreaId(value ?? '');
    if (id == null || parents.contains(id)) {
      return;
    }
    parents.add(id);
  }

  add(grievanceWoredaParent(profile));
  add(grievanceWoredaParent(saved));
  add(woreda);
  add(kebeleCode);
  return parents;
}

/// `woreda-ET030403` from a woreda id, a 6-digit code, or a longer kebele code.
String? woredaAreaId(String value) {
  final String text = value.trim();
  if (text.startsWith('woreda-') && text.length > 'woreda-'.length) {
    return text;
  }
  if (RegExp(r'^ET\d{6}$').hasMatch(text)) {
    return 'woreda-$text';
  }
  if (RegExp(r'^ET\d{8,}$').hasMatch(text)) {
    return 'woreda-${text.substring(0, 8)}';
  }
  return null;
}

/// True when the raise call created a ticket.
///
/// A 2xx response counts, and so does a body that says success or includes
/// `ticket_id`, even when the HTTP status is not 2xx.
bool grievanceWasRaised(ApiResult result) {
  if (result.ok) {
    return true;
  }
  final Map<String, Object?>? json = result.json ?? jsonObject(result.body);
  if (json == null) {
    return false;
  }
  final Object? status = json['status'];
  if (status is String && status.trim().toLowerCase() == 'success') {
    return true;
  }
  final Map<String, Object?>? data = _map(json['data']);
  if (data == null) {
    return false;
  }
  final String? ticket =
      _text(data['ticket_id']) ?? _text(data['ticket_number']);
  if (ticket != null) {
    return true;
  }
  final String? message = _text(data['message'])?.toLowerCase();
  return message != null && message.contains('submitted');
}

/// Specific reason a raise call failed. A generic "Failed to submit" is
/// skipped when the body also carries a field error or exception.
String grievanceFailureText(ApiResult result) {
  final Map<String, Object?>? json = result.json ?? jsonObject(result.body);
  final List<String> parts = <String>[];
  void add(String? value) {
    final String text = (value ?? '').trim();
    if (text.isEmpty || parts.contains(text) || _genericFailure(text)) {
      return;
    }
    parts.add(text);
  }

  if (json != null) {
    add(_flattenFailure(json['details']));
    add(_flattenFailure(json['errors']));
    add(_flattenFailure(json['error']));
    add(_flattenFailure(json['exception']));
    add(_flattenFailure(json['exc']));
    add(_flattenFailure(json['_server_messages']));
    final Map<String, Object?>? data = _map(json['data']);
    add(_flattenFailure(data?['errors']));
    add(_flattenFailure(data?['error']));
    add(_flattenFailure(data?['exception']));
    add(_flattenFailure(data?['message']));
    add(_flattenFailure(json['message']));
  }
  if (parts.isEmpty) {
    add(_flattenFailure(result.message));
    add(_flattenFailure(result.body));
  }
  final String text = parts.join('\n');
  if (text.length <= 240) {
    return text;
  }
  return text.substring(0, 240).trim();
}

bool _genericFailure(String text) {
  final String lower = text.trim().toLowerCase();
  return lower == 'failed to submit' ||
      lower == 'success' ||
      lower == 'error' ||
      lower == 'validation failed' ||
      lower == 'validation_error' ||
      lower == 'value_error' ||
      lower == 'the request could not be completed.' ||
      lower == 'some details need correcting.';
}

String? _flattenFailure(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is String) {
    final String text = value.trim();
    if (text.startsWith('{') || text.startsWith('[')) {
      try {
        return _flattenFailure(jsonDecode(text));
      } on Object {
        return text;
      }
    }
    return text;
  }
  if (value is List) {
    final List<String> parts = <String>[
      for (final Object? item in value)
        if (_flattenFailure(item) case final String text) text,
    ].where((String text) => text.isNotEmpty).toList();
    if (parts.isEmpty) {
      return null;
    }
    return parts.join('\n');
  }
  if (value is Map) {
    final Map<String, Object?> map = <String, Object?>{
      for (final MapEntry<Object?, Object?> entry in value.entries)
        entry.key.toString(): entry.value,
    };
    final String? message = _flattenFailure(map['message']);
    if (message != null &&
        message.isNotEmpty &&
        !_genericFailure(message) &&
        map.length == 1) {
      return message;
    }
    final List<String> parts = <String>[];
    for (final MapEntry<String, Object?> entry in map.entries) {
      final String? text = _flattenFailure(entry.value);
      if (text == null || text.isEmpty || _genericFailure(text)) {
        continue;
      }
      parts.add(text);
    }
    if (parts.isEmpty) {
      return message;
    }
    return parts.join('\n');
  }
  return null;
}

/// Ticket id from a successful raise body, when the registry includes one.
String? grievanceRaisedTicketId(ApiResult result) {
  final Map<String, Object?>? json = result.json ?? jsonObject(result.body);
  final Map<String, Object?>? data = _map(json?['data']) ?? json;
  if (data == null) {
    return null;
  }
  return _text(data['ticket_id']) ??
      _text(data['ticket_number']) ??
      _text(data['name']);
}

/// Area code to submit. The grievance form sends the bare kebele code,
/// such as `ET01010805`, with no `kebele-` prefix.
String grievanceAdministrativeArea({
  required String areaId,
  required String code,
}) {
  final String raw = areaId.trim().isNotEmpty ? areaId.trim() : code.trim();
  if (raw.startsWith('kebele-')) {
    return raw.substring('kebele-'.length);
  }
  return raw;
}

/// First `kebele-…` id anywhere in a profile body.
String? grievanceKebeleAreaId(Object? value) {
  if (value is String) {
    final String text = value.trim();
    if (text.startsWith('kebele-')) {
      return text;
    }
    return null;
  }
  if (value is Map) {
    for (final Object? child in value.values) {
      final String? found = grievanceKebeleAreaId(child);
      if (found != null) {
        return found;
      }
    }
  } else if (value is List) {
    for (final Object? child in value) {
      final String? found = grievanceKebeleAreaId(child);
      if (found != null) {
        return found;
      }
    }
  }
  return null;
}

String agentPhoneFromMe(Map<String, Object?>? json) {
  return _firstKeyedText(json, const <String>{
        'phone',
        'mobile',
        'mobile_no',
        'phone_number',
        'contact_mobile',
        'cell_number',
        'primary_phone_number',
      }) ??
      '';
}

/// Kebele display name stored on a profile body. Area ids are skipped.
String agentKebeleName(Object? json) {
  return _firstKeyedText(json, const <String>{
        'kebele',
        'kebele_name',
        'kebeleName',
      }, skip: _areaId) ??
      '';
}

/// Kebele code such as `ET030403101001` when the profile carries one.
String agentKebeleCode(Object? json) {
  final RegExp code = RegExp(r'^ET\d{8,}$');
  String? walk(Object? value, String key) {
    final String? text = _text(value);
    if (text != null &&
        code.hasMatch(text) &&
        (key.contains('kebele') || key == 'code')) {
      return text;
    }
    if (value is Map) {
      for (final MapEntry<Object?, Object?> entry in value.entries) {
        final String? found = walk(entry.value, entry.key.toString());
        if (found != null) {
          return found;
        }
      }
    } else if (value is List) {
      for (final Object? item in value) {
        final String? found = walk(item, key);
        if (found != null) {
          return found;
        }
      }
    }
    return null;
  }

  return walk(json, '') ?? '';
}

Map<String, Object?>? jsonObject(String raw) {
  try {
    return _map(jsonDecode(raw));
  } on Object {
    return null;
  }
}

bool _areaId(String text) {
  return text.startsWith('woreda-') || text.startsWith('kebele-');
}

String? _firstKeyedText(
  Object? value,
  Set<String> keys, {
  bool Function(String text)? skip,
}) {
  if (value is Map) {
    for (final MapEntry<Object?, Object?> entry in value.entries) {
      final String key = entry.key.toString();
      if (keys.contains(key)) {
        final String? text = _text(entry.value) ?? _label(entry.value);
        if (text != null && (skip == null || !skip(text))) {
          return text;
        }
      }
      final String? found = _firstKeyedText(entry.value, keys, skip: skip);
      if (found != null) {
        return found;
      }
    }
  } else if (value is List) {
    for (final Object? item in value) {
      final String? found = _firstKeyedText(item, keys, skip: skip);
      if (found != null) {
        return found;
      }
    }
  }
  return null;
}

List<Object?> _list(Object? value) {
  if (value is List) {
    return value;
  }
  return const <Object?>[];
}

String _grievancePlace(Map<String, Object?> data) {
  final String? direct = _text(data['location']);
  if (direct != null) {
    return direct;
  }
  return <String>[
    _text(data['woreda']) ?? '',
    _text(data['region']) ?? '',
  ].where((String part) => part.isNotEmpty).join(', ');
}

class DaSurvey {
  const DaSurvey({
    required this.id,
    required this.name,
    required this.status,
    required this.type,
    required this.templateVersion,
    required this.languages,
    required this.windowOpen,
    required this.windowClose,
    required this.collected,
    required this.targetFarmers,
  });

  final String id;
  final String name;
  final String status;
  final String type;
  final String templateVersion;
  final List<String> languages;
  final String windowOpen;
  final String windowClose;
  final int collected;
  final int targetFarmers;
}

List<DaSurvey> surveysFromResponse(Map<String, Object?>? json) {
  return <DaSurvey>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> survey)
        if (_text(survey['name']) ?? _text(survey['id']) case final String name)
          DaSurvey(
            id: _text(survey['id']) ?? '',
            name: name,
            status: _text(survey['status']) ?? '',
            type: _text(survey['type']) ?? '',
            templateVersion: _text(survey['templateVersion']) ?? '',
            languages: <String>[
              for (final Object? item in _list(survey['languages']))
                if (_text(item) case final String language) language,
            ],
            windowOpen:
                _text(_map(survey['window'])?['open']) ??
                _text(survey['window_open']) ??
                '',
            windowClose:
                _text(_map(survey['window'])?['close']) ??
                _text(survey['window_close']) ??
                '',
            collected: _int(survey['collected']),
            targetFarmers: _int(survey['targetFarmers']),
          ),
  ];
}

class SurveyParameter {
  const SurveyParameter({
    required this.id,
    required this.order,
    required this.prompt,
    required this.type,
    required this.required,
    this.helper = '',
    this.prefill = '',
    this.options = const <String>[],
  });

  final String id;
  final int order;
  final String prompt;
  final String type;
  final bool required;
  final String helper;
  final String prefill;
  final List<String> options;

  bool get isAuto => type == 'auto';
  bool get isConsent => type == 'consent';
}

class SurveyForm {
  const SurveyForm({
    required this.id,
    required this.name,
    required this.status,
    required this.type,
    required this.templateVersion,
    required this.languages,
    required this.windowOpen,
    required this.windowClose,
    required this.collected,
    required this.targetFarmers,
    required this.estMinutes,
    required this.parameters,
  });

  final String id;
  final String name;
  final String status;
  final String type;
  final String templateVersion;
  final List<String> languages;
  final String windowOpen;
  final String windowClose;
  final int collected;
  final int targetFarmers;
  final int estMinutes;
  final List<SurveyParameter> parameters;

  SurveyParameter? get consent {
    for (final SurveyParameter parameter in parameters) {
      if (parameter.isConsent) {
        return parameter;
      }
    }
    return null;
  }

  List<SurveyParameter> get autos {
    return <SurveyParameter>[
      for (final SurveyParameter parameter in parameters)
        if (parameter.isAuto) parameter,
    ];
  }

  /// Numbered questions. Consent and auto-filled fields are separate.
  List<SurveyParameter> get asked {
    return <SurveyParameter>[
      for (final SurveyParameter parameter in parameters)
        if (!parameter.isAuto && !parameter.isConsent) parameter,
    ];
  }
}

SurveyForm? surveyFormFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final String name = _text(data['name']) ?? _text(data['id']) ?? '';
  if (name.isEmpty) {
    return null;
  }
  final List<SurveyParameter> parameters = <SurveyParameter>[
    for (final Object? row in _list(data['parameters']))
      if (_surveyParameter(row) case final SurveyParameter parameter) parameter,
  ]..sort((SurveyParameter a, SurveyParameter b) => a.order.compareTo(b.order));
  return SurveyForm(
    id: _text(data['id']) ?? '',
    name: name,
    status: _text(data['status']) ?? '',
    type: _text(data['type']) ?? '',
    templateVersion: _text(data['templateVersion']) ?? '',
    languages: <String>[
      for (final Object? item in _list(data['languages']))
        if (_text(item) case final String language) language,
    ],
    windowOpen:
        _text(_map(data['window'])?['open']) ??
        _text(data['window_open']) ??
        '',
    windowClose:
        _text(_map(data['window'])?['close']) ??
        _text(data['window_close']) ??
        '',
    collected: _int(data['collected']),
    targetFarmers: _int(data['targetFarmers']),
    estMinutes: _int(data['estMinutes']),
    parameters: parameters,
  );
}

SurveyParameter? _surveyParameter(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String? id = _text(data['id']);
  if (id == null) {
    return null;
  }
  return SurveyParameter(
    id: id,
    order: _int(data['order']),
    prompt: _text(data['prompt']) ?? '',
    type: (_text(data['type']) ?? '').toLowerCase(),
    required: data['required'] == true,
    helper: _text(data['helper']) ?? '',
    prefill: _text(data['prefill']) ?? '',
    options: <String>[
      for (final Object? item in _list(data['options']))
        if (_text(item) case final String option) option,
    ],
  );
}

class DaAssignment {
  const DaAssignment({
    required this.daId,
    required this.agent,
    required this.kebeleName,
    required this.kebele,
    required this.woreda,
    required this.effectiveDate,
    required this.assignedBy,
    required this.farmerCount,
    this.assignmentId = '',
  });

  final String daId;
  final String agent;
  final String kebeleName;
  final String kebele;
  final String woreda;
  final String effectiveDate;
  final String assignedBy;
  final int farmerCount;
  final String assignmentId;
}

DaAssignment? assignmentFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  if (_text(data['kebele_name']) == null &&
      _text(data['kebele']) == null &&
      _text(data['assignment_id']) == null) {
    return null;
  }
  return DaAssignment(
    daId: _text(data['da_id']) ?? '',
    agent: _text(data['agent']) ?? '',
    kebeleName: _text(data['kebele_name']) ?? _text(data['kebeleName']) ?? '',
    kebele:
        _text(data['kebele']) ??
        _text(data['kebele_code']) ??
        _text(data['kebeleCode']) ??
        '',
    woreda: _text(data['woreda']) ?? '',
    effectiveDate: _text(data['effective_date']) ?? '',
    assignedBy: _text(data['assigned_by']) ?? '',
    farmerCount: _farmerCount(data['farmers']),
    assignmentId: _text(data['assignment_id']) ?? '',
  );
}

int _farmerCount(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  if (value is List) {
    return value.length;
  }
  return 0;
}

/// `01 Nov 2026` for a date-only assignment field, without a timezone shift.
String assignmentDateLabel(String raw) {
  final Match? date = RegExp(r'^(\d{4})-(\d{2})-(\d{2})')
      .firstMatch(raw.trim());
  if (date == null) {
    return raw;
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
  final int month = int.parse(date.group(2)!);
  if (month < 1 || month > 12) {
    return raw;
  }
  return '${date.group(3)} ${months[month - 1]} ${date.group(1)}';
}

class DaTeamAgent {
  const DaTeamAgent({
    required this.daId,
    required this.fullName,
    required this.user,
    required this.phone,
    required this.kebele,
    required this.kebeleName,
    required this.woreda,
    required this.woredaName,
    required this.specialisation,
    this.region = '',
    this.regionName = '',
    this.zone = '',
    this.zoneName = '',
  });

  final String daId;
  final String fullName;
  final String user;
  final String phone;
  final String kebele;
  final String kebeleName;
  final String woreda;
  final String woredaName;
  final String specialisation;
  final String region;
  final String regionName;
  final String zone;
  final String zoneName;
}

class DaTeamDirectory {
  const DaTeamDirectory({
    required this.agents,
    required this.supervisorName,
    required this.supervisorUser,
  });

  final List<DaTeamAgent> agents;
  final String supervisorName;
  final String supervisorUser;
}

class DaTeamNode {
  const DaTeamNode({
    required this.daId,
    required this.fullName,
    required this.designation,
    required this.user,
    required this.kebele,
    required this.reports,
  });

  final String daId;
  final String fullName;
  final String designation;
  final String user;
  final String kebele;
  final List<DaTeamNode> reports;
}

class DaKebeleAssignment {
  const DaKebeleAssignment({
    required this.agent,
    required this.assignedBy,
    required this.assignmentId,
    required this.assignmentStatus,
    required this.daId,
    required this.effectiveDate,
    required this.farmerCount,
    required this.kebele,
    required this.status,
    required this.woreda,
  });

  final String agent;
  final String assignedBy;
  final String assignmentId;
  final String assignmentStatus;
  final String daId;
  final String effectiveDate;
  final int farmerCount;
  final String kebele;
  final String status;
  final String woreda;
}

class DaFarmerAssignment {
  const DaFarmerAssignment({
    required this.agent,
    required this.agentName,
    required this.assignedAt,
    required this.assignedBy,
    required this.daId,
    required this.farmerId,
    required this.farmerName,
    required this.id,
    required this.kebele,
  });

  final String agent;
  final String agentName;
  final String assignedAt;
  final String assignedBy;
  final String daId;
  final String farmerId;
  final String farmerName;
  final String id;
  final String kebele;
}

class DaFarmerAssignmentPage {
  const DaFarmerAssignmentPage({required this.items, required this.total});

  final List<DaFarmerAssignment> items;
  final int total;
}

DaTeamDirectory teamDirectoryFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  final Map<String, Object?>? supervisor =
      _map(data?['reports_to']) ?? _map(data?['root']);
  return DaTeamDirectory(
    agents: <DaTeamAgent>[
      for (final Object? row in _list(data?['agents']))
        if (_teamAgent(row) case final DaTeamAgent agent) agent,
    ],
    supervisorName: _text(supervisor?['full_name']) ?? '',
    supervisorUser:
        _text(supervisor?['user']) ?? _text(supervisor?['name']) ?? '',
  );
}

DaTeamAgent? _teamAgent(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String name = _text(data['full_name']) ?? '';
  final String id = _text(data['da_id']) ?? '';
  if (name.isEmpty && id.isEmpty) {
    return null;
  }
  return DaTeamAgent(
    daId: id,
    fullName: name,
    user: _text(data['user']) ?? '',
    phone: _text(data['phone']) ?? '',
    kebele: _text(data['kebele']) ?? '',
    kebeleName: _text(data['kebele_name']) ?? '',
    woreda: _text(data['woreda']) ?? '',
    woredaName: _text(data['woreda_name']) ?? '',
    specialisation: _text(data['specialisation']) ?? '',
    region: _text(data['region']) ?? '',
    regionName: _text(data['region_name']) ?? '',
    zone: _text(data['zone']) ?? '',
    zoneName: _text(data['zone_name']) ?? '',
  );
}

DaTeamNode? teamTreeFromResponse(Map<String, Object?>? json) {
  return _teamNode(_map(json?['data'])?['tree']);
}

DaTeamNode? _teamNode(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  return DaTeamNode(
    daId: _text(data['da_id']) ?? '',
    fullName: _text(data['full_name']) ?? '',
    designation: _text(data['designation']) ?? '',
    user: _text(data['user']) ?? _text(data['name']) ?? '',
    kebele: _text(data['kebele']) ?? '',
    reports: <DaTeamNode>[
      for (final Object? child in _list(data['reports']))
        if (_teamNode(child) case final DaTeamNode node) node,
    ],
  );
}

List<DaKebeleAssignment> kebeleAssignmentsFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['assignments'] ?? _map(data)?['items'];
  if (rows is! List) {
    return const <DaKebeleAssignment>[];
  }
  return <DaKebeleAssignment>[
    for (final Object? row in rows)
      if (_kebeleAssignment(row) case final DaKebeleAssignment item) item,
  ];
}

DaKebeleAssignment? _kebeleAssignment(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String id = _text(data['assignment_id']) ?? '';
  final String agent = _text(data['agent']) ?? '';
  if (id.isEmpty && agent.isEmpty) {
    return null;
  }
  return DaKebeleAssignment(
    agent: agent,
    assignedBy: _text(data['assigned_by']) ?? '',
    assignmentId: id,
    assignmentStatus: _text(data['assignment_status']) ?? '',
    daId: _text(data['da_id']) ?? '',
    effectiveDate: _text(data['effective_date']) ?? '',
    farmerCount: _farmerCount(data['farmers']),
    kebele: _text(data['kebele']) ?? '',
    status: _text(data['status']) ?? '',
    woreda: _text(data['woreda']) ?? '',
  );
}

DaFarmerAssignmentPage farmerAssignmentsFromResponse(
  Map<String, Object?>? json,
) {
  final Map<String, Object?>? data = _map(json?['data']);
  final List<DaFarmerAssignment> items = <DaFarmerAssignment>[
    for (final Object? row in _list(data?['assignments']))
      if (_farmerAssignment(row) case final DaFarmerAssignment item) item,
  ];
  return DaFarmerAssignmentPage(
    items: items,
    total: _int(data?['total']) == 0 ? items.length : _int(data?['total']),
  );
}

DaFarmerAssignment? _farmerAssignment(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String farmer = _text(data['farmer_name']) ?? '';
  final String id = _text(data['id']) ?? '';
  if (farmer.isEmpty && id.isEmpty) {
    return null;
  }
  return DaFarmerAssignment(
    agent: _text(data['agent']) ?? '',
    agentName: _text(data['agent_name']) ?? '',
    assignedAt: _text(data['assigned_at']) ?? '',
    assignedBy: _text(data['assigned_by']) ?? '',
    daId: _text(data['da_id']) ?? '',
    farmerId: _text(data['farmer_id']) ?? '',
    farmerName: farmer,
    id: id,
    kebele: _text(data['kebele']) ?? '',
  );
}

class MasterArea {
  const MasterArea({
    required this.code,
    required this.level,
    required this.nameEn,
    required this.nameAm,
    required this.parentArea,
  });

  final String code;
  final String level;
  final String nameEn;
  final String nameAm;
  final String parentArea;
}

/// National codes posted when a farmer is added to a model-farmer segment.
class ModelFarmerPlace {
  const ModelFarmerPlace({
    required this.region,
    required this.zone,
    required this.woreda,
    required this.kebele,
  });

  final String region;
  final String zone;
  final String woreda;
  final String kebele;
}

/// Picks the linked kebele and woreda from the two area searches.
///
/// When a name exists in both the national list and another list, the
/// national `ET` code is used. Zone is the woreda parent. Region is that
/// zone code without its last two digits (`ET0101` becomes `ET01`).
ModelFarmerPlace? modelFarmerPlace({
  required List<MasterArea> kebeles,
  required List<MasterArea> woredas,
  required String kebeleName,
  required String woredaName,
}) {
  final List<MasterArea> kebeleMatches = _namedAreas(kebeles, kebeleName);
  final List<MasterArea> woredaMatches = _namedAreas(woredas, woredaName);
  MasterArea? kebele;
  MasterArea? woreda;
  for (final MasterArea child in _nationalFirst(kebeleMatches)) {
    for (final MasterArea parent in _nationalFirst(woredaMatches)) {
      if (child.code.isNotEmpty && child.parentArea == parent.code) {
        kebele = child;
        woreda = parent;
        break;
      }
    }
    if (kebele != null) {
      break;
    }
  }
  if (kebele == null || woreda == null || woreda.code.isEmpty) {
    return null;
  }
  final String zone = woreda.parentArea;
  final String region = _regionCodeForZone(zone);
  if (zone.isEmpty || region.isEmpty) {
    return null;
  }
  return ModelFarmerPlace(
    region: region,
    zone: zone,
    woreda: woreda.code,
    kebele: kebele.code,
  );
}

List<MasterArea> _namedAreas(List<MasterArea> areas, String name) {
  final String key = name.trim().toLowerCase();
  if (key.isEmpty) {
    return areas;
  }
  return <MasterArea>[
    for (final MasterArea area in areas)
      if (area.nameEn.trim().toLowerCase() == key ||
          area.nameAm.trim().toLowerCase() == key)
        area,
  ];
}

List<MasterArea> _nationalFirst(List<MasterArea> areas) {
  return <MasterArea>[
    for (final MasterArea area in areas)
      if (area.code.startsWith('ET')) area,
    for (final MasterArea area in areas)
      if (!area.code.startsWith('ET')) area,
  ];
}

/// Zone `ET0101` drops its last two digits to region `ET01`.
String _regionCodeForZone(String zone) {
  if (RegExp(r'^ET\d{4,}$').hasMatch(zone)) {
    return zone.substring(0, zone.length - 2);
  }
  return '';
}

class RegistryNotice {
  const RegistryNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.read,
    required this.at,
  });

  final String id;
  final String title;
  final String body;
  final String kind;
  final bool read;
  final String at;
}

/// Every notification row in `data`, including broadcasts and approvals.
List<RegistryNotice> registryNoticesFromResponse(Map<String, Object?>? json) {
  return <RegistryNotice>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> item)
        if (_registryNotice(item) case final RegistryNotice notice) notice,
  ];
}

/// Home service id for a notification kind, when that kind belongs on a tile.
String? serviceIdForNoticeKind(String kind) {
  final String value = kind.trim().toLowerCase().replaceAll('_', ' ');
  return switch (value) {
    'broadcast' => 'broadcast',
    'survey' => 'survey',
    'grievance' || 'grievances' => 'grievances',
    'knowledge' => 'knowledge',
    'team' || 'teams' => 'teams',
    'farmer' || 'farmers' || 'my farmers' => 'farmers',
    'beneficiary' ||
    'beneficiaries' ||
    'model farmer' ||
    'model farmers' => 'beneficiaries',
    _ => null,
  };
}

/// Unread notices grouped by home service. Read notices and other kinds
/// are left out, so a service with none stays off the badge.
Map<String, int> unreadServiceCounts(List<RegistryNotice> notices) {
  final Map<String, int> counts = <String, int>{};
  for (final RegistryNotice notice in notices) {
    if (notice.read) {
      continue;
    }
    final String? service = serviceIdForNoticeKind(notice.kind);
    if (service == null) {
      continue;
    }
    counts[service] = (counts[service] ?? 0) + 1;
  }
  return counts;
}

/// Broadcast rows from `data`. Other kinds, such as approvals, are left out.
List<RegistryNotice> broadcastNoticesFromResponse(Map<String, Object?>? json) {
  return <RegistryNotice>[
    for (final RegistryNotice notice in registryNoticesFromResponse(json))
      if (notice.kind.toLowerCase() == 'broadcast') notice,
  ];
}

RegistryNotice? _registryNotice(Map<String, Object?> item) {
  final String id = _text(item['id']) ?? '';
  final String title = _text(item['title']) ?? '';
  if (id.isEmpty || title.isEmpty) {
    return null;
  }
  return RegistryNotice(
    id: id,
    title: title,
    body: _text(item['body']) ?? '',
    kind: _text(item['kind']) ?? '',
    read: item['read'] == true,
    at: _text(item['at']) ?? '',
  );
}

class AssignedKebele {
  const AssignedKebele({this.code = '', this.name = ''});

  final String code;
  final String name;
}

bool _isGeoCode(String value) {
  return RegExp(r'^ET\d+$').hasMatch(value.trim());
}

String _geoCode(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (RegExp(r'^ET\d{6,}$').hasMatch(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

String _geoWoreda(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (RegExp(r'^ET\d{6}$').hasMatch(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

String _geoName(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty && !_isGeoCode(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

class MasterValue {
  const MasterValue({
    required this.id,
    required this.code,
    required this.name,
    required this.parent,
    required this.fieldName,
  });

  final String id;
  final String code;
  final String name;
  final String parent;
  final String fieldName;
}

MasterValue? _masterMatch(List<MasterValue> rows, String name) {
  final String key = name.trim().toLowerCase();
  if (key.isEmpty) {
    return null;
  }
  final List<MasterValue> matches = <MasterValue>[
    for (final MasterValue row in rows)
      if (row.name.trim().toLowerCase() == key ||
          row.code.trim().toLowerCase() == key)
        row,
  ];
  for (final MasterValue row in matches) {
    if (row.code.startsWith('ET')) {
      return row;
    }
  }
  if (matches.isEmpty) {
    return null;
  }
  return matches.first;
}

String _masterCode(MasterValue? value) {
  if (value == null) {
    return '';
  }
  if (value.code.isNotEmpty) {
    return value.code;
  }
  return value.id;
}

List<MasterValue> masterDataFromResponse(Map<String, Object?>? json) {
  return <MasterValue>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> item)
        if (_text(item['name']) ?? _text(item['code']) ?? _text(item['id'])
            case final String name)
          MasterValue(
            id: _text(item['id']) ?? '',
            code: _text(item['code']) ?? '',
            name: name,
            parent: _text(item['parent']) ?? '',
            fieldName: _text(item['field_name']) ?? '',
          ),
  ];
}

List<MasterArea> masterAreasFromResponse(Map<String, Object?>? json) {
  return <MasterArea>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> area)
        if (_text(area['name_en']) ??
                _text(area['name_am']) ??
                _text(area['code'])
            case final String name)
          MasterArea(
            code: _text(area['code']) ?? '',
            level: _text(area['level']) ?? '',
            nameEn: _text(area['name_en']) ?? name,
            nameAm: _text(area['name_am']) ?? '',
            parentArea: _text(area['parent_area']) ?? '',
          ),
  ];
}

class DaExpert {
  const DaExpert({
    required this.daId,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.specialisation,
    required this.activeStatus,
    required this.region,
    required this.zone,
    required this.woreda,
    required this.kebele,
    required this.language,
    this.unit = '',
    this.updatedAt = '',
    this.availability = '',
  });

  final String daId;
  final String fullName;
  final String email;
  final String phone;
  final String specialisation;
  final String activeStatus;
  final String region;
  final String zone;
  final String woreda;
  final String kebele;
  final String language;
  final String unit;
  final String updatedAt;
  final String availability;
}

List<DaExpert> advisorsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['advisors'] ??
            _map(data)?['items'] ??
            _map(data)?['records'];
  if (rows is! List) {
    return const <DaExpert>[];
  }
  return <DaExpert>[
    for (final Object? row in rows)
      if (_advisorFrom(row) case final DaExpert advisor) advisor,
  ];
}

/// One advisor from `GET /advisors/{id}`, where `data` is the record.
DaExpert? advisorFromResponse(Map<String, Object?>? json) {
  return _advisorFrom(json?['data']);
}

DaExpert? _advisorFrom(Object? row) {
  if (_map(row) case final Map<String, Object?> advisor) {
    final String? name =
        _text(advisor['full_name']) ??
        _text(advisor['name']) ??
        _text(advisor['advisor_id']) ??
        _text(advisor['da_id']);
    if (name == null) {
      return null;
    }
    return DaExpert(
      daId:
          _text(advisor['advisor_id']) ??
          _text(advisor['da_id']) ??
          _text(advisor['id']) ??
          '',
      fullName: name,
      email: _text(advisor['email']) ?? '',
      phone: _text(advisor['phone']) ?? '',
      specialisation:
          _text(advisor['expertise']) ??
          _text(advisor['specialisation']) ??
          _text(advisor['specialization']) ??
          '',
      activeStatus:
          _text(advisor['active_status']) ?? _text(advisor['status']) ?? '',
      region: _text(advisor['region']) ?? '',
      zone: _text(advisor['zone']) ?? '',
      woreda: _text(advisor['woreda']) ?? '',
      kebele: _text(advisor['kebele']) ?? '',
      language: _text(advisor['language']) ?? '',
      unit: _text(advisor['unit']) ?? '',
      updatedAt: _text(advisor['updated_at']) ?? '',
      availability: _text(advisor['availability']) ?? '',
    );
  }
  return null;
}

List<DaExpert> expertsFromResponse(Map<String, Object?>? json) {
  final Object? rows = json?['data'];
  if (rows is! List) {
    return const <DaExpert>[];
  }
  return <DaExpert>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> expert)
        if (_text(expert['full_name']) ?? _text(expert['da_id'])
            case final String name)
          DaExpert(
            daId: _text(expert['da_id']) ?? '',
            fullName: name,
            email: _text(expert['email']) ?? '',
            phone: _text(expert['phone']) ?? '',
            specialisation: _text(expert['specialisation']) ?? '',
            activeStatus: _text(expert['active_status']) ?? '',
            region: _text(expert['region']) ?? '',
            zone: _text(expert['zone']) ?? '',
            woreda: _text(expert['woreda']) ?? '',
            kebele: _text(expert['kebele']) ?? '',
            language: _text(expert['language']) ?? '',
          ),
  ];
}

class BeneficiarySegment {
  const BeneficiarySegment({
    required this.name,
    required this.title,
    required this.shortDesc,
    required this.longDesc,
    required this.farmerCount,
    this.eligibility = '',
  });

  final String name;
  final String title;
  final String shortDesc;
  final String longDesc;
  final int farmerCount;
  final String eligibility;

  BeneficiarySegment copyWith({int? farmerCount}) {
    return BeneficiarySegment(
      name: name,
      title: title,
      shortDesc: shortDesc,
      longDesc: longDesc,
      farmerCount: farmerCount ?? this.farmerCount,
      eligibility: eligibility,
    );
  }
}

List<BeneficiarySegment> beneficiarySegmentsFromResponse(
  Map<String, Object?>? json,
) {
  return <BeneficiarySegment>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> item)
        if (_segment(item) case final BeneficiarySegment segment) segment,
  ];
}

BeneficiarySegment? _segment(Map<String, Object?> item) {
  final String name = _text(item['name']) ?? '';
  final String title = _text(item['title']) ?? name;
  if (title.isEmpty) {
    return null;
  }
  return BeneficiarySegment(
    name: name,
    title: title,
    shortDesc: _text(item['short_desc']) ?? '',
    longDesc: _text(item['long_desc']) ?? '',
    farmerCount: _int(item['farmer_beneficiary_count']),
    eligibility: _text(item['eligibility_criteria']) ?? '',
  );
}

class FarmerBeneficiary {
  const FarmerBeneficiary({
    required this.farmerId,
    required this.name,
    required this.region,
    required this.zone,
    required this.woreda,
    required this.kebele,
    required this.segment,
    this.user = '',
    this.created = '',
  });

  final String farmerId;
  final String name;
  final String region;
  final String zone;
  final String woreda;
  final String kebele;
  final String segment;
  final String user;
  final String created;

  RegistryFarmer toFarmer() {
    return RegistryFarmer(
      farmerId: farmerId,
      name: name.isEmpty ? farmerId : name,
      regId: farmerId,
      kebele: kebele,
      woreda: woreda,
      region: region,
      zone: zone,
      phone: '',
    );
  }
}

List<FarmerBeneficiary> farmerBeneficiariesFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['beneficiaries'] ??
            _map(data)?['farmer_beneficiaries'] ??
            _map(data)?['items'] ??
            _map(data)?['records'];
  if (rows is! List) {
    return const <FarmerBeneficiary>[];
  }
  return <FarmerBeneficiary>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> item)
        if (_text(item['farmer_id']) ?? _text(item['reg_id'])
            case final String farmerId)
          FarmerBeneficiary(
            farmerId: farmerId,
            name: _text(item['farmer_name']) ?? _text(item['name']) ?? farmerId,
            region: _text(item['region']) ?? '',
            zone: _text(item['zone']) ?? '',
            woreda: _text(item['woreda']) ?? '',
            kebele: _text(item['kebele']) ?? '',
            segment:
                _text(item['beneficiary_segment']) ??
                _text(item['segment']) ??
                '',
            user: _text(item['user']) ?? '',
            created: _text(item['creation']) ?? _text(item['modified']) ?? '',
          ),
  ];
}

int farmersTotalFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data != null && data.containsKey('total')) {
    return _int(data['total']);
  }
  final int items = _int(_map(json?['meta'])?['number_of_items']);
  if (items > 0) {
    return items;
  }
  return farmersFromResponse(json).length;
}

/// Pages reported by the farmers list. Missing metadata means one page.
int farmersPageCountFromResponse(Map<String, Object?>? json) {
  final int pages = _int(_map(json?['meta'])?['number_of_pages']);
  if (pages > 0) {
    return pages;
  }
  return 1;
}

List<RegistryFarmer> farmersFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is List ? data : _map(data)?['farmers'];
  if (rows is! List) {
    return const <RegistryFarmer>[];
  }
  return <RegistryFarmer>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> farmer)
        if (_registryFarmer(farmer) case final RegistryFarmer parsed) parsed,
  ];
}

RegistryFarmer? _registryFarmer(Map<String, Object?> farmer) {
  final String? name = _farmerListName(farmer);
  if (name == null) {
    return null;
  }
  return RegistryFarmer(
    farmerId:
        _text(farmer['internal_record_id']) ?? _text(farmer['farmer_id']) ?? '',
    name: name,
    regId:
        _text(farmer['functional_record_id']) ?? _text(farmer['reg_id']) ?? '',
    kebele: _text(farmer['kebele_name']) ?? _text(farmer['kebele']) ?? '',
    woreda: _text(farmer['woreda_name']) ?? _text(farmer['woreda']) ?? '',
    region: _text(farmer['region_name']) ?? _text(farmer['region']) ?? '',
    zone: _text(farmer['zone_name']) ?? _text(farmer['zone']) ?? '',
    phone:
        _text(farmer['primary_phone_number']) ?? _text(farmer['phone']) ?? '',
    landHectares: _double(
      farmer['total_land_area'] ?? farmer['total_land_hectares'],
    ),
    plotCount: _int(farmer['total_plots']),
    registeredAt:
        _text(farmer['last_approved_at']) ??
        _text(farmer['registered_at']) ??
        _text(farmer['created_at']) ??
        '',
  );
}

String? _farmerListName(Map<String, Object?> farmer) {
  final String? record = _text(farmer['record_name']);
  if (record != null) {
    return record;
  }
  final String? named = _text(farmer['farmer_name']);
  if (named != null) {
    return named;
  }
  final String joined = <String>[
    _text(farmer['first_name']) ?? '',
    _text(farmer['middle_name']) ?? '',
    _text(farmer['last_name']) ?? '',
  ].where((String part) => part.isNotEmpty).join(' ');
  if (joined.isNotEmpty) {
    return joined;
  }
  return _text(farmer['reg_id']) ?? _text(farmer['functional_record_id']);
}

class DaCreditApplication {
  const DaCreditApplication({
    required this.applicationId,
    required this.leadId,
    required this.farmerId,
    required this.status,
    required this.stage,
    required this.loanAmount,
    required this.bank,
    required this.product,
    required this.firstName,
    required this.lastName,
  });

  final String applicationId;
  final String leadId;
  final String farmerId;
  final String status;
  final String stage;
  final double loanAmount;
  final String bank;
  final String product;
  final String firstName;
  final String lastName;

  String get applicant {
    return <String>[
      firstName,
      lastName,
    ].where((String part) => part.isNotEmpty).join(' ');
  }
}

class DaCreditApplicationPage {
  const DaCreditApplicationPage({required this.items, required this.hasNext});

  final List<DaCreditApplication> items;
  final bool hasNext;
}

class DaCreditProfile {
  const DaCreditProfile({
    required this.applicationId,
    required this.farmerId,
    required this.status,
    required this.stageId,
    required this.loanAmount,
    required this.firstName,
    required this.lastName,
    required this.woreda,
    required this.kebele,
    required this.farmerData,
    required this.supportingDocuments,
  });

  final String applicationId;
  final String farmerId;
  final String status;
  final String stageId;
  final double loanAmount;
  final String firstName;
  final String lastName;
  final String woreda;
  final String kebele;
  final Map<String, String> farmerData;
  final List<String> supportingDocuments;

  String get applicant {
    return <String>[
      firstName,
      lastName,
    ].where((String part) => part.isNotEmpty).join(' ');
  }
}

class DaLeadCredit {
  const DaLeadCredit({
    required this.id,
    required this.loanAmount,
    required this.loanType,
    required this.purpose,
    required this.createdBy,
    required this.createdAt,
  });

  final String id;
  final double loanAmount;
  final String loanType;
  final String purpose;
  final String createdBy;
  final String createdAt;
}

/// `78000` becomes `ETB 78,000`.
String creditAmountLabel(num amount) {
  if (amount == 0) {
    return '';
  }
  final bool whole = amount == amount.roundToDouble();
  final String digits = whole
      ? amount.round().toString()
      : amount.toStringAsFixed(2);
  final List<String> parts = digits.split('.');
  final String grouped = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  final String value = parts.length == 2 ? '$grouped.${parts[1]}' : grouped;
  return 'ETB $value';
}

/// `2026-10-31 04:41:00` and an author become `31 Oct 2026, 04:41 · author`.
String creditWhenLabel(String raw, String author) {
  String when = raw.trim();
  final DateTime? parsed = DateTime.tryParse(when.replaceFirst(' ', 'T'));
  if (parsed != null) {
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
    final String minute = parsed.minute.toString().padLeft(2, '0');
    final String hour = parsed.hour.toString().padLeft(2, '0');
    when =
        '${parsed.day} ${months[parsed.month - 1]} ${parsed.year}, $hour:$minute';
  }
  if (author.isEmpty) {
    return when;
  }
  if (when.isEmpty) {
    return author;
  }
  return '$when · $author';
}

DaCreditApplicationPage creditApplicationsFromResponse(Object? json) {
  final Map<String, Object?>? root = _map(json);
  final Object? outer = root?['data'];
  final Map<String, Object?>? envelope = outer is List ? null : _map(outer);
  final Object? rows = outer is List ? outer : envelope?['data'];
  final bool hasNext = _map(envelope?['pagination'])?['has_next'] == true;
  if (rows is! List) {
    return DaCreditApplicationPage(
      items: const <DaCreditApplication>[],
      hasNext: hasNext,
    );
  }
  return DaCreditApplicationPage(
    items: <DaCreditApplication>[
      for (final Object? row in rows)
        if (_creditApplication(row) case final DaCreditApplication item) item,
    ],
    hasNext: hasNext,
  );
}

DaCreditApplication? _creditApplication(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String id = _text(data['application_id']) ?? '';
  if (id.isEmpty) {
    return null;
  }
  return DaCreditApplication(
    applicationId: id,
    leadId: _text(data['lead_id']) ?? '',
    farmerId: _text(data['farmer_id']) ?? '',
    status: _text(data['status']) ?? '',
    stage: _text(data['stage_label']) ?? '',
    loanAmount: _double(data['loan_amount']),
    bank: _text(data['bank']) ?? '',
    product: _text(data['loan_product_name']) ?? '',
    firstName: _text(data['first_name']) ?? '',
    lastName: _text(data['last_name']) ?? '',
  );
}

DaCreditProfile? creditProfileFromResponse(Object? json) {
  final Map<String, Object?>? data = _creditObject(json);
  if (data == null) {
    return null;
  }
  final String id = _text(data['application_id']) ?? '';
  if (id.isEmpty) {
    return null;
  }
  return DaCreditProfile(
    applicationId: id,
    farmerId: _text(data['farmer_id']) ?? '',
    status: _text(data['status']) ?? '',
    stageId: _text(data['stage_id']) ?? '',
    loanAmount: _double(data['loan_amount']),
    firstName: _text(data['first_name']) ?? '',
    lastName: _text(data['last_name']) ?? '',
    woreda: _text(data['woreda']) ?? '',
    kebele: _text(data['kebele']) ?? '',
    farmerData: _creditFields(data['farmer_data']),
    supportingDocuments: _creditDocuments(data['supporting_documents']),
  );
}

List<DaLeadCredit> leadCreditsFromResponse(Object? json) {
  final Object? rows = _creditRows(json);
  if (rows is! List) {
    return const <DaLeadCredit>[];
  }
  return <DaLeadCredit>[
    for (final Object? row in rows)
      if (_leadCredit(row) case final DaLeadCredit item) item,
  ];
}

DaLeadCredit? _leadCredit(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String id = _text(data['name']) ?? '';
  if (id.isEmpty) {
    return null;
  }
  return DaLeadCredit(
    id: id,
    loanAmount: _double(data['loan_amount']),
    loanType: _text(data['loan_type']) ?? '',
    purpose: _text(data['purpose_message']) ?? '',
    createdBy: _text(data['created_by']) ?? '',
    createdAt: _text(data['creation']) ?? '',
  );
}

Map<String, Object?>? _creditObject(Object? json) {
  final Map<String, Object?>? root = _map(json);
  final Object? outer = root?['data'];
  if (outer is List) {
    return null;
  }
  final Map<String, Object?>? envelope = _map(outer);
  final Object? inner = envelope?['data'];
  if (inner is List) {
    return null;
  }
  return _map(inner) ?? envelope;
}

Object? _creditRows(Object? json) {
  final Map<String, Object?>? root = _map(json);
  final Object? outer = root?['data'];
  if (outer is List) {
    return outer;
  }
  return _map(outer)?['data'];
}

Map<String, String> _creditFields(Object? value) {
  final Map<String, Object?>? data = _map(value);
  if (data == null) {
    return const <String, String>{};
  }
  return <String, String>{
    for (final MapEntry<String, Object?> entry in data.entries)
      if (_text(entry.value) != null || entry.value is num)
        entry.key: entry.value is num ? '${entry.value}' : _text(entry.value)!,
  };
}

List<String> _creditDocuments(Object? value) {
  if (value is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? item in value)
      if (_creditDocumentName(item) case final String name) name,
  ];
}

String? _creditDocumentName(Object? item) {
  final String? text = _text(item);
  if (text != null) {
    return text;
  }
  final Map<String, Object?>? data = _map(item);
  if (data == null) {
    return null;
  }
  return _text(data['file_name']) ??
      _text(data['name']) ??
      _text(data['document_label']);
}

FarmerRegistryProfile? farmerProfileFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final String name = _text(data['name']) ?? '';
  final String regId = _text(data['reg_id']) ?? '';
  final String farmerId = _text(data['farmer_id']) ?? '';
  if (name.isEmpty && regId.isEmpty && farmerId.isEmpty) {
    return null;
  }
  return FarmerRegistryProfile(
    farmerId: farmerId,
    name: name,
    regId: regId,
    phone: _text(data['phone']) ?? '',
    email: _text(data['email']) ?? '',
    kebele: _text(data['kebele']) ?? '',
    woreda: _text(data['woreda']) ?? '',
    region: _text(data['region']) ?? '',
    totalLandArea: _double(data['total_land_area']),
    lastVisitDate: _text(data['last_visit_date']) ?? '',
    verificationState: _text(data['verification_state']) ?? '',
  );
}

List<FarmerPlot> farmerPlotsFromResponse(Map<String, Object?>? json) {
  final Object? rows = _map(json?['data'])?['plots'];
  if (rows is! List) {
    return const <FarmerPlot>[];
  }
  return <FarmerPlot>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> plot)
        FarmerPlot(
          plot:
              _text(plot['plot']) ??
              _text(plot['name']) ??
              _text(plot['plot_id']) ??
              '',
          landUse:
              _text(plot['land_use']) ??
              _text(plot['landUse']) ??
              _text(plot['current_land_use']) ??
              '',
          area: _plotArea(plot),
          soil:
              _text(plot['soil_fertility']) ??
              _text(plot['soilFertility']) ??
              '',
          kebele: _text(plot['kebele']) ?? _text(plot['land_kebele']) ?? '',
          ownership:
              _text(plot['ownership']) ??
              _text(plot['land_ownership']) ??
              _text(plot['land_ownership_type']) ??
              '',
        ),
  ];
}

FarmerVisitPage farmerVisitsFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  final Object? rows = data?['visits'];
  final List<FarmerVisitRecord> visits = <FarmerVisitRecord>[
    if (rows is List)
      for (final Object? row in rows)
        if (_map(row) case final Map<String, Object?> visit)
          FarmerVisitRecord(
            visitType: _text(visit['visit_type']) ?? '',
            status: _text(visit['physical_status']) ?? '',
            outcome: _text(visit['outcome']) ?? '',
            scheduledAt: _text(visit['scheduled_at']) ?? '',
          ),
  ];
  final int total = data != null && data.containsKey('total')
      ? _int(data['total'])
      : visits.length;
  return FarmerVisitPage(total: total, visits: visits);
}

int farmerPendingUpdatesFromResponse(Map<String, Object?>? json) {
  return _int(_map(json?['data'])?['total_pending']);
}

String farmerPhotoUrlFromResponse(Map<String, Object?>? json) {
  return _text(_map(json?['data'])?['photo_url']) ?? '';
}

DaOwnProfile? daOwnProfileFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? profile = _map(_map(json?['data'])?['profile']);
  if (profile == null) {
    return null;
  }
  final String fullName = _text(profile['full_name']) ?? '';
  final String firstName = _text(profile['first_name']) ?? '';
  if (fullName.isEmpty &&
      firstName.isEmpty &&
      _text(profile['da_id']) == null) {
    return null;
  }
  final String listed = _text(profile['mobile']) ?? '';
  final String walked = agentPhoneFromMe(profile);
  final String mobile = listed.isNotEmpty
      ? listed
      : walked.isNotEmpty
      ? walked
      : agentPhoneFromMe(json);
  return DaOwnProfile(
    activeStatus: _text(profile['active_status']) ?? '',
    salutation: _text(profile['salutation']) ?? '',
    firstName: firstName,
    fatherName: _text(profile['father_name']) ?? '',
    fullName: fullName,
    faydaId: _text(profile['fayda_id']) ?? '',
    gender: _text(profile['gender']) ?? '',
    maritalStatus: _text(profile['marital_status']) ?? '',
    birthMonthName: _text(profile['birth_month_name']) ?? '',
    birthYearEc: _int(profile['birth_year_ec']),
    mobile: mobile,
    email: _text(profile['email']) ?? '',
    educationTier: _text(profile['education_tier']) ?? '',
    position: _text(profile['position']) ?? '',
    specialisation: _text(profile['specialisation']) ?? '',
    country: _text(profile['country']) ?? '',
    regionName: _text(profile['region_name']) ?? '',
    zoneName: _text(profile['zone_name']) ?? '',
    woredaName: _text(profile['woreda_name']) ?? '',
    kebeleName: _text(profile['kebele_name']) ?? '',
    kebele: _text(profile['kebele']) ?? '',
    daId: _text(profile['da_id']) ?? '',
    joinedAt: _text(profile['joined_at']) ?? '',
    changes: daChangeRequestsFromResponse(json),
    photoUrl: _text(profile['photo']) ?? '',
    family: _familyMembers(profile),
    qualifications: _qualifications(profile['qualifications']),
  );
}

class DaFamilyMember {
  const DaFamilyMember({
    required this.id,
    required this.name,
    required this.relationship,
    required this.dateOfBirth,
  });

  final String id;
  final String name;
  final String relationship;
  final String dateOfBirth;
}

class DaProfileCertificate {
  const DaProfileCertificate({required this.documentId, required this.name});

  final String documentId;
  final String name;
}

class DaQualification {
  const DaQualification({
    required this.id,
    required this.educationLevel,
    required this.passoutYear,
    required this.isMain,
    required this.certificates,
  });

  final String id;
  final String educationLevel;
  final int passoutYear;
  final bool isMain;
  final List<DaProfileCertificate> certificates;
}

/// Reason sent with every profile addition from My profile.
const String profileChangeReason = 'Updated from My profile';

/// `Sister` and `REL_SISTER` both become `REL_SISTER`.
String profileRelationshipCode(String label) {
  final String trimmed = label.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  final String code = trimmed
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  if (code.startsWith('REL_')) {
    return code;
  }
  return 'REL_$code';
}

/// `Certificate` becomes `CERTIFICATE`.
String profileEducationCode(String label) {
  final String code = label
      .trim()
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
  return switch (code) {
    'CERT' || 'CERTIFICATE' => 'CERTIFICATE',
    'DIPLOMA' => 'DIPLOMA',
    'DEGREE' || 'BACHELOR' || 'BACHELORS' => 'DEGREE',
    'EDUCATION' || 'EDUCATION_LEVEL' => 'EDUCATION',
    _ => code,
  };
}

/// Year from an issue date such as `2014-06-01`.
int? profilePassoutYear(String issuedOn) {
  final DateTime? day = DateTime.tryParse(issuedOn.trim());
  if (day == null) {
    return null;
  }
  return day.year;
}

/// Body for `POST /v1/da-services/profile/change-requests` when adding a record.
Map<String, Object?> profileAddChangeBody({
  required String userId,
  required String clientOpId,
  required String section,
  required String property,
  required Map<String, Object?> value,
}) {
  return <String, Object?>{
    'user_id': userId,
    'section': section,
    'action': 'add',
    'changes': <Map<String, Object?>>[
      <String, Object?>{'property': property, 'old': null, 'new': value},
    ],
    'reason': profileChangeReason,
    'client_op_id': clientOpId,
  };
}

/// `data.document_id` from `POST /v1/da-services/profile/uploads`.
class DaUploadedDocument {
  const DaUploadedDocument({
    required this.documentId,
    required this.fileName,
    required this.url,
  });

  final String documentId;
  final String fileName;
  final String url;
}

DaUploadedDocument? daUploadedDocumentFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  final String? documentId = _text(data?['document_id']);
  if (documentId == null) {
    return null;
  }
  return DaUploadedDocument(
    documentId: documentId,
    fileName: _text(data?['file_name']) ?? '',
    url: _text(data?['url']) ?? '',
  );
}

/// Success text such as `Change request submitted` or `Document uploaded.`
String profileResponseMessage(
  Map<String, Object?>? json, [
  String fallback = 'Change request submitted',
]) {
  final Object? message = json?['message'];
  if (message is String && message.trim().isNotEmpty) {
    return message.trim();
  }
  return fallback;
}

/// Turns registry codes such as `REL_BROTHER` and `DEVELOPMENT_AGENT` into words.
String profileLabel(String raw) {
  final String trimmed = raw.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  final String body = trimmed.startsWith('REL_')
      ? trimmed.substring(4)
      : trimmed;
  if (body.contains(' ') ||
      body.contains('-') ||
      body.contains('@') ||
      body.contains('+')) {
    return trimmed;
  }
  if (body != body.toUpperCase() || !RegExp('[A-Z]').hasMatch(body)) {
    return trimmed;
  }
  return body
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) {
        final String lower = part.toLowerCase();
        return '${lower[0].toUpperCase()}${lower.substring(1)}';
      })
      .join(' ');
}

List<DaFamilyMember> _familyMembers(Map<String, Object?> profile) {
  final Object? raw = profile['family_members'] ?? profile['dependents'];
  if (raw is! List) {
    return const <DaFamilyMember>[];
  }
  return <DaFamilyMember>[
    for (final Object? item in raw)
      if (_map(item) case final Map<String, Object?> row)
        if (_text(row['name']) case final String name)
          DaFamilyMember(
            id: _text(row['id']) ?? '',
            name: name,
            relationship: _text(row['relationship']) ?? '',
            dateOfBirth: _text(row['date_of_birth']) ?? '',
          ),
  ];
}

List<DaQualification> _qualifications(Object? raw) {
  if (raw is! List) {
    return const <DaQualification>[];
  }
  return <DaQualification>[
    for (final Object? item in raw)
      if (_map(item) case final Map<String, Object?> row)
        DaQualification(
          id: _text(row['id']) ?? '',
          educationLevel: _text(row['education_level']) ?? '',
          passoutYear: _int(row['passout_year']),
          isMain: row['is_main'] == true,
          certificates: <DaProfileCertificate>[
            for (final Object? cert in _list(row['certificates']))
              if (_map(cert) case final Map<String, Object?> file)
                if (_text(file['name']) case final String name)
                  DaProfileCertificate(
                    documentId: _text(file['document_id']) ?? '',
                    name: name,
                  ),
          ],
        ),
  ];
}

List<KnowledgeCategory> knowledgeCategoriesFromResponse(
  Map<String, Object?>? json,
) {
  final Object? rows = json?['data'];
  if (rows is! List) {
    return const <KnowledgeCategory>[];
  }
  final List<KnowledgeCategory> categories = <KnowledgeCategory>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> category)
        if (_text(category['name']) ?? _text(category['category_name'])
            case final String name)
          KnowledgeCategory(
            name: name,
            label: _text(category['category_name']) ?? name,
            labelAm: _text(category['category_name_am']) ?? '',
            sortOrder: _int(category['sort_order']),
          ),
  ];
  categories.sort(
    (KnowledgeCategory a, KnowledgeCategory b) =>
        a.sortOrder.compareTo(b.sortOrder),
  );
  return categories;
}

List<KnowledgeArticle> knowledgeArticlesFromResponse(
  Map<String, Object?>? json,
) {
  final Object? rows = json?['data'];
  if (rows is! List) {
    return const <KnowledgeArticle>[];
  }
  return <KnowledgeArticle>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> article)
        if (_article(article) case final KnowledgeArticle parsed) parsed,
  ];
}

KnowledgeArticle? knowledgeArticleFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  return _article(data);
}

KnowledgeVideoPage knowledgeVideosFromResponse(Map<String, Object?>? json) {
  final int total = _int(_map(json?['meta'])?['total']);
  final Object? rows = json?['data'];
  if (rows is! List) {
    return KnowledgeVideoPage(videos: const <KnowledgeVideo>[], total: total);
  }
  final List<KnowledgeVideo> videos = <KnowledgeVideo>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> video)
        if (_video(video) case final KnowledgeVideo parsed) parsed,
  ];
  return KnowledgeVideoPage(
    videos: videos,
    total: total < videos.length ? videos.length : total,
  );
}

KnowledgeVideo? _video(Map<String, Object?> video) {
  final String name = _text(video['name']) ?? '';
  final String title =
      _text(video['title']) ?? _text(video['video_title']) ?? name;
  if (title.isEmpty) {
    return null;
  }
  return KnowledgeVideo(
    name: name.isEmpty ? title : name,
    title: title,
    category: _text(video['category']) ?? '',
    publishedOn: _text(video['published_on']) ?? '',
    duration: _text(video['duration']) ?? '',
    youtubeId: _youtubeId(video),
    thumbnailUrl:
        _text(video['thumbnail_url']) ??
        _text(video['thumbnail']) ??
        _text(video['image']) ??
        '',
  );
}

String _youtubeId(Map<String, Object?> video) {
  final String? direct = _text(video['youtube_id']) ?? _text(video['video_id']);
  if (direct != null && !direct.contains('http') && !direct.contains('/')) {
    return direct;
  }
  final String? url =
      _text(video['youtube_url']) ??
      _text(video['video_url']) ??
      _text(video['url']) ??
      _text(video['link']) ??
      direct;
  if (url == null) {
    return '';
  }
  final Uri? uri = Uri.tryParse(url);
  if (uri == null) {
    return direct ?? '';
  }
  final String? watch = uri.queryParameters['v'];
  if (watch != null && watch.isNotEmpty) {
    return watch;
  }
  if (uri.host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
    return uri.pathSegments.first;
  }
  return direct ?? '';
}

KnowledgeArticle? _article(Map<String, Object?> article) {
  final String name = _text(article['name']) ?? '';
  final String title = _text(article['title']) ?? '';
  if (name.isEmpty && title.isEmpty) {
    return null;
  }
  final List<String> languages = <String>[];
  String body = '';
  String languageTitle = '';
  String languageSummary = '';
  final Object? rawLanguages = article['languages'];
  if (rawLanguages is List) {
    for (final Object? item in rawLanguages) {
      final String? code = _text(item);
      if (code != null) {
        languages.add(code);
        continue;
      }
      final Map<String, Object?>? entry = _map(item);
      if (entry == null) {
        continue;
      }
      final String? language = _text(entry['language']);
      if (language != null) {
        languages.add(language);
      }
      languageTitle = _text(entry['title']) ?? languageTitle;
      languageSummary = _text(entry['summary']) ?? languageSummary;
      final String? html = _text(entry['body']);
      if (html != null && body.isEmpty) {
        body = knowledgePlainText(html);
      }
    }
  }
  return KnowledgeArticle(
    name: name,
    title: languageTitle.isNotEmpty ? languageTitle : title,
    summary: languageSummary.isNotEmpty
        ? languageSummary
        : (_text(article['summary']) ?? ''),
    category: _text(article['category']) ?? '',
    source: _text(article['source']) ?? '',
    publishedOn: _text(article['published_on']) ?? '',
    sendCount: _int(article['send_count']),
    languages: languages,
    body: body,
  );
}

List<DaProfileChange> daChangeRequestsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is List) {
    return _profileChanges(data);
  }
  return _profileChanges(_map(data)?['pending_requests']);
}

List<DaProfileChange> _profileChanges(Object? raw) {
  if (raw is! List) {
    return const <DaProfileChange>[];
  }
  return <DaProfileChange>[
    for (final Object? row in raw)
      if (_map(row) case final Map<String, Object?> change)
        DaProfileChange(
          name: _text(change['name']) ?? '',
          section: _text(change['section']) ?? '',
          status: _text(change['status']) ?? '',
          statusLabel: _text(change['status_label']) ?? '',
          reason: _text(change['reason']) ?? '',
          decisionNote: _text(change['decision_note']) ?? '',
          approver: _text(change['approver']) ?? '',
          decidedAt: _text(change['decided_at']) ?? '',
          createdAt: _text(change['creation']) ?? '',
          registryApproval: _text(change['registry_approval']) ?? '',
          registrySyncState: _text(change['registry_sync_state']) ?? '',
          registryReference: _text(change['registry_reference']) ?? '',
          fields: _fieldChanges(change['changes']),
        ),
  ];
}

List<DaFieldChange> _fieldChanges(Object? raw) {
  if (raw is List) {
    return <DaFieldChange>[
      for (final Object? item in raw)
        if (_map(item) case final Map<String, Object?> change)
          ..._listedFieldChange(change),
    ];
  }
  final Map<String, Object?>? changes = _map(raw);
  if (changes == null) {
    return const <DaFieldChange>[];
  }
  return <DaFieldChange>[
    for (final MapEntry<String, Object?> entry in changes.entries)
      if (_map(entry.value) case final Map<String, Object?> value)
        if (_text(value['from']) != null || _text(value['to']) != null)
          DaFieldChange(
            field: entry.key,
            fromValue: _text(value['from']) ?? '',
            toValue: _text(value['to']) ?? '',
          ),
  ];
}

const List<String> _changeFieldOrder = <String>[
  'name',
  'relationship',
  'date_of_birth',
  'education_level',
  'passout_year',
  'title',
  'issued_on',
];

const Set<String> _hiddenChangeFields = <String>{'record_id', 'document_id'};

List<DaFieldChange> _listedFieldChange(Map<String, Object?> change) {
  final String property = _text(change['property']) ?? '';
  final Object? next = change['new'];
  final Object? previous = change['old'];
  final Map<String, Object?>? after = _map(next);
  final Map<String, Object?>? before = _map(previous);
  if (after == null && before == null) {
    if (property.isEmpty &&
        _changeText(previous).isEmpty &&
        _changeText(next).isEmpty) {
      return const <DaFieldChange>[];
    }
    return <DaFieldChange>[
      DaFieldChange(
        field: property,
        fromValue: _changeText(previous),
        toValue: _shownChange(property, next),
      ),
    ];
  }
  final Map<String, Object?> earlier = before ?? const <String, Object?>{};
  final Map<String, Object?> later = after ?? const <String, Object?>{};
  final List<String> keys = <String>[
    for (final String key in _changeFieldOrder)
      if (earlier.containsKey(key) || later.containsKey(key)) key,
    for (final String key in <String>{...earlier.keys, ...later.keys})
      if (!_changeFieldOrder.contains(key) &&
          !_hiddenChangeFields.contains(key))
        key,
  ];
  return <DaFieldChange>[
    for (final String key in keys)
      if (_changeText(earlier[key]).isNotEmpty ||
          _changeText(later[key]).isNotEmpty)
        DaFieldChange(
          field: key,
          fromValue: _shownChange(key, earlier[key]),
          toValue: _shownChange(key, later[key]),
        ),
  ];
}

String _shownChange(String field, Object? value) {
  final String text = _changeText(value);
  if (text.isEmpty) {
    return '';
  }
  if (field == 'relationship' || field == 'education_level') {
    return profileLabel(text);
  }
  return text;
}

String _changeText(Object? value) {
  if (value is String) {
    return value.trim();
  }
  if (value is num || value is bool) {
    return value.toString();
  }
  return '';
}

List<FarmerLivestockEntry> farmerLivestockFromResponse(
  Map<String, Object?>? json,
) {
  final Object? rows = _map(json?['data'])?['livestock'];
  if (rows is! List) {
    return const <FarmerLivestockEntry>[];
  }
  return <FarmerLivestockEntry>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> entry)
        FarmerLivestockEntry(
          id: _text(entry['livestock_id']) ?? _text(entry['id']) ?? '',
          status: _text(entry['status']) ?? '',
          headCount: _int(entry['head_count'] ?? entry['headCount']),
        ),
  ];
}

List<DaPlanItem> planFromResponse(Map<String, Object?>? json) {
  final Object? items = _map(json?['data'])?['items'];
  if (items is! List) {
    return const <DaPlanItem>[];
  }
  return <DaPlanItem>[
    for (final Object? item in items)
      if (_map(item) case final Map<String, Object?> row)
        DaPlanItem(
          id: _text(row['id']) ?? '',
          title: _text(row['title']) ?? '',
          subtitle: _text(row['subtitle']) ?? '',
          time: _text(row['time']) ?? '',
          status: _text(row['status']) ?? '',
        ),
  ];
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

/// Next-action choices on the outcome form. Missing stays blank; "None" is kept.
String _nextActionType(Object? value) {
  final String? text = _text(value);
  if (text == null) {
    return '';
  }
  final String lower = text.toLowerCase();
  if (lower == 'none' || lower == 'null' || lower == 'unknown') {
    return 'None';
  }
  if (lower.contains('follow')) {
    return 'Follow-up visit';
  }
  if (lower == 'task') {
    return 'Task';
  }
  return text;
}

/// Outcome text worth showing. Empty, "None", and "Unknown" stay blank.
String _loggedText(Object? value) {
  final String? text = _text(value);
  if (text == null) {
    return '';
  }
  final String lower = text.toLowerCase();
  if (lower == 'none' || lower == 'unknown' || lower == 'null') {
    return '';
  }
  return text;
}

double _double(Object? value) {
  if (value is num) {
    return value.toDouble();
  }
  final String? text = _text(value);
  if (text == null) {
    return 0;
  }
  return double.tryParse(text) ?? 0;
}

String _plotArea(Map<String, Object?> plot) {
  final String named = _text(plot['area']) ?? '';
  if (named.isNotEmpty) {
    return named;
  }
  final String hectares = _numberText(plot['area_in_hectare']);
  if (hectares.isNotEmpty) {
    return hectares;
  }
  return _numberText(plot['area']);
}

String _numberText(Object? value) {
  if (value is num) {
    return value.toString();
  }
  return '';
}

double? _coord(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  final String? text = _text(value);
  if (text == null) {
    return null;
  }
  return double.tryParse(text);
}

int _int(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.round();
  }
  final String? text = _text(value);
  if (text == null) {
    return 0;
  }
  return int.tryParse(text) ?? double.tryParse(text)?.round() ?? 0;
}

DateTime? _time(Object? value) {
  final String? text = _text(value);
  if (text == null) {
    return null;
  }
  return DateTime.tryParse(text);
}

String _personName(Map<String, Object?>? person) {
  if (person == null) {
    return '';
  }
  final String? direct =
      _text(person['name']) ??
      _text(person['full_name']) ??
      _text(person['fullName']);
  if (direct != null) {
    return direct;
  }
  return <String>[
    _text(person['first_name']) ?? _text(person['firstName']) ?? '',
    _text(person['last_name']) ?? _text(person['lastName']) ?? '',
  ].where((String part) => part.isNotEmpty).join(' ');
}

({String kebele, String woreda, String region}) _place(
  Map<String, Object?>? agent,
  Map<String, Object?>? scope,
) {
  final Map<String, Object?>? nested =
      _map(agent?['location']) ??
      _map(agent?['placement']) ??
      _map(agent?['address']);
  String pick(List<String> keys, String scopeKey) {
    for (final Map<String, Object?>? source in <Map<String, Object?>?>[
      agent,
      nested,
    ]) {
      if (source == null) {
        continue;
      }
      for (final String key in keys) {
        final String? text = _label(source[key]);
        if (text != null) {
          return text;
        }
      }
    }
    return _scopeLabel(scope, scopeKey) ?? '';
  }

  return (
    kebele: pick(const <String>[
      'kebele',
      'kebele_name',
      'kebeleName',
    ], 'kebeles'),
    woreda: pick(const <String>[
      'woreda',
      'woreda_name',
      'woredaName',
    ], 'woredas'),
    region: pick(const <String>[
      'region',
      'region_name',
      'regionName',
    ], 'regions'),
  );
}

String? _label(Object? value) {
  final String? text = _text(value);
  if (text != null) {
    return text;
  }
  final Map<String, Object?>? map = _map(value);
  if (map == null) {
    return null;
  }
  return _text(map['name']) ?? _text(map['label']) ?? _text(map['title']);
}

String? _scopeLabel(Map<String, Object?>? scope, String key) {
  if (scope == null) {
    return null;
  }
  final Object? value = scope[key] ?? scope[key.replaceAll(RegExp(r's$'), '')];
  if (value is List) {
    for (final Object? item in value) {
      final String? text = _label(item);
      if (text != null) {
        return text;
      }
    }
    return null;
  }
  return _label(value);
}

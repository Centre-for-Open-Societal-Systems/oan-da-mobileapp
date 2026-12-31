import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/network/client_header.dart';
import '../../../core/network/list_paging.dart';
import '../../grievances/data/grievance_files.dart';
import 'farmer_photo_cache.dart';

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
    String? farmerId,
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
      if (farmerId != null && farmerId.isNotEmpty) 'farmer_id': farmerId,
      if (limit != null) 'limit': '$limit',
      if (start != null) 'start': '$start',
    };
    return client.get(
      ApiEndpoints.daVisits,
      query: query.isEmpty ? null : query,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Every visit page for the given filters.
  ///
  /// A null [limit] keeps the original request without `limit` or `start`,
  /// then follows `meta.total` when the registry reports one.
  Future<ApiResult> visitsAll({
    String? date,
    String? from,
    String? to,
    String? daId,
    String? status,
    String? visitType,
    int? limit,
  }) {
    if (limit == null) {
      return _collectOpenStarts(
        fetch: (int? start) => visits(
          date: date,
          from: from,
          to: to,
          daId: daId,
          status: status,
          visitType: visitType,
          start: start,
        ),
        rowsOf: _dataRows,
        rebuild: _withDataList,
      );
    }
    return _collectStarts(
      limit: limit,
      fetch: (int start) => visits(
        date: date,
        from: from,
        to: to,
        daId: daId,
        status: status,
        visitType: visitType,
        limit: limit,
        start: start,
      ),
      rowsOf: _dataRows,
      rebuild: _withDataList,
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

  /// Crop sown intake forms. Call this before the crop survey farmer list.
  Future<ApiResult> cropSownForms() {
    return intakeForms(formName: 'cropsown');
  }

  /// Intake forms for one survey, such as `cropsown` or `livestock`.
  Future<ApiResult> intakeForms({required String formName}) {
    return client.get(
      ApiEndpoints.daCropSownForms,
      query: <String, String>{'form_name': formName},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Registry intake schema for one crop sown form.
  Future<ApiResult> registryIntakeForm({
    required String formId,
    String formName = 'cropsown',
  }) {
    return client.get(
      ApiEndpoints.daRegistryIntakeForm,
      query: <String, String>{'form_id': formId, 'form_name': formName},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Registry records of a survey that match a farmer ID or FAN.
  Future<ApiResult> searchRegistryIntake({
    required String formName,
    required String text,
  }) {
    return client.get(
      '${ApiEndpoints.daRegistryIntakeForm}/search',
      query: <String, String>{'form_name': formName, 'search_text': text},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Rows one registry record holds in one section register.
  Future<ApiResult> registryIntakeSectionRecords({
    required String formName,
    required String recordId,
    required String registerId,
  }) {
    return client.get(
      '${ApiEndpoints.daRegistryIntakeForm}/section_records',
      query: <String, String>{
        'form_name': formName,
        'record_id': recordId,
        'section_register_id': registerId,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Saves one registry intake section. The first save sends a null submission.
  Future<ApiResult> saveRegistryIntakeSection(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daRegistryIntakeForm,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Finalizes a registry intake submission for approval.
  Future<ApiResult> finalizeRegistryIntake(Map<String, Object?> body) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daRegistryIntakeFinalize,
      body: body,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Crop sown dropdown rows. Attribute lists use `field_name` and page size 1000.
  Future<ApiResult> cropMasterData({
    required String dataType,
    required String fieldName,
    String parent = '',
    int pageSize = 1000,
  }) {
    return client.get(
      ApiEndpoints.daMasterData,
      query: <String, String>{
        'data_type': dataType,
        'field_name': fieldName,
        'page_size': '$pageSize',
        if (parent.isNotEmpty) 'parent': parent,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// One page of farmers for the crop survey picker.
  Future<ApiResult> cropSurveyFarmers({
    String searchText = '',
    int page = 1,
    int pageSize = 50,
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

  /// Every crop survey farmer page, merged into one `data` list.
  Future<ApiResult> cropSurveyFarmersAll({
    String searchText = '',
    int pageSize = 50,
  }) {
    return _collectPages(
      pageSize: pageSize,
      fetch: (int page) => cropSurveyFarmers(
        searchText: searchText,
        page: page,
        pageSize: pageSize,
      ),
      rowsOf: _farmerRows,
      rebuild: _withFarmerList,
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
  /// The body uses `scheduled_date`, `scheduled_time`, and `reason`.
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

  /// Every survey page.
  Future<ApiResult> surveysAll({int limit = 200}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => surveys(limit: limit, start: start),
      rowsOf: _dataRows,
      rebuild: _withDataList,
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

  /// Agents in the signed-in scope. Empty filters load the directory.
  Future<ApiResult> daAgents({int limit = 500, int start = 0}) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daAgents,
      body: <String, Object?>{
        'region': <Object>[],
        'zone': <Object>[],
        'woreda': <Object>[],
        'kebele': <Object>[],
        'specialisation': <Object>[],
        'user': <Object>[],
        'da_id': <Object>[],
        'limit': limit,
        'start': start,
        'include_attendance': false,
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Farmers assigned to one agent. [agent] is the IAM user id.
  /// Query values are URL-encoded by the client, including `@`.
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

  /// Every team page, keeping the supervisor from the first response.
  Future<ApiResult> myTeamAll({int limit = 500}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => myTeam(limit: limit, start: start),
      rowsOf: _teamRows,
      rebuild: _withTeamAgents,
    );
  }

  /// Supervisor and the agents who report to them.
  Future<ApiResult> myTeamTree() {
    return client.get(
      ApiEndpoints.daMyTeamTree,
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

  /// Visit rows carry a kebele code. Replace it with the catalog name.
  Future<List<DaVisit>> visitsWithKebeleNames(List<DaVisit> visits) async {
    if (visits.every(
      (DaVisit visit) => !_looksLikeLandCode(visit.kebele, 'kebele'),
    )) {
      return visits;
    }
    final Map<String, String> byCode = await _kebeleNamesByCode(
      visits.map((DaVisit visit) => visit.woreda),
    );
    Map<String, String> byFarmer = const <String, String>{};
    final bool unresolved = visits.any((DaVisit visit) {
      return _looksLikeLandCode(visit.kebele, 'kebele') &&
          (byCode[visit.kebele] ?? '').isEmpty;
    });
    if (unresolved) {
      byFarmer = await _farmerKebeleNames();
    }
    return <DaVisit>[
      for (final DaVisit visit in visits)
        visit.withKebele(
          _shownKebeleName(
            kebele: visit.kebele,
            farmerId: visit.farmerId,
            regId: visit.regId,
            byCode: byCode,
            byFarmer: byFarmer,
          ),
        ),
    ];
  }

  /// Visit details carry a kebele code. Replace it with the catalog name.
  /// An empty kebele is filled from the farmer record when that name is known.
  Future<DaVisitDetail> detailWithKebeleName(DaVisitDetail detail) async {
    final String current = detail.kebele.trim();
    if (current.isNotEmpty && !_looksLikeLandCode(current, 'kebele')) {
      return detail;
    }
    final Map<String, String> byCode = current.isEmpty
        ? const <String, String>{}
        : await _kebeleNamesByCode(<String>[detail.woreda]);
    Map<String, String> byFarmer = const <String, String>{};
    if (current.isEmpty || (byCode[current] ?? '').isEmpty) {
      byFarmer = await _farmerKebeleNames();
    }
    final String named = current.isEmpty
        ? (byFarmer[detail.farmerId] ?? '')
        : _shownKebeleName(
            kebele: current,
            farmerId: detail.farmerId,
            regId: '',
            byCode: byCode,
            byFarmer: byFarmer,
          );
    if (named.isEmpty || named == detail.kebele) {
      return detail;
    }
    return detail.withKebele(named);
  }

  Future<Map<String, String>> _kebeleNamesByCode(
    Iterable<String> woredas,
  ) async {
    final Map<String, String> names = <String, String>{};
    final Set<String> parents = <String>{
      for (final String woreda in woredas)
        if (woreda.trim().isNotEmpty) woreda.trim(),
    };
    for (final String parent in parents) {
      try {
        final ApiResult result = await masterData(
          dataType: 'geo',
          fieldName: 'kebele',
          parent: parent,
        );
        if (!result.ok) {
          continue;
        }
        for (final MasterValue row in masterDataFromResponse(result.json)) {
          final String name = row.name.trim();
          if (name.isEmpty || _looksLikeLandCode(name, 'kebele')) {
            continue;
          }
          if (row.code.trim().isNotEmpty) {
            names[row.code.trim()] = name;
          }
          if (row.id.trim().isNotEmpty) {
            names[row.id.trim()] = name;
          }
        }
      } on Object {
        continue;
      }
    }
    return names;
  }

  Future<Map<String, String>> _farmerKebeleNames() async {
    try {
      final ApiResult result = await farmersAll();
      if (!result.ok) {
        return const <String, String>{};
      }
      final Map<String, String> names = <String, String>{};
      for (final RegistryFarmer farmer in farmersFromResponse(result.json)) {
        final String kebele = farmer.kebele.trim();
        if (kebele.isEmpty || _looksLikeLandCode(kebele, 'kebele')) {
          continue;
        }
        if (farmer.farmerId.isNotEmpty) {
          names[farmer.farmerId] = kebele;
        }
        if (farmer.regId.isNotEmpty) {
          names[farmer.regId] = kebele;
        }
      }
      return names;
    } on Object {
      return const <String, String>{};
    }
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

  /// Advisor directory pages. Search and filters stay on the first request
  /// shape; an empty directory still pages with `limit` and `start`.
  Future<ApiResult> advisorsAll({
    String query = '',
    String status = '',
    String woreda = '',
    String specialisation = '',
    int limit = 500,
  }) {
    final bool directory =
        query.isEmpty &&
        status.isEmpty &&
        woreda.isEmpty &&
        specialisation.isEmpty;
    if (!directory) {
      return _collectOpenStarts(
        fetch: (int? start) {
          return client.get(
            ApiEndpoints.daAdvisors,
            query: <String, String>{
              if (query.isNotEmpty) 'q': query,
              if (status.isNotEmpty) 'status': status,
              if (woreda.isNotEmpty) 'woreda': woreda,
              if (specialisation.isNotEmpty) 'specialisation': specialisation,
              if (start != null) 'start': '$start',
            },
            baseUrl: ApiEndpoints.daRegistryBaseUrl,
          );
        },
        rowsOf: _dataRows,
        rebuild: _withDataList,
      );
    }
    return _collectStarts(
      limit: limit,
      fetch: (int start) {
        return client.get(
          ApiEndpoints.daAdvisors,
          query: <String, String>{'limit': '$limit', 'start': '$start'},
          baseUrl: ApiEndpoints.daRegistryBaseUrl,
        );
      },
      rowsOf: _dataRows,
      rebuild: _withDataList,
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
  /// the agent's farmers. Schedule still searches `FR-`. [allStatuses] also
  /// finds farmers whose record status the default list leaves out.
  Future<ApiResult> farmers({
    String searchText = 'FR-',
    int page = 1,
    int pageSize = 500,
    String kebeleCode = '',
    bool allStatuses = false,
    bool optional = false,
  }) {
    return client.get(
      ApiEndpoints.daFarmers,
      query: <String, String>{
        'search_text': searchText,
        'current_page': '$page',
        'page_size': '$pageSize',
        if (kebeleCode.isNotEmpty || allStatuses)
          'filter_by': jsonEncode(<String, Object?>{
            if (allStatuses) 'record_status': <String, String>{'eq': 'ALL'},
            if (kebeleCode.isNotEmpty)
              'kebele_code': <String, String>{'eq': kebeleCode},
          }),
      },
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
      optional: optional,
    );
  }

  /// Every farmers page, merged into one `data` list.
  Future<ApiResult> farmersAll({
    String searchText = 'FR-',
    int pageSize = 500,
    String kebeleCode = '',
  }) {
    return _collectPages(
      pageSize: pageSize,
      fetch: (int page) => farmers(
        searchText: searchText,
        page: page,
        pageSize: pageSize,
        kebeleCode: kebeleCode,
      ),
      rowsOf: _farmerRows,
      rebuild: _withFarmerList,
    );
  }

  /// Fills [FarmerPhotoCache] for lists, such as visits, whose rows carry
  /// no farmer photo. Failures leave those avatars on initials.
  Future<void> loadFarmerPhotos() {
    return FarmerPhotoCache.instance.ensureLoaded(() async {
      final ApiResult result = await _collectPages(
        pageSize: 500,
        fetch: (int page) =>
            farmers(searchText: '', page: page, optional: true),
        rowsOf: _farmerRows,
        rebuild: _withFarmerList,
      );
      if (!result.ok) {
        return false;
      }
      farmersFromResponse(result.json);
      return true;
    });
  }

  /// Signed-in DA kebele code, such as `41006888010`.
  Future<String> signedInKebeleCode() async {
    try {
      final ApiResult signedIn = await me();
      if (signedIn.ok) {
        final String code = _placeFromMe(signedIn.json).kebele.trim();
        if (_isPlaceCode(code)) {
          return code;
        }
      }
    } on Object {
      // Keep looking on the profile.
    }
    try {
      final ApiResult profile = await profileMe();
      if (profile.ok) {
        final DaOwnProfile? own = daOwnProfileFromResponse(profile.json);
        final String code = (own?.kebele ?? '').trim();
        if (_isPlaceCode(code)) {
          return code;
        }
        final String place = attendancePlaceFromProfile(profile.json).kebele;
        if (_isPlaceCode(place)) {
          return place.trim();
        }
      }
    } on Object {
      // Keep looking on the saved profile.
    }
    try {
      final ApiResult own = await myProfile();
      if (own.ok) {
        final String code = attendancePlaceFromOwnProfile(own.json).kebele;
        if (_isPlaceCode(code)) {
          return code.trim();
        }
      }
    } on Object {
      return '';
    }
    return '';
  }

  /// Region, zone, woreda, and kebele codes for an attendance punch.
  Future<AttendancePlace> attendancePlace() async {
    AttendancePlace place = const AttendancePlace(
      region: '',
      zone: '',
      woreda: '',
      kebele: '',
    );
    try {
      final ApiResult signedIn = await me();
      if (signedIn.ok) {
        place = _codesOnly(_placeFromMe(signedIn.json));
      }
    } on Object {
      // Keep looking on the saved profile.
    }
    if (_hasPunchPlace(place)) {
      return place;
    }
    try {
      final ApiResult own = await myProfile();
      if (own.ok) {
        place = _mergePlace(place, attendancePlaceFromOwnProfile(own.json));
      }
    } on Object {
      // Keep looking on the older profile route.
    }
    if (_hasPunchPlace(place)) {
      return place;
    }
    try {
      final ApiResult profile = await profileMe();
      if (profile.ok) {
        place = _mergePlace(place, attendancePlaceFromProfile(profile.json));
      }
    } on Object {
      // The older profile route is optional.
    }
    return place;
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

  /// Every linked model-farmer page.
  Future<ApiResult> farmerBeneficiariesAll({int limit = 500}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => farmerBeneficiaries(limit: limit, start: start),
      rowsOf: _beneficiaryRows,
      rebuild: _withDataList,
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

  /// Links [farmers] to [segment] with registry location codes.
  ///
  /// Place names are resolved through the farmer profile, the signed-in DA
  /// location, and `get_master_data`. Farmers who share a place go out in one
  /// `farmers` list. [confirmedCriteria] is the ticked package criteria joined
  /// by newlines. A success response can still list skipped farmer ids.
  Future<ApiResult> addModelFarmers({
    required List<RegistryFarmer> farmers,
    required String segment,
    String confirmedCriteria = '',
  }) async {
    final Map<String, List<RegistryFarmer>> groups =
        <String, List<RegistryFarmer>>{};
    final Map<String, ModelFarmerPlace> places = <String, ModelFarmerPlace>{};
    _SignedInPlace? daPlace;
    for (final RegistryFarmer farmer in farmers) {
      final String id = modelFarmerRecordId(farmer);
      if (id.isEmpty) {
        continue;
      }
      if (farmer.zone.trim().isEmpty || !_isRegistryKebele(farmer.kebele)) {
        daPlace ??= await _signedInDaPlace();
      }
      final ApiResult resolved = await _resolveModelFarmerPlace(
        farmer,
        daPlace:
            daPlace?.codes ??
            const AttendancePlace(region: '', zone: '', woreda: '', kebele: ''),
        daNames:
            daPlace?.names ??
            const AttendancePlace(region: '', zone: '', woreda: '', kebele: ''),
      );
      if (!resolved.ok) {
        return resolved;
      }
      final ModelFarmerPlace place = ModelFarmerPlace(
        region: resolved.json?['region'] as String? ?? '',
        zone: resolved.json?['zone'] as String? ?? '',
        woreda: resolved.json?['woreda'] as String? ?? '',
        kebele: resolved.json?['kebele'] as String? ?? '',
      );
      final String key = <String>[
        place.region,
        place.zone,
        place.woreda,
        place.kebele,
      ].join('\n');
      (groups[key] ??= <RegistryFarmer>[]).add(farmer);
      places[key] = place;
    }
    if (groups.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.badRequest,
        message: 'Select a farmer to add.',
      );
    }
    ApiResult? last;
    for (final MapEntry<String, List<RegistryFarmer>> group in groups.entries) {
      final ModelFarmerPlace place = places[group.key]!;
      final ApiResult posted = await addFarmerBeneficiary(<String, Object?>{
        'farmers': <Map<String, String>>[
          for (final RegistryFarmer farmer in group.value)
            <String, String>{
              'farmer_id': modelFarmerRecordId(farmer),
              'farmer_name': farmer.name,
              'confirmed_criteria': confirmedCriteria,
            },
        ],
        'beneficiary_segment': segment,
        'region': place.region,
        'zone': place.zone,
        'woreda': place.woreda,
        'kebele': place.kebele,
      });
      if (!posted.ok) {
        return posted;
      }
      last = posted;
    }
    return last!;
  }

  Future<ApiResult> _resolveModelFarmerPlace(
    RegistryFarmer farmer, {
    required AttendancePlace daPlace,
    required AttendancePlace daNames,
  }) async {
    String region = farmer.region;
    String zone = farmer.zone;
    String woreda = farmer.woreda;
    String kebele = farmer.kebele;
    if (zone.trim().isEmpty ||
        region.trim().isEmpty ||
        woreda.trim().isEmpty ||
        kebele.trim().isEmpty ||
        !_isRegistryKebele(kebele)) {
      final AttendancePlace profile = await _farmerRegistryPlace(farmer);
      region = _firstPlace(<String>[region, profile.region]);
      zone = _firstPlace(<String>[zone, profile.zone]);
      woreda = _firstPlace(<String>[woreda, profile.woreda]);
      kebele = _firstPlace(<String>[kebele, profile.kebele]);
      if (_isRegistryKebele(profile.kebele)) {
        kebele = profile.kebele;
      }
    }
    if (zone.trim().isEmpty) {
      zone = daPlace.zone;
    }
    if (region.trim().isEmpty) {
      region = daPlace.region;
    }
    if (woreda.trim().isEmpty) {
      woreda = daPlace.woreda;
    }
    if (kebele.trim().isEmpty) {
      kebele = daPlace.kebele;
    }
    final String regionCode = await _placeCode(
      fieldName: 'region',
      parent: 'ET',
      value: region,
    );
    if (regionCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Region could not be matched.',
      );
    }
    String zoneCode = _isPlaceCode(zone) ? zone.trim() : '';
    if (zoneCode.isEmpty && zone.trim().isNotEmpty) {
      zoneCode = await _placeCode(
        fieldName: 'zone',
        parent: regionCode,
        value: zone,
      );
    }
    String woredaCode = _isPlaceCode(woreda) ? woreda.trim() : '';
    if (woredaCode.isEmpty) {
      if (zoneCode.isNotEmpty) {
        woredaCode = await _placeCode(
          fieldName: 'woreda',
          parent: zoneCode,
          value: woreda,
        );
      } else {
        final ApiResult zones = await masterData(
          dataType: 'geo',
          fieldName: 'zone',
          parent: regionCode,
        );
        if (!zones.ok) {
          return zones;
        }
        for (final MasterValue row in masterDataFromResponse(zones.json)) {
          final String code = _masterCode(row);
          if (code.isEmpty) {
            continue;
          }
          final String matched = await _placeCode(
            fieldName: 'woreda',
            parent: code,
            value: woreda,
          );
          if (matched.isNotEmpty) {
            zoneCode = code;
            woredaCode = matched;
            break;
          }
        }
      }
    }
    if (zoneCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Zone could not be matched.',
      );
    }
    if (woredaCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Woreda could not be matched.',
      );
    }
    final String kebeleCode = await _kebeleCodeForAdd(
      kebele: kebele,
      woredaCode: woredaCode,
      daPlace: daPlace,
      daNames: daNames,
    );
    if (kebeleCode.isEmpty) {
      return const ApiResult(
        statusCode: 0,
        status: ApiStatus.notFound,
        message: 'Kebele could not be matched.',
      );
    }
    return ApiResult(
      statusCode: 200,
      status: ApiStatus.success,
      json: <String, Object?>{
        'region': regionCode,
        'zone': zoneCode,
        'woreda': woredaCode,
        'kebele': kebeleCode,
      },
    );
  }

  Future<String> _placeCode({
    required String fieldName,
    required String parent,
    required String value,
  }) async {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    if (_isPlaceCode(trimmed)) {
      return trimmed;
    }
    return _matchCatalogCode(
      fieldName: fieldName,
      parent: parent,
      label: trimmed,
    );
  }

  Future<AttendancePlace> _farmerRegistryPlace(RegistryFarmer farmer) async {
    for (final String id in <String>[farmer.farmerId, farmer.regId]) {
      if (id.isEmpty) {
        continue;
      }
      try {
        final ApiResult result = await farmerProfile(id);
        if (!result.ok) {
          continue;
        }
        final AttendancePlace place = _placeFromFarmerProfile(result.json);
        if (place.region.isNotEmpty ||
            place.zone.isNotEmpty ||
            place.woreda.isNotEmpty ||
            place.kebele.isNotEmpty) {
          return place;
        }
      } on Object {
        continue;
      }
    }
    return const AttendancePlace(region: '', zone: '', woreda: '', kebele: '');
  }

  Future<String> _kebeleCodeForAdd({
    required String kebele,
    required String woredaCode,
    required AttendancePlace daPlace,
    required AttendancePlace daNames,
  }) async {
    final String trimmed = kebele.trim();
    if (_isRegistryKebele(trimmed)) {
      return trimmed;
    }
    final String daCode = daPlace.kebele.trim();
    final String daName = daNames.kebele.trim();
    final bool sameAsDa =
        trimmed.isNotEmpty &&
        daName.isNotEmpty &&
        trimmed.toLowerCase() == daName.toLowerCase();
    if (sameAsDa && _isRegistryKebele(daCode)) {
      return daCode;
    }
    final String catalog = await _matchKebeleCatalog(
      parent: woredaCode,
      label: trimmed.isNotEmpty ? trimmed : daName,
    );
    if (_isRegistryKebele(catalog)) {
      return catalog;
    }
    if (sameAsDa && _isPlaceCode(daCode)) {
      return daCode;
    }
    if (catalog.isNotEmpty) {
      return catalog;
    }
    if (_isPlaceCode(trimmed)) {
      return trimmed;
    }
    return '';
  }

  Future<String> _matchKebeleCatalog({
    required String parent,
    required String label,
  }) async {
    if (label.isEmpty || parent.isEmpty) {
      return '';
    }
    final ApiResult result = await masterData(
      dataType: 'geo',
      fieldName: 'kebele',
      parent: parent,
    );
    if (!result.ok) {
      return '';
    }
    return _registryKebeleFromCatalog(
      masterDataFromResponse(result.json),
      label,
    );
  }

  Future<_SignedInPlace> _signedInDaPlace() async {
    String region = '';
    String zone = '';
    String woreda = '';
    String kebele = '';
    String regionName = '';
    String zoneName = '';
    String woredaName = '';
    String kebeleName = '';
    try {
      final ApiResult signedIn = await me();
      if (signedIn.ok) {
        final AttendancePlace place = _placeFromMe(signedIn.json);
        final AttendancePlace names = _placeNamesFromMe(signedIn.json);
        region = place.region;
        zone = place.zone;
        woreda = place.woreda;
        kebele = place.kebele;
        regionName = names.region;
        zoneName = names.zone;
        woredaName = names.woreda;
        kebeleName = names.kebele;
      }
    } on Object {
      // Keep looking on the signed-in profile.
    }
    try {
      final ApiResult profile = await profileMe();
      if (profile.ok) {
        final AttendancePlace place = attendancePlaceFromProfile(profile.json);
        region = _firstPlace(<String>[region, place.region]);
        zone = _firstPlace(<String>[zone, place.zone]);
        woreda = _firstPlace(<String>[woreda, place.woreda]);
        kebele = _firstPlace(<String>[kebele, place.kebele]);
        final DaOwnProfile? own = daOwnProfileFromResponse(profile.json);
        region = _firstPlace(<String>[region, own?.regionName ?? '']);
        zone = _firstPlace(<String>[zone, own?.zoneName ?? '']);
        woreda = _firstPlace(<String>[woreda, own?.woredaName ?? '']);
        kebele = _firstPlace(<String>[
          kebele,
          own?.kebele ?? '',
          own?.kebeleName ?? '',
        ]);
        regionName = _firstPlaceName(<String>[
          regionName,
          own?.regionName ?? '',
          place.region,
        ]);
        zoneName = _firstPlaceName(<String>[
          zoneName,
          own?.zoneName ?? '',
          place.zone,
        ]);
        woredaName = _firstPlaceName(<String>[
          woredaName,
          own?.woredaName ?? '',
          place.woreda,
        ]);
        kebeleName = _firstPlaceName(<String>[
          kebeleName,
          own?.kebeleName ?? '',
          place.kebele,
        ]);
      }
    } on Object {
      // Keep looking on the DA directory.
    }
    try {
      final ApiResult listed = await daAgents();
      if (listed.ok) {
        String userId = '';
        String daId = '';
        String fullName = '';
        try {
          final ApiResult signedIn = await me();
          final Map<String, Object?>? data = signedIn.json?['data'] is Map
              ? Map<String, Object?>.from(signedIn.json!['data']! as Map)
              : signedIn.json;
          final Map<String, Object?> user = data?['user'] is Map
              ? Map<String, Object?>.from(data!['user']! as Map)
              : <String, Object?>{};
          userId =
              _text(user['name']) ??
              _text(data?['user']) ??
              _text(user['email']) ??
              '';
          daId = _text(data?['da_id']) ?? '';
          fullName =
              _text(user['full_name']) ??
              <String>[
                _text(user['first_name']) ?? '',
                _text(user['last_name']) ?? '',
              ].where((String part) => part.isNotEmpty).join(' ');
        } on Object {
          userId = '';
        }
        final DaDirectoryAgent? agent = currentDaAgent(
          agents: daAgentsFromResponse(listed.json),
          userId: userId,
          daId: daId,
          fullName: fullName,
        );
        if (agent != null) {
          region = _firstPlace(<String>[region, agent.region]);
          zone = _firstPlace(<String>[zone, agent.zone]);
          woreda = _firstPlace(<String>[woreda, agent.woreda]);
          kebele = _firstPlace(<String>[kebele, agent.kebele]);
          regionName = _firstPlaceName(<String>[regionName, agent.region]);
          zoneName = _firstPlaceName(<String>[zoneName, agent.zone]);
          woredaName = _firstPlaceName(<String>[woredaName, agent.woreda]);
          kebeleName = _firstPlaceName(<String>[kebeleName, agent.kebele]);
        }
      }
    } on Object {
      // Master data can still walk zones when the directory is unavailable.
    }
    return _SignedInPlace(
      codes: AttendancePlace(
        region: region,
        zone: zone,
        woreda: woreda,
        kebele: kebele,
      ),
      names: AttendancePlace(
        region: regionName,
        zone: zoneName,
        woreda: woredaName,
        kebele: kebeleName,
      ),
    );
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
    final Map<String, Object?> payload = <String, Object?>{
      for (final MapEntry<String, Object?> entry in body.entries)
        if (entry.value != null) entry.key: entry.value,
    };
    files = _grievanceFiles(files);
    // Only a filing with an audio attachment may skip the duplicate check.
    if (!files.any(
      (({String name, List<int> bytes}) file) =>
          grievanceIsAudioFile(file.name),
    )) {
      payload.remove('skip_duplicate_check');
    }
    return files.isEmpty
        ? client.send(
            method: 'POST',
            path: ApiEndpoints.daGrievances,
            body: payload,
            baseUrl: ApiEndpoints.daAppBaseUrl,
          )
        : client.postForm(
            ApiEndpoints.daGrievances,
            fields: <String, String>{
              for (final MapEntry<String, Object?> entry in payload.entries)
                entry.key: '${entry.value}',
            },
            files: files,
            baseUrl: ApiEndpoints.daAppBaseUrl,
          );
  }

  /// Grievance tickets. The registry returns `data.items` and `data.pagination`.
  ///
  /// The filters, [search], [farmerId], and the sort are the same list
  /// parameters the web queue sends. A summary status such as `In Progress` can return a
  /// ticket whose own `status` is a later value such as `Escalated`.
  Future<ApiResult> grievances({
    int page = 1,
    int pageSize = 100,
    String? status,
    String? category,
    String? location,
    String? fromDate,
    String? toDate,
    String? search,
    String? farmerId,
    String? sortBy,
    String? sortOrder,
  }) {
    return client.get(
      ApiEndpoints.daGrievances,
      query: <String, String>{
        'page': '$page',
        'page_size': '$pageSize',
        if (sortBy != null && sortBy.isNotEmpty) 'sort_by': sortBy,
        if (sortOrder != null && sortOrder.isNotEmpty) 'sort_order': sortOrder,
        if (status != null && status.trim().isNotEmpty) 'status': status.trim(),
        if (category != null && category.trim().isNotEmpty)
          'category': category.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        if (fromDate != null && fromDate.trim().isNotEmpty)
          'from_date': fromDate.trim(),
        if (toDate != null && toDate.trim().isNotEmpty)
          'to_date': toDate.trim(),
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (farmerId != null && farmerId.trim().isNotEmpty)
          'farmer_id': farmerId.trim(),
      },
      baseUrl: ApiEndpoints.daAppBaseUrl,
    );
  }

  /// Every grievance page, merged into `data.items`.
  Future<ApiResult> grievancesAll({int pageSize = 100}) {
    return _collectPages(
      pageSize: pageSize,
      fetch: (int page) => grievances(page: page, pageSize: pageSize),
      rowsOf: _grievanceRows,
      rebuild: _withGrievanceItems,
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

  /// Registry profile for one farmer. [farmerId] is the farmer UUID.
  Future<ApiResult> farmerProfile(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerProfile(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Farmer detail record. [farmerId] is the farmer UUID.
  Future<ApiResult> farmerDetails(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerDetails(farmerId),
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

  /// Land and plots for one farmer. [farmerId] is the internal record id.
  Future<ApiResult> farmerLandDetails(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerLandDetails(farmerId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Fills visit location codes from land details, then the geo catalog.
  Future<FarmerLandDetails> withVisitLocationCodes(
    RegistryFarmer farmer,
    FarmerLandDetails land,
  ) async {
    if (land.hasLocationCodes) {
      return land;
    }
    String region = land.regionCode;
    String zone = land.zoneCode;
    String woreda = land.woredaCode;
    String kebele = land.kebeleCode;
    final String regionName = _firstLandName(<String>[
      land.region,
      farmer.region,
    ]);
    final String zoneName = _firstLandName(<String>[land.zone, farmer.zone]);
    final String woredaName = _firstLandName(<String>[
      land.woreda,
      farmer.woreda,
    ]);
    final String kebeleName = _firstLandName(<String>[
      land.kebele,
      farmer.kebele,
    ]);
    if (region.isEmpty && regionName.isNotEmpty) {
      region = await _placeCode(
        fieldName: 'region',
        parent: 'ET',
        value: regionName,
      );
    }
    if (zone.isEmpty && zoneName.isNotEmpty && region.isNotEmpty) {
      zone = await _placeCode(
        fieldName: 'zone',
        parent: region,
        value: zoneName,
      );
    }
    if (woreda.isEmpty && woredaName.isNotEmpty) {
      if (zone.isNotEmpty) {
        woreda = await _placeCode(
          fieldName: 'woreda',
          parent: zone,
          value: woredaName,
        );
      } else if (region.isNotEmpty) {
        final ApiResult zones = await masterData(
          dataType: 'geo',
          fieldName: 'zone',
          parent: region,
        );
        if (zones.ok) {
          for (final MasterValue row in masterDataFromResponse(zones.json)) {
            final String code = _masterCode(row);
            if (code.isEmpty) {
              continue;
            }
            final String matched = await _placeCode(
              fieldName: 'woreda',
              parent: code,
              value: woredaName,
            );
            if (matched.isNotEmpty) {
              zone = code;
              woreda = matched;
              break;
            }
          }
        }
      }
    }
    if (kebele.isEmpty && kebeleName.isNotEmpty && woreda.isNotEmpty) {
      kebele = await _kebeleCodeForAdd(
        kebele: kebeleName,
        woredaCode: woreda,
        daPlace: const AttendancePlace(
          region: '',
          zone: '',
          woreda: '',
          kebele: '',
        ),
        daNames: const AttendancePlace(
          region: '',
          zone: '',
          woreda: '',
          kebele: '',
        ),
      );
    }
    if (region.isEmpty && _looksLikeLandCode(farmer.region, 'region')) {
      region = farmer.region.trim();
    }
    if (zone.isEmpty && _looksLikeLandCode(farmer.zone, 'zone')) {
      zone = farmer.zone.trim();
    }
    if (woreda.isEmpty && _looksLikeLandCode(farmer.woreda, 'woreda')) {
      woreda = farmer.woreda.trim();
    }
    if (kebele.isEmpty && _looksLikeLandCode(farmer.kebele, 'kebele')) {
      kebele = farmer.kebele.trim();
    }
    return land.copyWith(
      regionCode: region,
      zoneCode: zone,
      woredaCode: woreda,
      kebeleCode: kebele,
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

  /// Every visit recorded for one farmer.
  Future<ApiResult> farmerVisitsAll(String farmerId, {int limit = 50}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => farmerVisits(farmerId, limit: limit, start: start),
      rowsOf: _farmerVisitRows,
      rebuild: _withFarmerVisits,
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
    int limit = 10,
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

  /// Every profile change-request page.
  Future<ApiResult> profileChangeRequestsAll({
    int limit = 10,
    String userId = '',
  }) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) =>
          profileChangeRequests(limit: limit, start: start, userId: userId),
      rowsOf: _dataRows,
      rebuild: _withDataList,
    );
  }

  /// Certificates for one agent. [daId] is the registry id, such as `DA-5010316927`.
  Future<ApiResult> profileCertificates(String daId) {
    return client.get(
      ApiEndpoints.daProfileCertificates,
      query: <String, String>{'da_id': daId.trim()},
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

  /// Documents attached to one farmer's visits and grievances.
  Future<ApiResult> farmerDocuments(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerDocuments(farmerId),
      query: const <String, String>{'page': '1', 'page_size': '100'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Visit and grievance attachments for one farmer.
  Future<ApiResult> farmerAttachments(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerAttachments(farmerId),
      query: const <String, String>{'limit': '500', 'start': '0'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Advisory questions recorded for one farmer.
  Future<ApiResult> farmerAdvisory(String farmerId) {
    return client.get(
      ApiEndpoints.daFarmerAdvisory(farmerId),
      query: const <String, String>{'limit': '500'},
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

  /// Every knowledge-article page for [language].
  Future<ApiResult> knowledgeArticlesAll({
    String language = 'EN',
    int limit = 100,
  }) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) =>
          knowledgeArticles(language: language, limit: limit, start: start),
      rowsOf: _dataRows,
      rebuild: _withDataList,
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

  /// Form-data broadcast, including evidence files when the compose form has them.
  Future<ApiResult> broadcastForm({
    required Map<String, String> fields,
    List<({String name, List<int> bytes})> files =
        const <({String name, List<int> bytes})>[],
  }) {
    return client.postForm(
      ApiEndpoints.daBroadcast,
      fields: fields,
      files: files,
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Marks one notification read. Broadcast rows resolve to this notification id.
  Future<ApiResult> markNotificationRead(String notificationId) {
    return client.send(
      method: 'POST',
      path: ApiEndpoints.daNotificationRead(notificationId),
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Signed link for one broadcast evidence document.
  Future<ApiResult> broadcastDocument(String documentId) {
    return client.get(
      ApiEndpoints.daDocument(documentId),
      query: const <String, String>{'registry': 'da-services'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// File bytes from the signed evidence link.
  Future<List<int>?> broadcastDocumentBytes(String documentId) async {
    final ApiResult meta = await broadcastDocument(documentId);
    final Object? data = meta.json?['data'];
    final String? url = data is Map ? _text(data['url']) : null;
    if (!meta.ok || url == null) {
      return null;
    }
    final http.Response response = await client.client.get(
      Uri.parse(url),
      headers: ClientHeader.forUrl(url),
    );
    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        response.bodyBytes.isEmpty) {
      return null;
    }
    return response.bodyBytes;
  }

  /// Broadcasts sent to this development agent, newest first.
  Future<ApiResult> broadcasts({int limit = 100, int start = 0}) {
    return client.get(
      ApiEndpoints.daBroadcasts,
      query: <String, String>{'limit': '$limit', 'start': '$start'},
      baseUrl: ApiEndpoints.daRegistryBaseUrl,
    );
  }

  /// Every broadcast page, newest first.
  Future<ApiResult> broadcastsAll({int limit = 100}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => broadcasts(limit: limit, start: start),
      rowsOf: _dataRows,
      rebuild: _withDataList,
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

  /// Every notification page, newest first.
  Future<ApiResult> notificationsAll({int limit = 500}) {
    return _collectStarts(
      limit: limit,
      fetch: (int start) => notifications(limit: limit, start: start),
      rowsOf: _dataRows,
      rebuild: _withDataList,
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
  /// [submissionId] loads that one record. [recordId] and [tabId] load one
  /// stage of a register record.
  Future<ApiResult> farmerCrops(
    String farmerId, {
    String? submissionId,
    String? source,
    String? recordId,
    String? tabId,
  }) {
    final Map<String, String> query = <String, String>{
      if (submissionId != null && submissionId.isNotEmpty)
        'submission_id': submissionId,
      if (source != null && source.isNotEmpty) 'source': source,
      if (recordId != null && recordId.isNotEmpty)
        'internal_record_id': recordId,
      if (tabId != null && tabId.isNotEmpty) 'tab_id': tabId,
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
      query: <String, String>{
        'page': '$page',
        'page_size': '$limit',
        'limit': '$limit',
      },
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
    agent ?? data,
    _map(data['scope']),
  );
  final String agentName = _personName(agent);
  return DaAgent(
    name: agentName.isNotEmpty ? agentName : _personName(user),
    roleLabel: _meRoleLabel(data),
    daId: _text(data['da_id']) ?? '',
    kebele: place.kebele,
    woreda: place.woreda,
    region: place.region,
  );
}

String _meRoleLabel(Map<String, Object?> data) {
  final String? labeled = _text(data['role_label']);
  if (labeled != null && labeled.isNotEmpty) {
    return labeled;
  }
  final Object? roles = data['roles'];
  if (roles is List) {
    for (final Object? role in roles) {
      final String? text = _text(role);
      if (text != null && text.isNotEmpty) {
        return text;
      }
    }
  }
  return '';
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

/// Today's check-in and check-out for the signed-in agent.
class AttendanceDay {
  const AttendanceDay({this.checkedIn, this.checkedOut});

  final DateTime? checkedIn;
  final DateTime? checkedOut;

  bool get canCheckIn => checkedIn == null && checkedOut == null;

  bool get canCheckOut => checkedIn != null && checkedOut == null;
}

/// Clock time on [day] from a punch such as `19:12:43`.
DateTime? attendanceClockOn(DateTime day, String raw) {
  final RegExpMatch? match = RegExp(r'^(\d{1,2}):(\d{2})(?::(\d{2}))?')
      .firstMatch(raw.trim());
  if (match == null) {
    return null;
  }
  return DateTime(
    day.year,
    day.month,
    day.day,
    int.parse(match.group(1)!),
    int.parse(match.group(2)!),
    match.group(3) == null ? 0 : int.parse(match.group(3)!),
  );
}

/// Builds today's attendance from the today call and that day's punch rows.
///
/// A punch-out on [day] closes the day even when `next_action` is Punch In
/// again. Check-in and check-out each happen once per calendar day.
AttendanceDay attendanceDayFromRecords({
  required DateTime day,
  AttendanceToday? today,
  List<AttendancePunch> punches = const <AttendancePunch>[],
}) {
  final String iso = formatIsoDate(day);
  DateTime? checkedIn;
  DateTime? checkedOut;
  for (final AttendancePunch punch in punches) {
    if (!punch.punchedDate.startsWith(iso)) {
      continue;
    }
    if (punch.checkIn.trim().isNotEmpty) {
      checkedIn ??=
          attendanceClockOn(day, punch.checkIn) ??
          DateTime(day.year, day.month, day.day);
    }
    if (punch.checkOut.trim().isNotEmpty) {
      checkedOut ??=
          attendanceClockOn(day, punch.checkOut) ??
          DateTime(day.year, day.month, day.day);
    }
  }
  if (today != null && today.punchOut) {
    final DateTime? punchedAt = today.punchedAt;
    checkedIn ??= punchedAt != null && formatIsoDate(punchedAt) == iso
        ? punchedAt
        : DateTime(day.year, day.month, day.day);
  }
  if (checkedOut != null) {
    checkedIn ??= checkedOut;
  }
  return AttendanceDay(checkedIn: checkedIn, checkedOut: checkedOut);
}

/// Keeps the later of two same-day states. A completed day stays completed.
AttendanceDay mergeAttendanceDay(AttendanceDay current, AttendanceDay next) {
  final DateTime? checkedOut = current.checkedOut ?? next.checkedOut;
  final DateTime? checkedIn = current.checkedIn ?? next.checkedIn ?? checkedOut;
  return AttendanceDay(checkedIn: checkedIn, checkedOut: checkedOut);
}

/// Registry duplicate text when today's punch is already stored.
enum AttendanceDuplicate { none, punchedIn, punchedOut }

AttendanceDuplicate attendanceDuplicate(String message) {
  final String text = message.trim().toLowerCase();
  if (text.contains('already punched out')) {
    return AttendanceDuplicate.punchedOut;
  }
  if (text.contains('already punched in')) {
    return AttendanceDuplicate.punchedIn;
  }
  return AttendanceDuplicate.none;
}

/// True for a registry place code such as `ET04` or `41006888010`.
bool registryPlaceCode(String value) => _isPlaceCode(value);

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

/// Place codes on `GET /v1/da-services/profile/my_profile`.
AttendancePlace attendancePlaceFromOwnProfile(Map<String, Object?>? json) {
  final Map<String, Object?> data =
      _map(json?['data']) ?? json ?? <String, Object?>{};
  final Map<String, Object?> profile = _map(data['profile']) ?? data;
  return AttendancePlace(
    region: _placeField(profile, <String>['region', 'region_code']),
    zone: _placeField(profile, <String>['zone', 'zone_code']),
    woreda: _placeField(profile, <String>['woreda', 'woreda_code']),
    kebele: _placeField(profile, <String>['kebele', 'kebele_code']),
  );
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

/// Completed rows whose `visit_type` matches [visitType].
/// The visits list ignores a `visit_type` query, so the home counts read the rows.
int completedVisitTypeCount(Map<String, Object?>? json, String visitType) {
  int count = 0;
  for (final Object? row in _list(json?['data'])) {
    final Map<String, Object?>? visit = _map(row);
    if ((_text(visit?['visit_type']) ?? '') == visitType) {
      count += 1;
    }
  }
  return count;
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
    this.woreda = '',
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
  final String woreda;

  DaVisit withKebele(String kebele) {
    return DaVisit(
      name: name,
      farmerId: farmerId,
      farmerName: farmerName,
      kebele: kebele,
      purpose: purpose,
      crop: crop,
      uiStatus: uiStatus,
      plannerStatus: plannerStatus,
      physicalStatus: physicalStatus,
      scheduledAt: scheduledAt,
      regId: regId,
      confirmation: confirmation,
      latitude: latitude,
      longitude: longitude,
      woreda: woreda,
    );
  }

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
    required this.overdue,
    required this.completed,
    required this.missed,
    required this.onTimePercent,
  });

  final int planned;
  final int overdue;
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
    this.advisoryQa = const <VisitAdvisoryQa>[],
  });

  DaVisitDetail withKebele(String kebele) {
    return DaVisitDetail(
      name: name,
      farmerId: farmerId,
      kebele: kebele,
      woreda: woreda,
      region: region,
      purpose: purpose,
      priority: priority,
      visitType: visitType,
      durationMin: durationMin,
      scheduledAt: scheduledAt,
      daId: daId,
      farmerName: farmerName,
      plotRef: plotRef,
      physicalStatus: physicalStatus,
      uiStatus: uiStatus,
      plannerStatus: plannerStatus,
      latitude: latitude,
      longitude: longitude,
      outcome: outcome,
      nextActionType: nextActionType,
      nextActionDate: nextActionDate,
      timeline: timeline,
      advisoryQa: advisoryQa,
    );
  }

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
  final List<VisitAdvisoryQa> advisoryQa;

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
    kebele: _text(data['kebele_name']) ?? _text(data['kebele']) ?? '',
    woreda: _text(data['woreda']) ?? '',
    region: _text(data['region']) ?? '',
    purpose: _text(data['purpose']) ?? '',
    priority: _text(data['priority']) ?? '',
    visitType: _text(data['visit_type']) ?? '',
    durationMin: _int(data['duration_min']),
    scheduledAt: _scheduledAt(data),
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
    advisoryQa: visitAdvisoryFrom(data['advisory_qa']),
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
          woreda: _text(row['woreda']) ?? '',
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
          scheduledAt: _scheduledAt(row),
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
            scheduledAt: _scheduledAt(row),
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
    scheduledAt: _scheduledAt(data),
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
  int overdue = 0;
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
    } else if (planner == 'overdue' || ui == 'overdue') {
      overdue += 1;
    } else if (ui == 'planned' || physical == 'planned') {
      planned += 1;
    }
  }
  return VisitCounts(
    planned: planned,
    overdue: overdue,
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
    this.status = '',
    this.foundationalId = '',
    this.photoUrl = '',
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

  /// Registry status, such as `Active` or `Inactive`. Empty counts as active.
  final String status;

  /// Fayda FAN or FIN from `foundational_id`.
  final String foundationalId;

  /// Signed photo link from `record_image_url`. Empty when there is none.
  final String photoUrl;

  /// Same rule as [FarmerRegistryProfile.active]: empty, active, or approved.
  bool get active {
    final String state = status.toLowerCase();
    return state.isEmpty || state == 'active' || state == 'approved';
  }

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
    this.photoUrl = '',
    this.totalPlots = 0,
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
  final String photoUrl;
  final int totalPlots;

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

/// Farmer and plot records from `GET .../land_details`.
class FarmerLandDetails {
  const FarmerLandDetails({
    required this.regId,
    required this.name,
    required this.kebele,
    required this.phone,
    required this.landHectares,
    required this.heads,
    required this.regionCode,
    required this.zoneCode,
    required this.woredaCode,
    required this.kebeleCode,
    required this.plots,
    this.region = '',
    this.zone = '',
    this.woreda = '',
  });

  final String regId;
  final String name;
  final String kebele;
  final String phone;
  final double landHectares;
  final int heads;
  final String regionCode;
  final String zoneCode;
  final String woredaCode;
  final String kebeleCode;
  final List<LandPlot> plots;
  final String region;
  final String zone;
  final String woreda;

  bool get hasPlot => plots.isNotEmpty;

  bool get hasLocationCodes =>
      regionCode.isNotEmpty &&
      zoneCode.isNotEmpty &&
      woredaCode.isNotEmpty &&
      kebeleCode.isNotEmpty;

  FarmerLandDetails copyWith({
    String? regionCode,
    String? zoneCode,
    String? woredaCode,
    String? kebeleCode,
  }) {
    return FarmerLandDetails(
      regId: regId,
      name: name,
      kebele: kebele,
      phone: phone,
      landHectares: landHectares,
      heads: heads,
      regionCode: regionCode ?? this.regionCode,
      zoneCode: zoneCode ?? this.zoneCode,
      woredaCode: woredaCode ?? this.woredaCode,
      kebeleCode: kebeleCode ?? this.kebeleCode,
      plots: plots,
      region: region,
      zone: zone,
      woreda: woreda,
    );
  }
}

/// One registered plot. Missing GPS still leaves the plot plannable.
class LandPlot {
  const LandPlot({
    required this.plotRef,
    required this.name,
    this.latitude,
    this.longitude,
  });

  final String plotRef;
  final String name;
  final double? latitude;
  final double? longitude;

  bool get hasGps => latitude != null && longitude != null;
}

class FarmerVisitRecord {
  const FarmerVisitRecord({
    required this.visitType,
    required this.status,
    required this.outcome,
    required this.scheduledAt,
    this.id = '',
    this.purpose = '',
  });

  final String visitType;
  final String status;
  final String outcome;
  final String scheduledAt;
  final String id;
  final String purpose;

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
    this.fayda = '',
    this.daName = '',
    this.daMobile = '',
    this.supervisor = '',
    this.supervisorMobile = '',
    this.region = '',
    this.zone = '',
    this.woreda = '',
    this.kebele = '',
    this.latitude = '',
    this.longitude = '',
    this.animals = const <FarmerLivestockRecord>[],
    this.health = const <FarmerLivestockRecord>[],
    this.vaccinations = const <FarmerLivestockRecord>[],
    this.breeding = const <FarmerLivestockRecord>[],
    this.vital = const <FarmerLivestockRecord>[],
    this.retagging = const <FarmerLivestockRecord>[],
    this.isRecord = false,
  });

  /// An approved registry record, so [id] is a livestock ID.
  final bool isRecord;

  final String id;
  final String status;
  final int headCount;
  final String fayda;
  final String daName;
  final String daMobile;
  final String supervisor;
  final String supervisorMobile;
  final String region;
  final String zone;
  final String woreda;
  final String kebele;
  final String latitude;
  final String longitude;
  final List<FarmerLivestockRecord> animals;
  final List<FarmerLivestockRecord> health;
  final List<FarmerLivestockRecord> vaccinations;
  final List<FarmerLivestockRecord> breeding;
  final List<FarmerLivestockRecord> vital;
  final List<FarmerLivestockRecord> retagging;
}

/// Fields of the Ear Tag Replacement card on the farmer profile.
const List<(String, String)> livestockRetaggingFields = <(String, String)>[
  ('ear_tag_id', 'Old Ear Tag'),
  ('species', 'Species'),
  ('new_ear_tag_id', 'New Ear Tag'),
  ('reason', 'Reason for Replacement'),
  ('retag_date', 'Date of Retagging'),
  ('approving_officer', 'Approving Officer'),
  ('justification', 'Justification Notes'),
  ('created_at', 'Applied On'),
];

const String _livestockRetaggingSection =
    'livestock_retagging_details_section_01';

/// One livestock, health, vaccination, breeding, or vital row.
class FarmerLivestockRecord {
  const FarmerLivestockRecord({required this.title, required this.fields});

  final String title;
  final List<({String label, String value})> fields;
}

class VisitAdvisoryQa {
  const VisitAdvisoryQa({required this.question, required this.answer});

  final String question;
  final String answer;
}

class FarmerDocument {
  const FarmerDocument({
    required this.name,
    required this.kind,
    this.when = '',
    this.reference = '',
  });

  final String name;
  final String kind;
  final String when;

  /// Visit ID or grievance ticket the document belongs to.
  final String reference;
}

class FarmerAdvisoryItem {
  const FarmerAdvisoryItem({
    required this.question,
    required this.answer,
    this.askedAt = '',
    this.updatedAt = '',
  });

  final String question;
  final String answer;
  final String askedAt;
  final String updatedAt;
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
    this.telegramNumber = '',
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
  final String telegramNumber;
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

  /// Rows shown under Certificates & documents.
  ///
  /// A qualification with no uploaded file is still listed by its education
  /// level, such as Diploma, so that row counts here too.
  int get certificateCount {
    var count = 0;
    for (final DaQualification item in qualifications) {
      if (item.certificates.isNotEmpty) {
        count += item.certificates.length;
      } else if (item.educationLevel.trim().isNotEmpty) {
        count += 1;
      }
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

/// True for a ticket an officer confirmed as a duplicate: its status is
/// `Duplicate` or it names a main ticket. New evidence goes on the main ticket.
///
/// `possible_duplicate_of` is only a suggestion and does not count.
bool isDuplicateGrievance({
  required String status,
  required String duplicateOf,
}) {
  return duplicateOf.trim().isNotEmpty ||
      status.trim().toLowerCase() == 'duplicate';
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
    this.kebele = '',
    this.crop = '',
    this.duplicateOf = '',
    this.farmerId = '',
    this.anonymous = false,
  });

  /// A ticket known by its number only, such as the main ticket of a duplicate.
  const DaGrievanceTicket.numbered(String ticketId)
    : this(
        ticketId: ticketId,
        subject: '',
        category: '',
        complainant: '',
        location: '',
        status: '',
        createdAt: '',
      );

  final String ticketId;
  final String subject;
  final String category;
  final String complainant;
  final String location;
  final String status;
  final String createdAt;
  final String kebele;
  final String crop;

  /// Main ticket number when an officer confirmed this as a duplicate.
  final String duplicateOf;

  bool get isDuplicate =>
      isDuplicateGrievance(status: status, duplicateOf: duplicateOf);

  /// Registry id of the farmer the ticket was raised for, such as `FR-792…`.
  final String farmerId;

  /// Submitted anonymously, so the farmer's name is not looked up.
  final bool anonymous;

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
    this.duplicateOf = '',
    this.description = '',
    this.resolution = '',
    this.resolvedAt = '',
    this.assignedTo = '',
  });

  final String description;

  /// Officer's resolution text. Empty until one is recorded.
  final String resolution;
  final String resolvedAt;
  final String assignedTo;

  /// Original ticket number when an officer confirmed this as a duplicate.
  final String duplicateOf;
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

String grievanceOptionKey(String value) =>
    value.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();

List<String> uniqueGrievanceOptions(Iterable<String> values) {
  final Set<String> seen = <String>{};
  return <String>[
    for (final String value in values)
      if (seen.add(grievanceOptionKey(value))) value,
  ];
}

List<T> _uniqueGrievanceItems<T>(
  Iterable<T> items,
  Object Function(T item) key,
) {
  final Set<Object> seen = <Object>{};
  return <T>[
    for (final T item in items)
      if (seen.add(key(item))) item,
  ];
}

class DaGrievanceCategoryOption {
  const DaGrievanceCategoryOption({
    required this.code,
    required this.label,
    required this.subcategories,
    this.preferred = false,
    this.aliases = const <String>[],
    this.typeCategories = const <String, String>{},
  });

  final String code;
  final String label;
  final List<String> subcategories;
  final bool preferred;

  /// Other spellings of this category returned by the registry.
  final List<String> aliases;

  /// The registry category to which each merged type belongs.
  final Map<String, String> typeCategories;

  String categoryForType(String type) => typeCategories[type] ?? label;
}

class DaGrievanceOptions {
  const DaGrievanceOptions({
    required this.submitterTypes,
    required this.categories,
    this.minDescriptionLength = 20,
  });

  /// Shortest description the registry accepts.
  final int minDescriptionLength;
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

  /// Only a file that passed the virus scan can be opened.
  bool get isReady => scanStatus.trim().toLowerCase() == 'clean';

  bool get isInfected => scanStatus.trim().toLowerCase() == 'infected';
}

/// Attachment list. The registry returns `data` as a list, which may be empty.
List<DaGrievanceAttachment> grievanceAttachmentsFromResponse(
  Map<String, Object?>? json,
) {
  return _uniqueGrievanceItems(
    _grievanceAttachmentsFromResponse(json),
    (DaGrievanceAttachment file) => file.id.trim(),
  );
}

List<DaGrievanceAttachment> _grievanceAttachmentsFromResponse(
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
  return _uniqueGrievanceItems(
    _grievancesFromResponse(json),
    (DaGrievanceTicket ticket) => ticket.ticketId.trim(),
  );
}

List<DaGrievanceTicket> _grievancesFromResponse(Map<String, Object?>? json) {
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
                _text(ticket['grievance_type']) ??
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
            location:
                _text(ticket['location']) ??
                _text(ticket['administrative_unit']) ??
                _text(_map(ticket['administrative_hierarchy'])?['kebele']) ??
                _text(_map(ticket['administrative_hierarchy'])?['woreda']) ??
                '',
            status: _text(ticket['status']) ?? '',
            createdAt:
                _text(ticket['submitted_on']) ??
                _text(ticket['created_at']) ??
                _text(ticket['creation']) ??
                '',
            kebele: _grievanceKebele(ticket),
            crop:
                _text(ticket['crop']) ??
                _text(ticket['crop_name']) ??
                _text(ticket['commodity']) ??
                '',
            duplicateOf: _text(ticket['duplicate_of']) ?? '',
            farmerId:
                _text(ticket['farmer_id']) ??
                _text(_map(ticket['submitter'])?['farmer_id']) ??
                '',
            anonymous: _anonymousGrievance(ticket),
          ),
  ];
}

bool _anonymousGrievance(Map<String, Object?> ticket) {
  final Map<String, Object?>? submitter = _map(ticket['submitter']);
  final Object? flag = ticket['is_anonymous'] ?? submitter?['is_anonymous'];
  if (flag == true || flag == 1 || flag == '1' || flag == 'true') {
    return true;
  }
  final String name =
      _text(ticket['complainant_name']) ??
      _text(ticket['submitter_name']) ??
      _text(submitter?['name']) ??
      '';
  return name.toLowerCase() == 'anonymous submitter';
}

/// Tickets that match the current filters, over every page.
int grievanceTotalFromResponse(Map<String, Object?>? json) {
  final Object? counted = _map(
    _map(json?['data'])?['pagination'],
  )?['total_count'];
  if (counted is num) {
    return counted.toInt();
  }
  final Object? total = _map(json?['meta'])?['total'];
  return total is num ? total.toInt() : grievancesFromResponse(json).length;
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
  return _uniqueGrievanceItems(
    cards,
    (DaGrievanceCard card) => grievanceOptionKey(card.status),
  );
}

/// `data` is one ticket. Null strings are omitted. Without `created_at` or
/// `submitted_on`, the filing date is the `submission` entry of the ticket's
/// timeline or of [events] from the timeline route. `sla_start_at` comes after
/// it because an escalation restarts the SLA.
DaGrievanceDetail? grievanceDetailFromResponse(
  Map<String, Object?>? json, {
  List<DaGrievanceEvent> events = const <DaGrievanceEvent>[],
}) {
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
      _submissionTime(timeline) ??
      _submissionTime(events) ??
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
    duplicateOf: _text(data['duplicate_of']) ?? '',
    description: description,
    resolution: _text(data['resolution']) ?? '',
    resolvedAt: _text(data['resolved_at']) ?? '',
    assignedTo:
        _text(data['assigned_to']) ?? _text(data['assigned_officer']) ?? '',
    submittedAt: submittedAt,
    slaDue: _text(data['sla_due_date']) ?? _text(sla?['sla_due_date']) ?? '',
    timeline: timeline,
    attachments: grievanceAttachmentsFromResponse(<String, Object?>{
      'data': data,
    }),
  );
}

String? _submissionTime(List<DaGrievanceEvent> events) {
  for (final DaGrievanceEvent event in events) {
    if (event.action.toLowerCase() == 'submission' &&
        DateTime.tryParse(event.timestamp) != null) {
      return event.timestamp;
    }
  }
  return null;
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
  return _uniqueGrievanceItems(
    _grievanceEvents(rows),
    (DaGrievanceEvent event) =>
        (event.action, event.actor, event.detail, event.timestamp),
  );
}

List<DaGrievanceEvent> _grievanceEvents(Object? rows) {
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
  final Map<String, DaGrievanceCategoryOption> merged =
      <String, DaGrievanceCategoryOption>{};
  for (final DaGrievanceCategoryOption category in categories) {
    final String key = grievanceOptionKey(category.label);
    final DaGrievanceCategoryOption? existing = merged[key];
    if (existing == null) {
      merged[key] = DaGrievanceCategoryOption(
        code: category.code,
        label: category.label,
        subcategories: uniqueGrievanceOptions(category.subcategories),
        preferred: category.preferred,
      );
      continue;
    }
    final List<String> types = <String>[...existing.subcategories];
    final Map<String, String> typeCategories = <String, String>{
      ...existing.typeCategories,
    };
    final Set<String> seen = <String>{
      for (final String type in types) grievanceOptionKey(type),
    };
    for (final String type in category.subcategories) {
      if (seen.add(grievanceOptionKey(type))) {
        types.add(type);
        typeCategories[type] = category.label;
      }
    }
    merged[key] = DaGrievanceCategoryOption(
      code: existing.code,
      label: existing.label,
      subcategories: types,
      preferred: existing.preferred || category.preferred,
      aliases: <String>{...existing.aliases, category.label}.toList(),
      typeCategories: typeCategories,
    );
  }
  final Object? minimum = data['min_description_length'];
  return DaGrievanceOptions(
    minDescriptionLength: minimum is num ? minimum.toInt() : 20,
    submitterTypes: _uniqueGrievanceItems(
      submitters,
      (DaGrievanceChoice choice) => grievanceOptionKey(choice.label),
    ),
    categories: merged.values.toList(),
  );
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

String _grievanceKebele(Map<String, Object?> ticket) {
  final Map<String, Object?>? hierarchy = _map(
    ticket['administrative_hierarchy'],
  );
  final String? named =
      _text(hierarchy?['kebele']) ??
      _text(ticket['kebele_name']) ??
      _text(ticket['kebele']);
  if (named != null) {
    return named;
  }
  final String location = _text(ticket['location']) ?? '';
  if (location.isEmpty) {
    return '';
  }
  return location.split(',').first.trim();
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
    this.answered = const <String>{},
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

  /// Farmers who already responded, by Farmer ID or internal record id.
  final Set<String> answered;

  bool hasAnswered(RegistryFarmer farmer) =>
      (farmer.regId.isNotEmpty && answered.contains(farmer.regId)) ||
      (farmer.farmerId.isNotEmpty && answered.contains(farmer.farmerId));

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
    answered: <String>{
      for (final Object? item in _list(data['answered']))
        if (_text(item) case final String id) id,
    },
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

/// `14 Dec · 12:54 PM` when a time is present, otherwise `13 Dec`.
String assignmentActivityWhen(String raw) {
  final Match? date = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2}))?',
  ).firstMatch(raw.trim());
  if (date == null) {
    return raw.trim();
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
    return raw.trim();
  }
  final String day = '${int.parse(date.group(3)!)} ${months[month - 1]}';
  final String? hourText = date.group(4);
  final String? minuteText = date.group(5);
  if (hourText == null || minuteText == null) {
    return day;
  }
  final int hour = int.parse(hourText);
  final int minute = int.parse(minuteText);
  if (hour > 23 || minute > 59) {
    return day;
  }
  final int hour12 = hour % 12 == 0 ? 12 : hour % 12;
  final String period = hour >= 12 ? 'PM' : 'AM';
  return '$day · ${hour12.toString().padLeft(2, '0')}:'
      '${minute.toString().padLeft(2, '0')} $period';
}

/// Sort key for an assignment activity timestamp. Missing dates sort last.
DateTime? assignmentActivityAt(String raw) {
  final Match? date = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?',
  ).firstMatch(raw.trim());
  if (date == null) {
    return null;
  }
  return DateTime(
    int.parse(date.group(1)!),
    int.parse(date.group(2)!),
    int.parse(date.group(3)!),
    date.group(4) == null ? 0 : int.parse(date.group(4)!),
    date.group(5) == null ? 0 : int.parse(date.group(5)!),
    date.group(6) == null ? 0 : int.parse(date.group(6)!),
  );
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
    this.kebeleName = '',
    this.woredaName = '',
    this.region = '',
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
  final String kebeleName;
  final String woredaName;
  final String region;

  bool get isActive {
    final String statusText = status.trim().toLowerCase();
    final String assignmentText = assignmentStatus.trim().toLowerCase();
    return statusText == 'active' ||
        assignmentText == 'effective' ||
        assignmentText == 'active';
  }
}

class DaDirectoryAgent {
  const DaDirectoryAgent({
    required this.daId,
    required this.designation,
    required this.farmerCount,
    required this.fullName,
    required this.kebele,
    required this.name,
    required this.user,
    required this.region,
    required this.woreda,
    required this.zone,
    required this.specialisation,
    required this.mobileNumber,
    required this.faydaId,
    required this.isGroup,
  });

  final String daId;
  final String designation;
  final int farmerCount;
  final String fullName;
  final String kebele;
  final String name;
  final String user;
  final String region;
  final String woreda;
  final String zone;
  final String specialisation;
  final String mobileNumber;
  final String faydaId;
  final bool isGroup;

  /// IAM id used by farmer-assignments. Prefers `user`, then `name`.
  String get agentUser {
    if (user.isNotEmpty) {
      return user;
    }
    return name;
  }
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
    kebele: _placeText(data['kebele']),
    status: _text(data['status']) ?? '',
    woreda: _placeText(data['woreda']),
    kebeleName: _placeText(data['kebele_name'] ?? data['kebeleName']),
    woredaName: _placeText(data['woreda_name'] ?? data['woredaName']),
    region: _placeText(data['region']),
  );
}

List<DaDirectoryAgent> daAgentsFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['agents'] ?? _map(data)?['items'] ?? _map(data)?['data'];
  if (rows is! List) {
    return const <DaDirectoryAgent>[];
  }
  return <DaDirectoryAgent>[
    for (final Object? row in rows)
      if (_directoryAgent(row) case final DaDirectoryAgent agent) agent,
  ];
}

DaDirectoryAgent? _directoryAgent(Object? row) {
  final Map<String, Object?>? data = _map(row);
  if (data == null) {
    return null;
  }
  final String daId = _text(data['da_id']) ?? '';
  final String fullName = _text(data['full_name']) ?? '';
  final String user = _text(data['user']) ?? '';
  final String name = _text(data['name']) ?? '';
  if (daId.isEmpty && fullName.isEmpty && user.isEmpty && name.isEmpty) {
    return null;
  }
  return DaDirectoryAgent(
    daId: daId,
    designation: _text(data['designation']) ?? '',
    farmerCount: _int(data['farmer_count']),
    fullName: fullName,
    kebele: _placeText(data['kebele']),
    name: name,
    user: user,
    region: _placeText(data['region']),
    woreda: _placeText(data['woreda']),
    zone: _placeText(data['zone']),
    specialisation: _placeText(data['specialisation']),
    mobileNumber: _text(data['mobile_number']) ?? '',
    faydaId: _text(data['fayda_id']) ?? '',
    isGroup: data['is_group'] == true,
  );
}

/// Match the signed-in agent on `user` / `name`, then `da_id`, then full name.
DaDirectoryAgent? currentDaAgent({
  required List<DaDirectoryAgent> agents,
  required String userId,
  required String daId,
  required String fullName,
}) {
  final String user = userId.trim();
  if (user.isNotEmpty) {
    for (final DaDirectoryAgent agent in agents) {
      if (agent.user == user || agent.name == user) {
        return agent;
      }
    }
  }
  final String id = daId.trim();
  if (id.isNotEmpty) {
    for (final DaDirectoryAgent agent in agents) {
      if (agent.daId == id) {
        return agent;
      }
    }
  }
  final String name = fullName.trim().toLowerCase();
  if (name.isNotEmpty) {
    for (final DaDirectoryAgent agent in agents) {
      if (agent.fullName.toLowerCase() == name) {
        return agent;
      }
    }
  }
  return null;
}

bool assignmentBelongsToAgent(
  DaKebeleAssignment assignment, {
  required String userId,
  required String daId,
  required String fullName,
  String agentName = '',
}) {
  final String user = userId.trim();
  final String id = daId.trim();
  final String name = fullName.trim().toLowerCase();
  final String directoryName = agentName.trim().toLowerCase();
  if (user.isNotEmpty && assignment.agent == user) {
    return true;
  }
  if (id.isNotEmpty && assignment.daId == id) {
    return true;
  }
  final String assigned = assignment.agent.trim().toLowerCase();
  if (name.isNotEmpty && assigned == name) {
    return true;
  }
  if (directoryName.isNotEmpty && assigned == directoryName) {
    return true;
  }
  return user.isEmpty && id.isEmpty && name.isEmpty;
}

String _placeText(Object? value) {
  final String? label = _label(value);
  if (label != null) {
    return label;
  }
  if (value is List) {
    for (final Object? item in value) {
      final String? text = _label(item);
      if (text != null) {
        return text;
      }
    }
  }
  return '';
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

/// Registry id posted as `farmer_id` when linking a model farmer.
///
/// The add call expects an `FR-` id. A farmer with no registration id is
/// left out.
String modelFarmerRecordId(RegistryFarmer farmer) {
  final String regId = farmer.regId.trim();
  if (regId.startsWith('FR-')) {
    return regId;
  }
  final String farmerId = farmer.farmerId.trim();
  if (farmerId.startsWith('FR-')) {
    return farmerId;
  }
  return '';
}

bool _isPlaceCode(String value) {
  return RegExp(r'^(ET\d+|\d{6,})$').hasMatch(value.trim());
}

bool _hasPunchPlace(AttendancePlace place) {
  return place.region.isNotEmpty &&
      place.zone.isNotEmpty &&
      place.woreda.isNotEmpty &&
      place.kebele.isNotEmpty;
}

AttendancePlace _codesOnly(AttendancePlace place) {
  String code(String value) => _isPlaceCode(value) ? value.trim() : '';
  return AttendancePlace(
    region: code(place.region),
    zone: code(place.zone),
    woreda: code(place.woreda),
    kebele: code(place.kebele),
  );
}

AttendancePlace _mergePlace(AttendancePlace current, AttendancePlace next) {
  final AttendancePlace codes = _codesOnly(next);
  return AttendancePlace(
    region: _firstPlace(<String>[current.region, codes.region]),
    zone: _firstPlace(<String>[current.zone, codes.zone]),
    woreda: _firstPlace(<String>[current.woreda, codes.woreda]),
    kebele: _firstPlace(<String>[current.kebele, codes.kebele]),
  );
}

bool _isRegistryKebele(String value) {
  return RegExp(r'^\d{6,}$').hasMatch(value.trim());
}

String _firstPlaceName(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty && !_isPlaceCode(trimmed)) {
      return trimmed;
    }
  }
  return '';
}

String _firstPlace(List<String> values) {
  for (final String value in values) {
    if (value.trim().isNotEmpty) {
      return value.trim();
    }
  }
  return '';
}

AttendancePlace _placeFromFarmerProfile(Map<String, Object?>? json) {
  final Map<String, Object?> data = _map(json?['data']) ?? <String, Object?>{};
  return AttendancePlace(
    region: _placeField(data, <String>['region_code', 'region', 'region_name']),
    zone: _placeField(data, <String>['zone_code', 'zone', 'zone_name']),
    woreda: _placeField(data, <String>['woreda_code', 'woreda', 'woreda_name']),
    kebele: _placeField(data, <String>['kebele_code', 'kebele', 'kebele_name']),
  );
}

AttendancePlace _placeFromMe(Map<String, Object?>? json) {
  final Map<String, Object?> data =
      _map(json?['data']) ?? json ?? <String, Object?>{};
  return AttendancePlace(
    region: _placeField(data, <String>['region', 'region_code', 'region_name']),
    zone: _placeField(data, <String>['zone', 'zone_code', 'zone_name']),
    woreda: _placeField(data, <String>['woreda', 'woreda_code', 'woreda_name']),
    kebele: _placeField(data, <String>['kebele', 'kebele_code', 'kebele_name']),
  );
}

AttendancePlace _placeNamesFromMe(Map<String, Object?>? json) {
  final Map<String, Object?> data =
      _map(json?['data']) ?? json ?? <String, Object?>{};
  return AttendancePlace(
    region: _placeNameField(data, <String>['region', 'region_name']),
    zone: _placeNameField(data, <String>['zone', 'zone_name']),
    woreda: _placeNameField(data, <String>['woreda', 'woreda_name']),
    kebele: _placeNameField(data, <String>['kebele', 'kebele_name']),
  );
}

String _placeNameField(Map<String, Object?> data, List<String> keys) {
  for (final String key in keys) {
    final Object? value = data[key];
    final Map<String, Object?>? map = _map(value);
    if (map != null) {
      final String name = _text(map['name']) ?? _text(map['label']) ?? '';
      if (name.isNotEmpty) {
        return name;
      }
      continue;
    }
    final String? text = _text(value);
    if (text != null && text.isNotEmpty && !_isPlaceCode(text)) {
      return text;
    }
  }
  return '';
}

String _registryKebeleFromCatalog(List<MasterValue> rows, String label) {
  final String key = label.trim().toLowerCase();
  if (key.isEmpty) {
    return '';
  }
  final List<MasterValue> matches = <MasterValue>[
    for (final MasterValue row in rows)
      if (row.name.trim().toLowerCase() == key ||
          row.code.trim().toLowerCase() == key ||
          row.id.trim().toLowerCase() == key)
        row,
  ];
  for (final MasterValue row in matches) {
    if (_isRegistryKebele(row.code)) {
      return row.code.trim();
    }
    if (_isRegistryKebele(row.id)) {
      return row.id.trim();
    }
  }
  return _masterCode(_masterMatch(matches, label));
}

class _SignedInPlace {
  const _SignedInPlace({required this.codes, required this.names});

  final AttendancePlace codes;
  final AttendancePlace names;
}

String _placeField(Map<String, Object?> data, List<String> keys) {
  for (final String key in keys) {
    final Object? value = data[key];
    final Map<String, Object?>? map = _map(value);
    if (map != null) {
      final String code =
          _text(map['id']) ?? _text(map['code']) ?? _text(map['name']) ?? '';
      if (code.isNotEmpty) {
        return code;
      }
      continue;
    }
    final String? text = _text(value);
    if (text != null && text.isNotEmpty) {
      return text;
    }
  }
  return '';
}

/// Farmer ids the add call skipped because they were already in the segment.
List<String> skippedBeneficiaryIds(Map<String, Object?>? json) {
  return _beneficiaryIds(json, 'skipped');
}

/// Farmer ids the add call created in the segment.
List<String> createdBeneficiaryIds(Map<String, Object?>? json) {
  return _beneficiaryIds(json, 'created');
}

/// True when the add call created nobody and the backend said they were already added.
bool modelFarmerAlreadyAdded(Map<String, Object?>? json) {
  if (createdBeneficiaryIds(json).isNotEmpty) {
    return false;
  }
  final String message = farmerBeneficiaryMessage(json)?.toLowerCase() ?? '';
  final RegExpMatch? created = RegExp(r'(\d+)\s+farmer beneficiaries created')
      .firstMatch(message);
  if (created != null && int.parse(created.group(1)!) > 0) {
    return false;
  }
  if (skippedBeneficiaryIds(json).isNotEmpty) {
    return true;
  }
  if (created != null && int.parse(created.group(1)!) == 0) {
    return true;
  }
  return message.contains('already added') ||
      message.contains('already in the segment') ||
      message.contains('package is already');
}

List<String> _beneficiaryIds(Map<String, Object?>? json, String key) {
  final Object? data = json?['data'];
  final Object? value = data is Map ? data[key] : json?[key];
  if (value is! List) {
    return const <String>[];
  }
  return <String>[
    for (final Object? item in value)
      if (item is String && item.trim().isNotEmpty) item.trim(),
  ];
}

/// Success-body message from the farmer-beneficiaries add call.
String? farmerBeneficiaryMessage(Map<String, Object?>? json) {
  final Object? message = json?['message'];
  if (message is String && message.trim().isNotEmpty) {
    return message.trim();
  }
  return null;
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

class BroadcastEvidence {
  const BroadcastEvidence({required this.documentId, required this.fileName});

  final String documentId;
  final String fileName;
}

class RegistryNotice {
  const RegistryNotice({
    required this.id,
    required this.title,
    required this.body,
    required this.kind,
    required this.read,
    required this.at,
    this.source = '',
    this.recipientGroup = '',
    this.channels = const <String>[],
    this.recipients = 0,
    this.kebele = '',
    this.woreda = '',
    this.zone = '',
    this.region = '',
    this.evidence = const <BroadcastEvidence>[],
    this.sentByMe = false,
    this.notificationId = '',
    this.referenceName = '',
  });

  final String id;
  final String title;
  final String body;
  final String kind;
  final bool read;
  final String at;
  final String source;
  final String recipientGroup;
  final List<String> channels;
  final int recipients;
  final String kebele;
  final String woreda;
  final String zone;
  final String region;
  final List<BroadcastEvidence> evidence;
  final bool sentByMe;
  final String notificationId;
  final String referenceName;

  RegistryNotice copyWith({
    String? body,
    bool? read,
    String? at,
    String? source,
    String? recipientGroup,
    List<String>? channels,
    int? recipients,
    String? kebele,
    String? woreda,
    String? zone,
    String? region,
    List<BroadcastEvidence>? evidence,
    bool? sentByMe,
    String? notificationId,
    String? referenceName,
  }) {
    return RegistryNotice(
      id: id,
      title: title,
      body: body ?? this.body,
      kind: kind,
      read: read ?? this.read,
      at: at ?? this.at,
      source: source ?? this.source,
      recipientGroup: recipientGroup ?? this.recipientGroup,
      channels: channels ?? this.channels,
      recipients: recipients ?? this.recipients,
      kebele: kebele ?? this.kebele,
      woreda: woreda ?? this.woreda,
      zone: zone ?? this.zone,
      region: region ?? this.region,
      evidence: evidence ?? this.evidence,
      sentByMe: sentByMe ?? this.sentByMe,
      notificationId: notificationId ?? this.notificationId,
      referenceName: referenceName ?? this.referenceName,
    );
  }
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

/// Rows from `GET /v1/da-services/broadcasts`. A missing body stays blank.
List<RegistryNotice> broadcastsFromResponse(Map<String, Object?>? json) {
  return <RegistryNotice>[
    for (final Object? row in _list(json?['data']))
      if (_map(row) case final Map<String, Object?> item)
        if (_broadcastNotice(item) case final RegistryNotice notice) notice,
  ];
}

/// `meta.total` from the broadcasts list. Missing metadata uses the row count.
int broadcastsTotalFromResponse(Map<String, Object?>? json) {
  final int total = _int(_map(json?['meta'])?['total']);
  if (total > 0) {
    return total;
  }
  return broadcastsFromResponse(json).length;
}

RegistryNotice? _broadcastNotice(Map<String, Object?> item) {
  final String id = _text(item['id']) ?? _text(item['broadcast_id']) ?? '';
  final String title = _text(item['title']) ?? '';
  if (id.isEmpty || title.isEmpty) {
    return null;
  }
  return RegistryNotice(
    id: id,
    title: title,
    body: _text(item['body']) ?? '',
    kind: 'Broadcast',
    read: item['read'] == true,
    at: _text(item['at']) ?? '',
    source: _text(item['source']) ?? '',
    recipientGroup: _text(item['recipient_group']) ?? '',
    channels: _stringList(item['channels']),
    recipients: _int(item['recipients']),
    kebele: _text(item['kebele']) ?? '',
    woreda: _text(item['woreda']) ?? '',
    zone: _text(item['zone']) ?? '',
    region: _text(item['region']) ?? '',
    evidence: _broadcastEvidence(item['evidence']),
    sentByMe: item['sent_by_me'] == true,
    notificationId: _text(item['notification_id']) ?? '',
    referenceName: _text(item['broadcast_id']) ?? id,
  );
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
    source: _text(item['source']) ?? '',
    evidence: _broadcastEvidence(item['evidence']),
    notificationId: id,
    referenceName: _text(item['reference_name']) ?? '',
  );
}

List<String> _stringList(Object? value) {
  if (value is List) {
    return <String>[
      for (final Object? item in value)
        if (_text(item) case final String text) text,
    ];
  }
  final String? text = _text(value);
  if (text == null) {
    return const <String>[];
  }
  if (text.startsWith('[')) {
    try {
      final Object? decoded = jsonDecode(text);
      if (decoded is List) {
        return _stringList(decoded);
      }
    } on Object {
      return <String>[text];
    }
  }
  return <String>[text];
}

List<BroadcastEvidence> _broadcastEvidence(Object? value) {
  return <BroadcastEvidence>[
    for (final Object? row in _list(value))
      if (_map(row) case final Map<String, Object?> item)
        if ((_text(item['document_id']) ?? _text(item['id']) ?? '')
            case final String documentId)
          if (documentId.isNotEmpty)
            BroadcastEvidence(
              documentId: documentId,
              fileName:
                  _text(item['file_name']) ?? _text(item['name']) ?? documentId,
            ),
  ];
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
    this.attributes = const <String, Object?>{},
  });

  final String id;
  final String code;
  final String name;
  final String parent;
  final String fieldName;
  final Map<String, Object?> attributes;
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
            attributes: _map(item['attributes']) ?? const <String, Object?>{},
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
  final Object? data = json?['data'];
  return _advisorFrom(data) ??
      _advisorFrom(_map(data)?['advisor']) ??
      _advisorFrom(json);
}

DaExpert? _advisorFrom(Object? row) {
  if (_map(row) case final Map<String, Object?> advisor) {
    final String name = _firstAdvisorText(advisor, const <String>[
      'full_name',
      'name',
      'advisor_id',
      'da_id',
      'id',
    ]);
    if (name.isEmpty) {
      return null;
    }
    return DaExpert(
      daId: _firstAdvisorText(advisor, const <String>[
        'advisor_id',
        'da_id',
        'id',
      ]),
      fullName: name,
      email: _advisorText(advisor['email']),
      phone: _advisorText(advisor['phone']),
      specialisation: _firstAdvisorText(advisor, const <String>[
        'expertise',
        'specialisation',
        'specialization',
      ]),
      activeStatus: _firstAdvisorText(advisor, const <String>[
        'status',
        'active_status',
      ]),
      region: _firstAdvisorText(advisor, const <String>[
        'region',
        'region_name',
      ]),
      zone: _firstAdvisorText(advisor, const <String>['zone', 'zone_name']),
      woreda: _firstAdvisorText(advisor, const <String>[
        'woreda',
        'woreda_name',
      ]),
      kebele: _firstAdvisorText(advisor, const <String>[
        'kebele',
        'kebele_name',
      ]),
      language: _advisorText(advisor['language']),
      unit: _firstAdvisorText(advisor, const <String>[
        'unit',
        'moa_unit',
        'directorate',
      ]),
      updatedAt: _firstAdvisorText(advisor, const <String>[
        'updated_at',
        'updatedAt',
      ]),
      availability: _advisorText(advisor['availability']),
    );
  }
  return null;
}

String _firstAdvisorText(Map<String, Object?> advisor, List<String> keys) {
  for (final String key in keys) {
    final String text = _advisorText(advisor[key]);
    if (text.isNotEmpty) {
      return text;
    }
  }
  return '';
}

/// Advisor values arrive as text, and a few registry fields arrive as a list
/// or a named place object.
String _advisorText(Object? value) {
  if (value is String) {
    return value.trim();
  }
  if (value is num) {
    return value.toString();
  }
  if (value is List) {
    return <String>[
      for (final Object? item in value)
        if (_advisorText(item).isNotEmpty) _advisorText(item),
    ].join(', ');
  }
  return _label(value) ?? '';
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

String _eligibility(Object? value) {
  final String? text = _text(value);
  if (text != null) {
    return text;
  }
  if (value is List) {
    return <String>[
      for (final Object? item in value)
        if (_text(item) case final String line) line,
    ].join('\n');
  }
  return '';
}

BeneficiarySegment? _segment(Map<String, Object?> item) {
  final String name = _text(item['name']) ?? '';
  final String title = _text(item['title']) ?? '';
  if (name.isEmpty && title.isEmpty) {
    return null;
  }
  return BeneficiarySegment(
    name: name,
    title: title,
    shortDesc: _text(item['short_desc']) ?? '',
    longDesc: _text(item['long_desc']) ?? '',
    farmerCount: _int(item['farmer_beneficiary_count']),
    eligibility: _eligibility(item['eligibility_criteria']),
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
  final List<RegistryFarmer> farmers = <RegistryFarmer>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> farmer)
        if (_registryFarmer(farmer) case final RegistryFarmer parsed) parsed,
  ];
  for (final RegistryFarmer farmer in farmers) {
    FarmerPhotoCache.instance.remember(<String>[
      farmer.regId,
      farmer.farmerId,
    ], farmer.photoUrl);
  }
  return farmers;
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
    status:
        _text(farmer['status']) ??
        _text(farmer['verification_state']) ??
        _text(farmer['active_status']) ??
        '',
    foundationalId:
        _text(farmer['foundational_id']) ??
        _text(farmer['fayda_id']) ??
        _text(farmer['fayda_fan_id']) ??
        '',
    photoUrl: _farmerListPhoto(farmer['record_image_url']),
  );
}

String _farmerListPhoto(Object? value) {
  final String url = _text(value) ?? '';
  final Uri? uri = Uri.tryParse(url);
  if (uri == null ||
      uri.host.isEmpty ||
      (uri.scheme != 'https' && uri.scheme != 'http')) {
    return '';
  }
  return url;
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

/// Profile header from `GET /farmers/{id}/details`.
FarmerRegistryProfile? farmerDetailsFromResponse(Map<String, Object?>? json) {
  final Map<String, Object?>? data = _map(json?['data']);
  if (data == null) {
    return null;
  }
  final String name =
      _text(data['record_name']) ??
      <String>[
        _text(data['first_name']) ?? '',
        _text(data['middle_name']) ?? '',
        _text(data['last_name']) ?? '',
      ].where((String part) => part.isNotEmpty).join(' ');
  final String regId =
      _text(data['functional_record_id']) ?? _text(data['reg_id']) ?? '';
  final String farmerId =
      _text(data['internal_record_id']) ?? _text(data['farmer_id']) ?? '';
  if (name.isEmpty && regId.isEmpty && farmerId.isEmpty) {
    return null;
  }
  return FarmerRegistryProfile(
    farmerId: farmerId,
    name: name,
    regId: regId,
    phone: _text(data['primary_phone_number']) ?? _text(data['phone']) ?? '',
    email: _text(data['email']) ?? '',
    kebele: _text(data['kebele_name']) ?? _text(data['kebele']) ?? '',
    woreda: _text(data['woreda_name']) ?? _text(data['woreda']) ?? '',
    region: _text(data['region_name']) ?? _text(data['region']) ?? '',
    totalLandArea: _double(data['total_land_area']),
    lastVisitDate: _text(data['last_visit_date']) ?? '',
    verificationState:
        _text(data['record_status']) ?? _text(data['verification_state']) ?? '',
    photoUrl: _text(data['record_image_url']) ?? '',
    totalPlots: _int(data['total_plots']),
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

/// Raw plot records from the holdings shown on the farmer detail page.
List<Map<String, Object?>> farmerLandRecordsFromResponse(
  Map<String, Object?>? json,
) {
  return <Map<String, Object?>>[
    for (final Map<String, Object?> section in _landSections(json))
      if (section['is_list'] == true) ..._landRecords(section),
  ];
}

/// Raw farmer record from `GET /farmers/{id}/land_details`.
Map<String, Object?> farmerLandSummaryFromResponse(Map<String, Object?>? json) {
  for (final Map<String, Object?> section in _landSections(json)) {
    if (section['is_list'] == true) {
      continue;
    }
    final List<Map<String, Object?>> records = _landRecords(section);
    if (records.isNotEmpty) {
      return records.first;
    }
    if (_looksLikeFarmer(section)) {
      return section;
    }
  }
  return const <String, Object?>{};
}

/// Plot rows from the list section of `GET /farmers/{id}/land_details`.
List<FarmerPlot> farmerPlotsFromLandDetails(Map<String, Object?>? json) {
  final List<FarmerPlot> plots = <FarmerPlot>[];
  for (final Map<String, Object?> section in _landSections(json)) {
    if (section['is_list'] != true) {
      continue;
    }
    for (final Map<String, Object?> plot in _landRecords(section)) {
      plots.add(
        FarmerPlot(
          plot:
              _text(plot['plot']) ??
              _text(plot['name']) ??
              _text(plot['record_name']) ??
              _text(plot['plot_id']) ??
              _text(plot['internal_record_id']) ??
              '',
          landUse:
              _text(plot['land_use']) ??
              _text(plot['landUse']) ??
              _text(plot['current_land_use']) ??
              '',
          area: _plotArea(plot).isNotEmpty
              ? _plotArea(plot)
              : _numberText(plot['land_size']),
          soil:
              _text(plot['soil_fertility']) ??
              _text(plot['soilFertility']) ??
              '',
          kebele:
              _text(plot['kebele']) ??
              _text(plot['land_kebele']) ??
              _text(plot['kebele_name']) ??
              '',
          ownership:
              _text(plot['ownership']) ??
              _text(plot['land_ownership']) ??
              _text(plot['land_ownership_type']) ??
              '',
        ),
      );
    }
  }
  return plots;
}

/// Land details for one farmer. `data` is a list of sections.
FarmerLandDetails farmerLandDetailsFromResponse(Map<String, Object?>? json) {
  final List<Map<String, Object?>> sections = _landSections(json);
  Map<String, Object?> farmer = const <String, Object?>{};
  final List<LandPlot> plots = <LandPlot>[];
  for (final Map<String, Object?> section in sections) {
    final bool listed = section['is_list'] == true;
    final List<Map<String, Object?>> records = _landRecords(section);
    if (listed) {
      for (final Map<String, Object?> record in records) {
        final LandPlot? plot = _landPlot(record);
        if (plot != null) {
          plots.add(plot);
        }
      }
      continue;
    }
    if (farmer.isEmpty && records.isNotEmpty) {
      farmer = records.first;
    } else if (farmer.isEmpty && _looksLikeFarmer(section)) {
      farmer = section;
    }
  }
  return FarmerLandDetails(
    regId:
        _scalar(farmer['functional_record_id']) ??
        _scalar(farmer['reg_id']) ??
        '',
    name:
        _scalar(farmer['record_name']) ?? _scalar(farmer['farmer_name']) ?? '',
    kebele:
        _landPlaceName(farmer, json, 'kebele') ??
        _scalar(farmer['kebele_name']) ??
        _scalar(farmer['kebele']) ??
        '',
    phone:
        _scalar(farmer['primary_phone_number']) ??
        _scalar(farmer['phone']) ??
        '',
    landHectares: _double(
      farmer['total_land_area'] ?? farmer['total_land_hectares'],
    ),
    heads: _int(
      farmer['total_heads'] ??
          farmer['livestock_heads'] ??
          farmer['heads'] ??
          farmer['total_livestock'],
    ),
    regionCode: _landCodeOrWalk(farmer, json, 'region'),
    zoneCode: _landCodeOrWalk(farmer, json, 'zone'),
    woredaCode: _landCodeOrWalk(farmer, json, 'woreda'),
    kebeleCode: _landCodeOrWalk(farmer, json, 'kebele'),
    plots: plots,
    region: _landPlaceName(farmer, json, 'region') ?? '',
    zone: _landPlaceName(farmer, json, 'zone') ?? '',
    woreda: _landPlaceName(farmer, json, 'woreda') ?? '',
  );
}

/// Visit id from a successful `POST /v1/da-services/visits` body.
String visitIdFromResponse(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is String && data.trim().isNotEmpty) {
    return data.trim();
  }
  final Map<String, Object?>? map = _map(data);
  for (final String key in <String>['name', 'visit_id', 'visit_name', 'id']) {
    final String? value = _scalar(map?[key]) ?? _scalar(json?[key]);
    if (value != null && value.isNotEmpty) {
      return value;
    }
  }
  return '';
}

List<Map<String, Object?>> _landSections(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['sections'] ?? _map(data)?['records'];
  if (rows is! List) {
    return const <Map<String, Object?>>[];
  }
  return <Map<String, Object?>>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> section) section,
  ];
}

List<Map<String, Object?>> _landRecords(Map<String, Object?> section) {
  final Object? rows = section['records'] ?? section['data'] ?? section['rows'];
  if (rows is List) {
    return <Map<String, Object?>>[
      for (final Object? row in rows)
        if (_map(row) case final Map<String, Object?> record)
          _flattenLandRecord(record),
    ];
  }
  if (_map(rows) case final Map<String, Object?> record) {
    return <Map<String, Object?>>[_flattenLandRecord(record)];
  }
  if (_looksLikeFarmer(section) ||
      _looksLikePlot(section) ||
      section['fields'] is List) {
    return <Map<String, Object?>>[_flattenLandRecord(section)];
  }
  return const <Map<String, Object?>>[];
}

Map<String, Object?> _flattenLandRecord(Map<String, Object?> record) {
  final Map<String, Object?> flat = Map<String, Object?>.from(record);
  final Object? fields = record['fields'];
  if (fields is! List) {
    return flat;
  }
  for (final Object? item in fields) {
    final Map<String, Object?>? field = _map(item);
    if (field == null) {
      continue;
    }
    final String name =
        _scalar(field['field_name']) ??
        _scalar(field['mnemonic']) ??
        _scalar(field['name']) ??
        '';
    if (name.isEmpty) {
      continue;
    }
    if (!flat.containsKey(name)) {
      flat[name] = field['value'] ?? field['field_value'] ?? field['code'];
    }
    final String? coded = _scalar(
      field['value_id'] ??
          field['code'] ??
          field['field_code'] ??
          field['value_code'],
    );
    if (coded != null &&
        coded.isNotEmpty &&
        !flat.containsKey('${name}_code')) {
      flat['${name}_code'] = coded;
    }
  }
  return flat;
}

bool _looksLikeFarmer(Map<String, Object?> row) {
  return row.containsKey('functional_record_id') ||
      row.containsKey('record_name') ||
      row.containsKey('total_land_area');
}

bool _looksLikePlot(Map<String, Object?> row) {
  return row.containsKey('land_size') ||
      row.containsKey('area_in_hectare') ||
      row.containsKey('current_land_use') ||
      row.containsKey('plot') ||
      row.containsKey('plot_id') ||
      row.containsKey('plot_ref');
}

LandPlot? _landPlot(Map<String, Object?> plot) {
  final String plotRef =
      _scalar(plot['internal_record_id']) ??
      _scalar(plot['plot_ref']) ??
      _scalar(plot['plot_id']) ??
      _scalar(plot['plot']) ??
      '';
  if (plotRef.isEmpty) {
    return null;
  }
  return LandPlot(
    plotRef: plotRef,
    name: _plotDisplayName(plot),
    latitude: _landCoord(plot['latitude'] ?? plot['lat']),
    longitude: _landCoord(plot['longitude'] ?? plot['lng'] ?? plot['lon']),
  );
}

String _plotDisplayName(Map<String, Object?> plot) {
  final double size = _double(plot['land_size'] ?? plot['area_in_hectare']);
  final String use = _scalar(plot['current_land_use']) ?? '';
  if (size > 0 && use.isNotEmpty) {
    return '${_plainNumber(size)} ha · $use';
  }
  if (size > 0) {
    return '${_plainNumber(size)} ha';
  }
  return _scalar(plot['record_name']) ??
      _scalar(plot['internal_record_id']) ??
      '';
}

String _landCodeOrWalk(
  Map<String, Object?> farmer,
  Map<String, Object?>? json,
  String level,
) {
  final String direct = _landGeoCode(farmer, level);
  if (direct.isNotEmpty) {
    return direct;
  }
  return _walkLandCode(json, level);
}

String _landGeoCode(Map<String, Object?> farmer, String level) {
  for (final String key in <String>[
    '${level}_code',
    '${level}Code',
    '${level}_id',
    '${level}Id',
  ]) {
    final String? coded = _landCodeValue(farmer[key], level);
    if (coded != null) {
      return coded;
    }
  }
  final Object? nested = farmer[level];
  final String? nestedCode = _landCodeValue(nested, level);
  if (nestedCode != null) {
    return nestedCode;
  }
  final String? fromItem = _hierarchyItemCode(farmer, level);
  if (fromItem != null) {
    return fromItem;
  }
  for (final String nest in <String>[
    'geo_hierarchy',
    'geo',
    'administrative_hierarchy',
    'hierarchy',
    'location',
    'geo_levels',
    'administrative_areas',
  ]) {
    final Object? area = farmer[nest];
    if (_map(area) case final Map<String, Object?> map) {
      final String nestedLevel = _landGeoCode(map, level);
      if (nestedLevel.isNotEmpty) {
        return nestedLevel;
      }
    } else if (area is List) {
      final String listed = _hierarchyListCode(area, level);
      if (listed.isNotEmpty) {
        return listed;
      }
    }
  }
  return '';
}

String? _hierarchyItemCode(Map<String, Object?> row, String level) {
  final String marker =
      (_scalar(row['level']) ??
              _scalar(row['geo_level']) ??
              _scalar(row['level_name']) ??
              _scalar(row['mnemonic']) ??
              _scalar(row['field_name']) ??
              '')
          .toLowerCase();
  if (marker != level && marker != '${level}_code') {
    return null;
  }
  return _landCodeValue(
        row['code'] ??
            row['id'] ??
            row['value_id'] ??
            row['${level}_code'] ??
            row['value'],
        level,
      ) ??
      _landCodeValue(row['level_value_id'], level);
}

String _hierarchyListCode(List<Object?> rows, String level) {
  for (final Object? item in rows) {
    final Map<String, Object?>? row = _map(item);
    if (row == null) {
      continue;
    }
    final String? coded = _hierarchyItemCode(row, level);
    if (coded != null) {
      return coded;
    }
    final String nested = _landGeoCode(row, level);
    if (nested.isNotEmpty) {
      return nested;
    }
  }
  return '';
}

String? _landPlaceName(
  Map<String, Object?> farmer,
  Map<String, Object?>? json,
  String level,
) {
  final String direct = _placeNameOn(farmer, level);
  if (direct.isNotEmpty) {
    return direct;
  }
  return _walkLandName(json, level);
}

String _placeNameOn(Map<String, Object?> row, String level) {
  for (final String key in <String>['${level}_name', '${level}Name', level]) {
    final Object? value = row[key];
    if (_map(value) case final Map<String, Object?> area) {
      final String name =
          _scalar(area['name']) ??
          _scalar(area['label']) ??
          _scalar(area['${level}_name']) ??
          '';
      if (name.isNotEmpty && !_looksLikeLandCode(name, level)) {
        return name;
      }
      continue;
    }
    final String? text = _scalar(value);
    if (text != null && text.isNotEmpty && !_looksLikeLandCode(text, level)) {
      return text;
    }
  }
  for (final String nest in <String>[
    'geo_hierarchy',
    'geo',
    'administrative_hierarchy',
    'hierarchy',
    'location',
  ]) {
    final Object? area = row[nest];
    if (_map(area) case final Map<String, Object?> map) {
      final String nested = _placeNameOn(map, level);
      if (nested.isNotEmpty) {
        return nested;
      }
    } else if (area is List) {
      for (final Object? item in area) {
        final Map<String, Object?>? mapped = _map(item);
        if (mapped == null) {
          continue;
        }
        final String marker =
            (_scalar(mapped['level']) ??
                    _scalar(mapped['field_name']) ??
                    _scalar(mapped['mnemonic']) ??
                    '')
                .toLowerCase();
        if (marker != level) {
          continue;
        }
        final String name =
            _scalar(mapped['name']) ??
            _scalar(mapped['label']) ??
            _scalar(mapped['value']) ??
            '';
        if (name.isNotEmpty && !_looksLikeLandCode(name, level)) {
          return name;
        }
      }
    }
  }
  return '';
}

String _walkLandName(Object? node, String level) {
  if (_map(node) case final Map<String, Object?> map) {
    final String direct = _placeNameOn(map, level);
    if (direct.isNotEmpty) {
      return direct;
    }
    for (final Object? value in map.values) {
      if (value is Map || value is List) {
        final String found = _walkLandName(value, level);
        if (found.isNotEmpty) {
          return found;
        }
      }
    }
  } else if (node is List) {
    for (final Object? value in node) {
      final String found = _walkLandName(value, level);
      if (found.isNotEmpty) {
        return found;
      }
    }
  }
  return '';
}

String _firstLandName(List<String> values) {
  for (final String value in values) {
    final String trimmed = value.trim();
    if (trimmed.isNotEmpty) {
      return trimmed;
    }
  }
  return '';
}

String? _landCodeValue(Object? value, String level) {
  if (_map(value) case final Map<String, Object?> area) {
    return _landCodeValue(
          area['code'] ?? area['id'] ?? area['${level}_code'] ?? area['value'],
          level,
        ) ??
        _landCodeValue(area['value_id'], level);
  }
  final String? raw = _scalar(value);
  if (raw != null && _looksLikeLandCode(raw, level)) {
    return raw;
  }
  return null;
}

String _shownKebeleName({
  required String kebele,
  required String farmerId,
  required String regId,
  required Map<String, String> byCode,
  required Map<String, String> byFarmer,
}) {
  if (!_looksLikeLandCode(kebele, 'kebele')) {
    return kebele;
  }
  final String named = byCode[kebele] ?? '';
  if (named.isNotEmpty) {
    return named;
  }
  final String farmer =
      byFarmer[farmerId] ?? (regId.isEmpty ? '' : byFarmer[regId] ?? '');
  if (farmer.isNotEmpty) {
    return farmer;
  }
  return kebele;
}

bool _looksLikeLandCode(String value, String level) {
  final String code = value.trim();
  if (level == 'region') {
    return RegExp(r'^ET\d{2}$').hasMatch(code);
  }
  if (level == 'zone') {
    return RegExp(r'^ET\d{4}$').hasMatch(code);
  }
  if (level == 'woreda') {
    return RegExp(r'^ET\d{6}$').hasMatch(code);
  }
  return RegExp(r'^\d{8,}$').hasMatch(code) ||
      RegExp(r'^ET\d{6,}$').hasMatch(code);
}

String _walkLandCode(Object? node, String level) {
  if (_map(node) case final Map<String, Object?> map) {
    final String direct = _landGeoCode(map, level);
    if (direct.isNotEmpty) {
      return direct;
    }
    for (final Object? value in map.values) {
      final String found = _walkLandCode(value, level);
      if (found.isNotEmpty) {
        return found;
      }
    }
  } else if (node is List) {
    for (final Object? value in node) {
      final String found = _walkLandCode(value, level);
      if (found.isNotEmpty) {
        return found;
      }
    }
  }
  return '';
}

double? _landCoord(Object? value) {
  if (value == null) {
    return null;
  }
  if (value is num) {
    return value.toDouble();
  }
  final String? text = _scalar(value);
  if (text == null) {
    return null;
  }
  return double.tryParse(text);
}

String _plainNumber(double value) {
  if (value == value.roundToDouble()) {
    return '${value.round()}';
  }
  return '$value';
}

FarmerVisitPage farmerVisitsFromResponse(Map<String, Object?>? json) {
  final Object? raw = json?['data'];
  if (raw is List) {
    final List<FarmerVisitRecord> visits = <FarmerVisitRecord>[
      for (final Object? row in raw)
        if (_map(row) case final Map<String, Object?> visit)
          FarmerVisitRecord(
            visitType: _text(visit['visit_type']) ?? '',
            status: _text(visit['physical_status']) ?? '',
            outcome: _text(visit['outcome']) ?? '',
            id: _text(visit['name']) ?? '',
            purpose: _text(visit['purpose']) ?? '',
            scheduledAt:
                _text(visit['scheduled_at']) ??
                <String>[
                  _text(visit['scheduled_date']) ?? '',
                  _text(visit['scheduled_time']) ?? '',
                ].where((String part) => part.isNotEmpty).join(' '),
          ),
    ];
    final Map<String, Object?>? meta = _map(json?['meta']);
    final int total = meta != null && meta.containsKey('total')
        ? _int(meta['total'])
        : visits.length;
    return FarmerVisitPage(total: total, visits: visits);
  }
  final Map<String, Object?>? data = _map(raw);
  final Object? rows = data?['visits'];
  final List<FarmerVisitRecord> visits = <FarmerVisitRecord>[
    if (rows is List)
      for (final Object? row in rows)
        if (_map(row) case final Map<String, Object?> visit)
          FarmerVisitRecord(
            visitType: _text(visit['visit_type']) ?? '',
            status: _text(visit['physical_status']) ?? '',
            outcome: _text(visit['outcome']) ?? '',
            id: _text(visit['name']) ?? '',
            purpose: _text(visit['purpose']) ?? '',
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
    telegramNumber: _text(profile['telegram_number']) ?? '',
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

/// One save from Edit profile. A single section keeps the older body.
/// Several sections are sent together in `changes`, matching the web save.
Map<String, Object?> profileGroupedChangeBody({
  required String userId,
  required String clientOpId,
  required List<Map<String, Object?>> groups,
}) {
  if (groups.length == 1) {
    return <String, Object?>{
      'user_id': userId,
      ...groups.single,
      'reason': profileChangeReason,
      'client_op_id': clientOpId,
    };
  }
  return <String, Object?>{
    'user_id': userId,
    'changes': groups,
    'reason': profileChangeReason,
    'client_op_id': clientOpId,
  };
}

/// Registry section for a My profile field the DA may edit.
const Map<String, String> profileEditSections = <String, String>{
  'marital_status': 'Identity',
  'mobile': 'Contact',
  'telegram': 'Contact',
  'specialisation': 'Qualifications',
};

/// Marital status choices on My profile.
const List<String> profileMaritalOptions = <String>[
  'Single',
  'Married',
  'Widowed',
  'Divorced',
  'Separated',
];

/// Specialisation choices on My profile.
const List<String> profileSpecialisationOptions = <String>[
  'Crop production',
  'Livestock',
  'Natural resources',
  'Agronomy',
  'Horticulture',
  'Other',
];

/// Picks the dropdown label for a stored registry value.
String profileOptionLabel(String raw, List<String> options) {
  final String label = profileLabel(raw);
  final String code = profileRegistryCode(raw);
  for (final String option in options) {
    if (option.toLowerCase() == label.toLowerCase() ||
        profileRegistryCode(option) == code) {
      return option;
    }
  }
  return label;
}

/// Registry phone form used by My profile: `0911234411`.
/// Display values such as `+251 91 123 4411` become that stored digit string.
String profileStoredPhone(String raw) {
  final String compact = raw.trim().replaceAll(RegExp(r'[\s-]'), '');
  if (compact.isEmpty) {
    return '';
  }
  final String digits = compact.startsWith('+')
      ? compact.substring(1)
      : compact;
  if (digits.startsWith('251') && digits.length == 12) {
    return '0${digits.substring(3)}';
  }
  if (RegExp(r'^9\d{8}$').hasMatch(digits)) {
    return '0$digits';
  }
  if (RegExp(r'^0\d{9}$').hasMatch(digits)) {
    return digits;
  }
  final String only = digits.replaceAll(RegExp(r'\D'), '');
  return only.isEmpty ? raw.trim() : only;
}

/// `Livestock` and `LIVESTOCK` both become `LIVESTOCK`.
String profileRegistryCode(String label) {
  final String trimmed = label.trim();
  if (trimmed.isEmpty) {
    return '';
  }
  return trimmed
      .toUpperCase()
      .replaceAll(RegExp(r'[^A-Z0-9]+'), '_')
      .replaceAll(RegExp(r'^_|_$'), '');
}

/// Body for `POST /v1/da-services/profile/change-requests` when updating fields.
Map<String, Object?> profileUpdateChangeBody({
  required String userId,
  required String clientOpId,
  required String section,
  required List<Map<String, Object?>> changes,
}) {
  return <String, Object?>{
    'user_id': userId,
    'section': section,
    'action': 'update',
    'changes': changes,
    'reason': profileChangeReason,
    'client_op_id': clientOpId,
  };
}

/// One field update: `{property, old, new}`. Empty [oldValue] is sent as null.
Map<String, Object?> profileFieldChange({
  required String property,
  required String oldValue,
  required String newValue,
}) {
  return <String, Object?>{
    'property': property,
    'old': oldValue.trim().isEmpty ? null : oldValue.trim(),
    'new': newValue.trim(),
  };
}

/// One section inside a profile save, such as Contact update or Photo delete.
Map<String, Object?> profileSectionChange({
  required String section,
  required String action,
  required List<Map<String, Object?>> changes,
}) {
  return <String, Object?>{
    'section': section,
    'action': action,
    'changes': changes,
  };
}

/// Photo value the registry already has. Null when the profile has no photo.
Map<String, Object?>? profilePhotoOld(String photoUrl) {
  if (photoUrl.trim().isEmpty) {
    return null;
  }
  return <String, Object?>{'name': 'Current photo'};
}

/// Uploaded photo named the way the web save names it.
Map<String, Object?> profilePhotoNew(DaUploadedDocument document) {
  return <String, Object?>{
    'document_id': document.documentId,
    'name': document.fileName,
    'file_name': document.fileName,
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

/// Certificates from `GET /v1/da-services/profile/certificates`.
List<DaProfileCertificate> profileCertificatesFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  final List<Object?> rows = data is List
      ? data
      : _list(_map(data)?['certificates']);
  return <DaProfileCertificate>[
    for (final Object? item in rows)
      if (_map(item) case final Map<String, Object?> file)
        if (_certificateName(file) case final String name)
          DaProfileCertificate(
            documentId: _text(file['document_id']) ?? _text(file['id']) ?? '',
            name: name,
          ),
  ];
}

String? _certificateName(Map<String, Object?> file) {
  return _text(file['name']) ??
      _text(file['file_name']) ??
      _text(file['title']);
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
          section:
              _text(change['section']) ?? _groupSections(change['changes']),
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

/// Section names on a grouped change request, such as `Contact, Photo`.
String _groupSections(Object? raw) {
  if (raw is! List) {
    return '';
  }
  final List<String> sections = <String>[];
  for (final Object? item in raw) {
    final String? section = _text(_map(item)?['section']);
    if (section != null && !sections.contains(section)) {
      sections.add(section);
    }
  }
  return sections.join(', ');
}

List<DaFieldChange> _listedFieldChange(Map<String, Object?> change) {
  final Object? nested = change['changes'];
  if (nested is List && _text(change['property']) == null) {
    return _fieldChanges(nested);
  }
  final String property = _text(change['property']) ?? '';
  final Object? next = change['new'];
  final Object? previous = change['old'];
  if (property == 'photo') {
    return <DaFieldChange>[
      DaFieldChange(
        field: property,
        fromValue: _changeText(previous),
        toValue: _changeText(next),
      ),
    ];
  }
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
  final Map<String, Object?>? file = _map(value);
  if (file != null) {
    return _text(file['name']) ?? _text(file['file_name']) ?? '';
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
  final List<Map<String, Object?>> entries = <Map<String, Object?>>[
    for (final Object? row in rows)
      if (_map(row) case final Map<String, Object?> entry) entry,
  ];
  final List<Map<String, Object?>> records = <Map<String, Object?>>[
    for (final Map<String, Object?> entry in entries)
      if (_text(entry['kind']) == 'record') entry,
  ];
  final List<Map<String, Object?>> holdings = <Map<String, Object?>>[
    for (final Map<String, Object?> record in records)
      if (_text(record['farmer_id']) != null) record,
  ];
  final List<(String, int, FarmerLivestockEntry)> shown =
      <(String, int, FarmerLivestockEntry)>[];
  for (final Map<String, Object?> entry in entries) {
    final String? kind = _text(entry['kind']);
    if (kind == 'record') {
      if (_text(entry['farmer_id']) == null) {
        continue;
      }
      shown.add((
        _text(entry['last_approved_at']) ?? _text(entry['created_at']) ?? '',
        shown.length,
        _livestockEntry(_livestockRecordSubmission(entry, records)),
      ));
      continue;
    }
    if (kind == 'submission' &&
        holdings.isNotEmpty &&
        _text(entry['approval_status']) == 'APPROVED') {
      continue;
    }
    shown.add((
      _text(entry['last_updated_at']) ?? _text(entry['first_created_at']) ?? '',
      shown.length,
      _livestockEntry(entry),
    ));
  }
  shown.sort((a, b) {
    final int byDate = b.$1.compareTo(a.$1);
    return byDate != 0 ? byDate : a.$2.compareTo(b.$2);
  });
  return <FarmerLivestockEntry>[
    for (final (String, int, FarmerLivestockEntry) row in shown) row.$3,
  ];
}

/// Shapes an approved livestock record like a submission for the profile.
Map<String, Object?> _livestockRecordSubmission(
  Map<String, Object?> holding,
  List<Map<String, Object?>> records,
) {
  const Map<String, String> sectionIds = <String, String>{
    '041a9f79-2142-548a-a15b-a4c76fc9f6f7':
        'livestock_animal_details_section_01',
    'a40e4a02-1b82-5b31-89df-71624bd96545':
        'livestock_health_event_details_section_01',
    '51c1f6d6-856a-5e2f-84e9-ff5abdc4fb75':
        'livestock_vaccination_details_section_01',
    '76811bf6-07df-5ed4-9466-13b782f627fe':
        'livestock_vital_event_details_section_01',
    '192c08b0-5403-5167-968a-2676d4af2879':
        'livestock_breeding_details_section_01',
  };
  final String? internal = _text(holding['internal_record_id']);
  final Map<String, List<Object?>> children = <String, List<Object?>>{};
  if (internal != null) {
    for (final Map<String, Object?> record in records) {
      if (_text(record['link_internal_record_id']) != internal) {
        continue;
      }
      final String? id =
          sectionIds[_text(record['register_id']) ??
              _text(record['section_register_id'])] ??
          _text(record['section_id']) ??
          (record.containsKey('new_ear_tag_id')
              ? _livestockRetaggingSection
              : null);
      if (id != null) {
        children.putIfAbsent(id, () => <Object?>[]).add(record);
      }
    }
  }
  return <String, Object?>{
    'kind': 'record',
    'livestock_id': _text(holding['functional_record_id']) ?? internal,
    'status': _text(holding['state']) ?? 'APPROVED',
    'sections': <Object?>[
      <String, Object?>{
        'section_id': 'livestock_farmer_lookup',
        'records': <Object?>[holding],
      },
      for (final MapEntry<String, List<Object?>> child in children.entries)
        <String, Object?>{'section_id': child.key, 'records': child.value},
    ],
  };
}

String _livestockPlace(Map<String, Object?> holding, String level) {
  final String? direct = _livestockText(holding[level]);
  if (direct != null) {
    return direct;
  }
  for (final Object? item in _list(
    _map(holding['geo_code_hierarchy_json'])?['hierarchy'],
  )) {
    final Map<String, Object?>? entry = _map(item);
    if (_text(entry?['level']) == level ||
        _text(entry?['level_mnemonic']) == level) {
      return _text(entry?['level_value_mnemonic']) ?? '';
    }
  }
  return '';
}

FarmerLivestockEntry _livestockEntry(Map<String, Object?> entry) {
  final List<Map<String, Object?>> sections = <Map<String, Object?>>[
    for (final Object? item in _list(entry['sections']))
      if (_map(item) case final Map<String, Object?> section) section,
  ];
  if (sections.isEmpty &&
      _text(entry['application_reference']) == null &&
      _text(entry['approval_status']) == null) {
    return FarmerLivestockEntry(
      id: _text(entry['livestock_id']) ?? _text(entry['id']) ?? '',
      status: _livestockStatus(_text(entry['status']) ?? ''),
      headCount: _int(entry['head_count'] ?? entry['headCount']),
    );
  }
  final Map<String, Object?> holding = _livestockHolding(sections);
  final List<Map<String, Object?>> animals = _livestockRecords(
    sections,
    'livestock_animal_details_section_01',
  );
  int heads = 0;
  for (final Map<String, Object?> animal in animals) {
    if (_text(animal['health_status']) == 'DECEASED') {
      continue;
    }
    final int quantity = _int(animal['quantity']);
    heads += quantity > 0 ? quantity : 1;
  }
  if (animals.isEmpty) {
    heads = _int(entry['head_count'] ?? holding['total_animals']);
  }
  return FarmerLivestockEntry(
    id:
        _text(entry['application_reference']) ??
        _text(entry['livestock_id']) ??
        _text(entry['submission_id']) ??
        _text(entry['id']) ??
        '',
    status: _text(entry['draft_status']) == 'DRAFT'
        ? 'Draft'
        : _livestockStatus(
            _text(entry['approval_status']) ??
                _text(entry['status']) ??
                (_text(entry['kind']) == 'submission' ? 'PENDING' : ''),
          ),
    headCount: heads,
    isRecord: _text(entry['kind']) == 'record',
    fayda:
        _livestockText(holding['fayda_fan_id']) ??
        _livestockText(holding['fayda_id']) ??
        _livestockText(holding['fayda_fin']) ??
        '',
    daName:
        _livestockText(holding['surveyor_name']) ??
        _text(entry['created_by']) ??
        '',
    daMobile: _livestockText(holding['surveyor_mobile_number']) ?? '',
    supervisor: _livestockText(holding['supervisor_name']) ?? '',
    supervisorMobile: _livestockText(holding['supervisor_mobile_number']) ?? '',
    region: _livestockPlace(holding, 'region'),
    zone: _livestockPlace(holding, 'zone'),
    woreda: _livestockPlace(holding, 'woreda'),
    kebele: _livestockPlace(holding, 'kebele'),
    latitude: _livestockText(holding['latitude']) ?? '',
    longitude: _livestockText(holding['longitude']) ?? '',
    animals: <FarmerLivestockRecord>[
      for (final Map<String, Object?> animal in animals)
        _livestockAnimal(animal),
    ],
    health: <FarmerLivestockRecord>[
      for (final Map<String, Object?> row in _livestockRecords(
        sections,
        'livestock_health_event_details_section_01',
      ))
        _livestockHealth(row),
    ],
    vaccinations: <FarmerLivestockRecord>[
      for (final Map<String, Object?> row in _livestockRecords(
        sections,
        'livestock_vaccination_details_section_01',
      ))
        _livestockVaccination(row),
    ],
    breeding: _livestockNamedRecords(sections, 'breeding'),
    vital: _livestockNamedRecords(sections, 'vital'),
    retagging: _livestockRetagging(
      _livestockRecords(sections, _livestockRetaggingSection),
    ),
  );
}

Map<String, Object?> _livestockHolding(List<Map<String, Object?>> sections) {
  const List<String> order = <String>[
    'livestock_livestock_location_section_03',
    'livestock_survey_personnel_section_02',
    'livestock_farmer_lookup',
  ];
  final Map<String, Object?> merged = <String, Object?>{};
  for (final String id in order.reversed) {
    for (final Map<String, Object?> section in sections) {
      if (_text(section['section_id']) != id) {
        continue;
      }
      final List<Object?> records = _list(section['records']);
      if (records.isEmpty) {
        continue;
      }
      final Map<String, Object?>? row = _map(records.first);
      if (row != null) {
        merged.addAll(row);
      }
    }
  }
  return merged;
}

List<Map<String, Object?>> _livestockRecords(
  List<Map<String, Object?>> sections,
  String sectionId,
) {
  for (final Map<String, Object?> section in sections) {
    if (_text(section['section_id']) == sectionId) {
      return <Map<String, Object?>>[
        for (final Object? item in _list(section['records']))
          if (_map(item) case final Map<String, Object?> row) row,
      ];
    }
  }
  return const <Map<String, Object?>>[];
}

List<FarmerLivestockRecord> _livestockNamedRecords(
  List<Map<String, Object?>> sections,
  String needle,
) {
  final List<FarmerLivestockRecord> rows = <FarmerLivestockRecord>[];
  for (final Map<String, Object?> section in sections) {
    final String id = (_text(section['section_id']) ?? '').toLowerCase();
    if (!id.contains(needle)) {
      continue;
    }
    for (final Object? item in _list(section['records'])) {
      final Map<String, Object?>? row = _map(item);
      if (row == null) {
        continue;
      }
      rows.add(
        FarmerLivestockRecord(
          title: _livestockText(row['record_name']) ?? needle,
          fields: <({String label, String value})>[
            for (final MapEntry<String, Object?> field in row.entries)
              if (_livestockShown(field.key) &&
                  (_livestockText(field.value) ?? '').isNotEmpty)
                (
                  label: _livestockLabel(field.key),
                  value: _livestockPretty(field.value),
                ),
          ],
        ),
      );
    }
  }
  return rows;
}

List<FarmerLivestockRecord> _livestockRetagging(
  List<Map<String, Object?>> rows,
) {
  return <FarmerLivestockRecord>[
    for (int index = 0; index < rows.length; index++)
      FarmerLivestockRecord(
        title: () {
          final String tag =
              _livestockText(rows[index]['ear_tag_id']) ??
              _livestockText(rows[index]['secondary_identifier']) ??
              _livestockText(rows[index]['record_name']) ??
              '';
          return 'Ear Tag Replacement${tag.isEmpty ? '' : ' · $tag'} '
              '(${index + 1} of ${rows.length})';
        }(),
        fields: <({String label, String value})>[
          for (final (String key, String label) in livestockRetaggingFields)
            (
              label: label,
              value: key == 'retag_date' || key == 'created_at'
                  ? _livestockDate(rows[index][key])
                  : _livestockPretty(rows[index][key]),
            ),
        ],
      ),
  ];
}

FarmerLivestockRecord _livestockAnimal(Map<String, Object?> row) {
  final String tag =
      _livestockText(row['ear_tag_id']) ??
      _livestockText(row['secondary_identifier']) ??
      '';
  return FarmerLivestockRecord(
    title: tag.isEmpty ? 'Livestock' : tag,
    fields: <({String label, String value})>[
      (label: 'Ear tag', value: _livestockPretty(row['ear_tag_id'])),
      (
        label: 'Secondary identifier',
        value: _livestockPretty(row['secondary_identifier']),
      ),
      (label: 'Species', value: _livestockPretty(row['species'])),
      (label: 'Breed', value: _livestockPretty(row['breed'])),
      (label: 'Quantity', value: _livestockPretty(row['quantity'])),
      (label: 'Weight', value: _livestockPretty(row['weight'])),
      (label: 'Date of birth', value: _livestockDate(row['date_of_birth'])),
      (label: 'Age', value: _livestockPretty(row['age'])),
      (label: 'Sex', value: _livestockPretty(row['gender'])),
      (label: 'Health status', value: _livestockPretty(row['health_status'])),
      (
        label: 'Vaccination status',
        value: _livestockPretty(row['vaccination_status']),
      ),
      (
        label: 'Registration date',
        value: _livestockDate(row['registration_date']),
      ),
    ],
  );
}

FarmerLivestockRecord _livestockHealth(Map<String, Object?> row) {
  final String tag =
      _livestockText(row['ear_tag_id']) ??
      _livestockText(row['secondary_identifier']) ??
      '';
  return FarmerLivestockRecord(
    title: tag.isEmpty ? 'Health event' : tag,
    fields: <({String label, String value})>[
      (label: 'Ear tag / secondary identifier', value: tag.isEmpty ? '—' : tag),
      (label: 'Species', value: _livestockPretty(row['species'])),
      (label: 'Age', value: _livestockPretty(row['age'])),
      (label: 'Event type', value: _livestockPretty(row['event_type'])),
      (label: 'Disease', value: _livestockPretty(row['disease_type'])),
      (label: 'Date of onset', value: _livestockDate(row['date_onset'])),
      (
        label: 'Date of resolution',
        value: _livestockDate(row['date_resolution']),
      ),
      (
        label: 'Notifiable disease',
        value: _livestockPretty(row['is_notifiable']),
      ),
      (label: 'Treatment', value: _livestockPretty(row['treatment'])),
      (
        label: 'Veterinarian / officer',
        value: _livestockPretty(row['veterinarian_name']),
      ),
      (label: 'Location', value: _livestockPretty(row['location'])),
      (
        label: 'Location details',
        value: _livestockPretty(row['location_details']),
      ),
      (label: 'Notes', value: _livestockPretty(row['notes'])),
    ],
  );
}

FarmerLivestockRecord _livestockVaccination(Map<String, Object?> row) {
  final String tag =
      _livestockText(row['ear_tag_id']) ??
      _livestockText(row['secondary_identifier']) ??
      '';
  return FarmerLivestockRecord(
    title: tag.isEmpty ? 'Vaccination' : tag,
    fields: <({String label, String value})>[
      (label: 'Ear tag / secondary identifier', value: tag.isEmpty ? '—' : tag),
      (label: 'Species', value: _livestockPretty(row['species'])),
      (label: 'Age', value: _livestockPretty(row['age'])),
      (label: 'Vaccine', value: _livestockPretty(row['vaccine_type'])),
      (
        label: 'Vaccination date',
        value: _livestockDate(row['vaccination_date']),
      ),
      (label: 'Next due date', value: _livestockDate(row['next_due_date'])),
      (
        label: 'Batch / lot number',
        value: _livestockPretty(row['batch_number']),
      ),
      (
        label: 'Administered by',
        value: _livestockPretty(row['administered_by']),
      ),
      (label: 'Notes', value: _livestockPretty(row['notes'])),
    ],
  );
}

String _livestockStatus(String raw) {
  final String text = raw.trim();
  if (text.isEmpty) {
    return '';
  }
  if (text == text.toUpperCase()) {
    return text[0] + text.substring(1).toLowerCase().replaceAll('_', ' ');
  }
  return text;
}

String? _livestockText(Object? value) {
  if (value is bool) {
    return value ? 'Yes' : 'No';
  }
  if (value is num) {
    return value.toString();
  }
  if (value is List) {
    final String joined = value
        .map(_livestockText)
        .whereType<String>()
        .where((String part) => part.isNotEmpty)
        .join(', ');
    return joined.isEmpty ? null : joined;
  }
  return _text(value);
}

String _livestockPretty(Object? value) {
  final String? text = _livestockText(value);
  if (text == null || text.isEmpty) {
    return '—';
  }
  if (text == 'Yes' || text == 'No' || RegExp(r'^\d').hasMatch(text)) {
    return text;
  }
  String shown = text;
  for (final String prefix in <String>[
    'VACCINE_TYPE_',
    'BREED_',
    'SEX_',
    'HEALTH_',
    'STATUS_',
  ]) {
    if (shown.startsWith(prefix)) {
      shown = shown.substring(prefix.length);
    }
  }
  if (shown.contains('_') ||
      (shown == shown.toUpperCase() && !RegExp(r'\d').hasMatch(shown))) {
    shown = shown
        .toLowerCase()
        .split(RegExp(r'[_\s]+'))
        .where((String part) => part.isNotEmpty)
        .map((String part) => part[0].toUpperCase() + part.substring(1))
        .join(' ');
  }
  if (shown == 'Newcastle') {
    return 'Newcastle disease';
  }
  return shown;
}

String _livestockDate(Object? value) {
  final String? text = _livestockText(value);
  if (text == null) {
    return '—';
  }
  final DateTime? parsed = DateTime.tryParse(text);
  if (parsed == null) {
    return text;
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

String _livestockLabel(String key) {
  return key
      .split('_')
      .where((String part) => part.isNotEmpty)
      .map((String part) => part[0].toUpperCase() + part.substring(1))
      .join(' ');
}

bool _livestockShown(String key) {
  const Set<String> hidden = <String>{
    'internal_record_id',
    'link_internal_record_id',
    'search_text',
    'record_image_document_id',
    'functional_record_id',
    'created_at',
    'created_by',
    'last_approved_at',
    'last_approved_by',
    'application_reference',
    'record_status',
    'record_status_reason',
    'link_foundational_id',
  };
  return !hidden.contains(key);
}

List<VisitAdvisoryQa> visitAdvisoryFrom(Object? raw) {
  return <VisitAdvisoryQa>[
    for (final Object? item in _list(raw))
      if (_map(item) case final Map<String, Object?> row)
        if ((_text(row['question']) ?? '').isNotEmpty)
          VisitAdvisoryQa(
            question: _text(row['question']) ?? '',
            answer: _text(row['answer']) ?? '',
          ),
  ];
}

List<FarmerAdvisoryItem> farmerAdvisoryFromResponse(
  Map<String, Object?>? json,
) {
  final Object? data = json?['data'];
  final Object? rows = data is List ? data : _map(data)?['items'] ?? data;
  return <FarmerAdvisoryItem>[
    for (final Object? item in _list(rows))
      if (_map(item) case final Map<String, Object?> row)
        if ((_text(row['question']) ?? '').isNotEmpty)
          FarmerAdvisoryItem(
            question: _text(row['question']) ?? '',
            answer: _text(row['answer']) ?? '',
            askedAt: _text(row['creation']) ?? '',
            updatedAt: _text(row['modified']) ?? '',
          ),
  ];
}

List<FarmerDocument> farmerDocumentsFromResponse(
  Map<String, Object?>? json, {
  String fallbackKind = 'Document',
}) {
  final Object? data = json?['data'];
  final Object? rows = data is List
      ? data
      : _map(data)?['items'] ??
            _map(data)?['documents'] ??
            _map(data)?['attachments'];
  return <FarmerDocument>[
    for (final Object? item in _list(rows))
      if (_map(item) case final Map<String, Object?> row)
        if (_documentName(row).isNotEmpty)
          FarmerDocument(
            name: _documentName(row),
            kind:
                _text(row['kind']) ??
                _text(row['document_type']) ??
                _text(row['source']) ??
                _text(row['category']) ??
                fallbackKind,
            when:
                _text(row['captured_at']) ??
                _text(row['uploaded_on']) ??
                _text(row['created_at']) ??
                _text(row['uploaded_at']) ??
                _text(row['creation']) ??
                '',
            reference:
                _text(row['visit_id']) ?? _text(row['ticket_number']) ?? '',
          ),
  ];
}

String _documentName(Map<String, Object?> row) {
  return _text(row['file_name']) ??
      _text(row['filename']) ??
      _text(row['name']) ??
      _text(row['title']) ??
      _text(row['document_name']) ??
      _text(row['attachment']) ??
      _text(row['id']) ??
      '';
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

/// Visit and gathering times arrive as `scheduled_at`, or as split
/// `scheduled_date` and `scheduled_time`.
DateTime? _scheduledAt(Map<String, Object?> row) {
  final DateTime? at = _time(row['scheduled_at']);
  if (at != null) {
    return at;
  }
  final String? date = _text(row['scheduled_date']);
  if (date == null) {
    return null;
  }
  final String? time = _text(row['scheduled_time']);
  if (time == null) {
    return DateTime.tryParse(date);
  }
  final String stamp = time.length == 5 ? '$time:00' : time;
  return DateTime.tryParse('$date $stamp') ??
      DateTime.tryParse('${date}T$stamp');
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

Future<ApiResult> _collectPages({
  required int pageSize,
  required Future<ApiResult> Function(int page) fetch,
  required List<Object?> Function(Map<String, Object?>? json) rowsOf,
  required Map<String, Object?> Function(
    Map<String, Object?>? last,
    List<Object?> rows,
  )
  rebuild,
}) async {
  final List<Object?> rows = <Object?>[];
  ApiResult? last;
  for (var page = 1; page <= 50; page++) {
    final ApiResult result = await fetch(page);
    if (!result.ok) {
      return last ?? result;
    }
    last = result;
    final List<Object?> batch = rowsOf(result.json);
    rows.addAll(batch);
    if (!shouldFetchNextPage(
      pageLength: batch.length,
      pageSize: pageSize,
      loaded: rows.length,
      total: listTotalFromMeta(result.json),
    )) {
      break;
    }
  }
  final ApiResult done = last!;
  return ApiResult(
    statusCode: done.statusCode,
    status: done.status,
    json: rebuild(done.json, rows),
    body: done.body,
    message: done.message,
  );
}

/// Pages a list whose first request omits `limit`. Continues only when
/// `meta.total` is larger than the rows already loaded.
Future<ApiResult> _collectOpenStarts({
  required Future<ApiResult> Function(int? start) fetch,
  required List<Object?> Function(Map<String, Object?>? json) rowsOf,
  required Map<String, Object?> Function(
    Map<String, Object?>? last,
    List<Object?> rows,
  )
  rebuild,
}) async {
  final List<Object?> rows = <Object?>[];
  ApiResult? last;
  int? start;
  for (var page = 0; page < 50; page++) {
    final ApiResult result = await fetch(start);
    if (!result.ok) {
      return last ?? result;
    }
    last = result;
    final List<Object?> batch = rowsOf(result.json);
    rows.addAll(batch);
    final int total = listTotalFromMeta(result.json);
    if (batch.isEmpty || total <= 0 || rows.length >= total) {
      break;
    }
    start = rows.length;
  }
  final ApiResult done = last!;
  return ApiResult(
    statusCode: done.statusCode,
    status: done.status,
    json: rebuild(done.json, rows),
    body: done.body,
    message: done.message,
  );
}

Future<ApiResult> _collectStarts({
  required int limit,
  required Future<ApiResult> Function(int start) fetch,
  required List<Object?> Function(Map<String, Object?>? json) rowsOf,
  required Map<String, Object?> Function(
    Map<String, Object?>? last,
    List<Object?> rows,
  )
  rebuild,
}) async {
  final List<Object?> rows = <Object?>[];
  ApiResult? last;
  var start = 0;
  for (var page = 0; page < 50; page++) {
    final ApiResult result = await fetch(start);
    if (!result.ok) {
      return last ?? result;
    }
    last = result;
    final List<Object?> batch = rowsOf(result.json);
    rows.addAll(batch);
    start += batch.isEmpty ? limit : batch.length;
    if (!shouldFetchNextPage(
      pageLength: batch.length,
      pageSize: limit,
      loaded: rows.length,
      total: listTotalFromMeta(result.json),
    )) {
      break;
    }
  }
  final ApiResult done = last!;
  return ApiResult(
    statusCode: done.statusCode,
    status: done.status,
    json: rebuild(done.json, rows),
    body: done.body,
    message: done.message,
  );
}

List<Object?> _dataRows(Map<String, Object?>? json) => _list(json?['data']);

List<Object?> _farmerRows(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is List) {
    return data;
  }
  return _list(_map(data)?['farmers']);
}

List<Object?> _beneficiaryRows(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is List) {
    return data;
  }
  final Map<String, Object?>? map = _map(data);
  return _list(
    map?['beneficiaries'] ??
        map?['farmer_beneficiaries'] ??
        map?['items'] ??
        map?['records'],
  );
}

List<Object?> _grievanceRows(Map<String, Object?>? json) {
  final Object? data = json?['data'];
  if (data is List) {
    return data;
  }
  return _list(_map(data)?['items']);
}

List<Object?> _teamRows(Map<String, Object?>? json) {
  return _list(_map(json?['data'])?['agents']);
}

List<Object?> _farmerVisitRows(Map<String, Object?>? json) {
  return _list(_map(json?['data'])?['visits']);
}

Map<String, Object?> _withDataList(
  Map<String, Object?>? last,
  List<Object?> rows,
) {
  return <String, Object?>{...?last, 'data': rows};
}

/// Keeps `data.total` so a short farmers page still reports the registry count.
Map<String, Object?> _withFarmerList(
  Map<String, Object?>? last,
  List<Object?> rows,
) {
  final Map<String, Object?>? data = _map(last?['data']);
  if (data != null) {
    return <String, Object?>{
      ...?last,
      'data': <String, Object?>{
        ...data,
        'farmers': rows,
        if (data.containsKey('total')) 'total': data['total'],
      },
    };
  }
  return <String, Object?>{...?last, 'data': rows};
}

Map<String, Object?> _withGrievanceItems(
  Map<String, Object?>? last,
  List<Object?> rows,
) {
  final Map<String, Object?> data = <String, Object?>{
    ...?_map(last?['data']),
    'items': rows,
  };
  return <String, Object?>{...?last, 'data': data};
}

Map<String, Object?> _withTeamAgents(
  Map<String, Object?>? last,
  List<Object?> rows,
) {
  final Map<String, Object?> data = <String, Object?>{
    ...?_map(last?['data']),
    'agents': rows,
  };
  return <String, Object?>{...?last, 'data': data};
}

Map<String, Object?> _withFarmerVisits(
  Map<String, Object?>? last,
  List<Object?> rows,
) {
  final Map<String, Object?> data = <String, Object?>{
    ...?_map(last?['data']),
    'visits': rows,
    'total': rows.length,
  };
  return <String, Object?>{...?last, 'data': data};
}

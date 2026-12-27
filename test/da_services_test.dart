import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/network/api_result.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/application/auth_repository.dart';
import 'package:open_agri_net/features/auth/data/auth_api.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/application/da_home.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_visits_page.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_queue_page.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/home/presentation/home_attendance.dart';
import 'package:open_agri_net/features/home/presentation/summary_range_dialog.dart';
import 'package:open_agri_net/features/visits/presentation/gathering_detail_dialog.dart';
import 'package:open_agri_net/features/visits/presentation/visit_list_page.dart';
import 'package:open_agri_net/features/visits/presentation/visit_planner_page.dart';

void main() {
  test('already-added model farmer responses are not a create', () {
    expect(
      modelFarmerAlreadyAdded(<String, Object?>{
        'status': 'success',
        'message': '0 farmer beneficiaries created, 1 already in the segment.',
        'data': <String, Object?>{
          'created': <Object>[],
          'skipped': <Object>['FR-763298575803'],
        },
      }),
      isTrue,
    );
    expect(
      modelFarmerAlreadyAdded(<String, Object?>{
        'status': 'success',
        'message': '1 farmer beneficiaries created, 0 already in the segment.',
        'data': <String, Object?>{
          'created': <Object>['FR-9216058798'],
          'skipped': <Object>[],
        },
      }),
      isFalse,
    );
    expect(
      modelFarmerAlreadyAdded(<String, Object?>{
        'status': 'success',
        'message': 'Package is already added.',
      }),
      isTrue,
    );
  });

  test('worked hours use the check-in and check-out clocks', () {
    expect(
      workedHoursLabel(
        DateTime(2026, 12, 24, 8, 15),
        DateTime(2026, 12, 24, 17, 2),
      ),
      '8h 47m',
    );
  });

  test('today attendance uses next_action for the next punch', () {
    final AttendanceToday? today = attendanceTodayFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'id': 'DA-ATP-2026-0000453',
          'next_action': 'Punch In',
          'punched_date': '2026-11-24',
          'punched_time': '15:29:10',
        },
      },
    );

    expect(today?.id, 'DA-ATP-2026-0000453');
    expect(today?.punchIn, isTrue);
    expect(today?.punchOut, isFalse);
    expect(today?.punchedAt, DateTime(2026, 11, 24, 15, 29, 10));
    expect(
      attendanceTodayFromResponse(<String, Object?>{
        'data': <String, Object?>{'items': <Object>[]},
      }),
      isNull,
    );
    expect(
      attendancePlaceFromProfile(<String, Object?>{
        'data': <String, Object?>{
          'profile': <String, Object?>{
            'region': 'ET01',
            'zone': 'ET0101',
            'woreda': 'ET010108',
            'kebele': 'ET01010805',
          },
        },
      }),
      isA<AttendancePlace>()
          .having((AttendancePlace place) => place.region, 'region', 'ET01')
          .having((AttendancePlace place) => place.zone, 'zone', 'ET0101')
          .having(
            (AttendancePlace place) => place.kebele,
            'kebele',
            'ET01010805',
          ),
    );
  });

  test('attendance punches read the flat data list', () {
    final Map<String, Object?> body = <String, Object?>{
      'data': <Object?>[
        <String, Object?>{
          'check_in': '19:12:43',
          'check_out': '19:12:51',
          'da_id': '4c75d12f-3fb9-4aca-a1e6-0e8413c90b25',
          'hours_logged': '0h 0m',
          'kebele': 'ET01010805',
          'punched_date': '2026-11-30',
          'status': 'Checked In',
          'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
          'user_name': 'Suresh Saheb',
        },
      ],
      'message': 'Success',
      'meta': <String, Object?>{
        'api_version': 'v1',
        'limit': 50,
        'start': 0,
        'total': 1,
      },
      'status': 'success',
    };

    final List<AttendancePunch> rows = attendancePunchesFromResponse(body);
    expect(rows, hasLength(1));
    expect(rows.single.checkIn, '19:12:43');
    expect(rows.single.checkOut, '19:12:51');
    expect(rows.single.hoursLogged, '0h 0m');
    expect(rows.single.punchedDate, '2026-11-30');
    expect(rows.single.status, 'Checked In');
    expect(rows.single.userName, 'Suresh Saheb');
    expect(rows.single.kebele, 'ET01010805');
    expect(punchClockLabel('19:12:43'), '07:12 PM');
    expect(attendancePunchTotal(body), 1);
    expect(attendanceTodayFromResponse(body), isNull);
    expect(
      attendancePunchesFromResponse(<String, Object?>{'data': null}),
      isEmpty,
    );
  });

  test('today attendance allows one check-in and one check-out', () {
    final DateTime day = DateTime(2026, 12, 23);
    const AttendancePunch open = AttendancePunch(
      checkIn: '08:15:00',
      checkOut: '',
      daId: 'da-1',
      hoursLogged: '',
      kebele: 'ET01010805',
      punchedDate: '2026-12-23',
      status: 'Checked In',
      user: 'da@example.com',
      userName: 'Selamawit Tesfaye Girma',
    );
    const AttendancePunch closed = AttendancePunch(
      checkIn: '08:15:00',
      checkOut: '17:02:11',
      daId: 'da-1',
      hoursLogged: '8h 47m',
      kebele: 'ET01010805',
      punchedDate: '2026-12-23',
      status: 'Checked Out',
      user: 'da@example.com',
      userName: 'Selamawit Tesfaye Girma',
    );
    const AttendancePunch yesterday = AttendancePunch(
      checkIn: '08:00:00',
      checkOut: '17:00:00',
      daId: 'da-1',
      hoursLogged: '9h 0m',
      kebele: 'ET01010805',
      punchedDate: '2026-12-22',
      status: 'Checked Out',
      user: 'da@example.com',
      userName: 'Selamawit Tesfaye Girma',
    );

    final AttendanceDay empty = attendanceDayFromRecords(day: day);
    expect(empty.canCheckIn, isTrue);
    expect(empty.canCheckOut, isFalse);

    final AttendanceDay checkedIn = attendanceDayFromRecords(
      day: day,
      today: const AttendanceToday(
        id: 'DA-ATP-1',
        nextAction: 'Punch Out',
        punchedDate: '2026-12-23',
        punchedTime: '08:15:00',
      ),
      punches: const <AttendancePunch>[open, yesterday],
    );
    expect(checkedIn.canCheckIn, isFalse);
    expect(checkedIn.canCheckOut, isTrue);
    expect(checkedIn.checkedIn, DateTime(2026, 12, 23, 8, 15));

    final AttendanceDay checkedOut = attendanceDayFromRecords(
      day: day,
      today: const AttendanceToday(
        id: 'DA-ATP-1',
        nextAction: 'Punch In',
        punchedDate: '2026-12-23',
        punchedTime: '17:02:11',
      ),
      punches: const <AttendancePunch>[closed],
    );
    expect(checkedOut.canCheckIn, isFalse);
    expect(checkedOut.canCheckOut, isFalse);
    expect(checkedOut.checkedOut, DateTime(2026, 12, 23, 17, 2, 11));

    final AttendanceDay nextDay = attendanceDayFromRecords(
      day: DateTime(2026, 12, 24),
      punches: const <AttendancePunch>[closed],
    );
    expect(nextDay.canCheckIn, isTrue);

    final AttendanceDay kept = mergeAttendanceDay(
      checkedOut,
      const AttendanceDay(),
    );
    expect(kept.canCheckIn, isFalse);
    expect(kept.checkedOut, checkedOut.checkedOut);
  });

  test('signed-in me keeps the nested place names', () {
    final DaAgent? placed = agentFromMe(<String, Object?>{
      'data': <String, Object?>{
        'kebele': <String, String>{'id': '41006888010', 'name': 'Damota'},
        'region': <String, String>{'id': 'ET04', 'name': 'Oromiya'},
        'woreda': <String, String>{'id': 'ET041006', 'name': 'Haremaya'},
        'zone': <String, String>{'id': 'ET0410', 'name': 'Misrak Hararge'},
        'roles': <String>['Development Agent'],
        'user': <String, String>{'name': 'Lami Kuma'},
      },
    });
    expect(placed?.name, 'Lami Kuma');
    expect(placed?.roleLabel, 'Development Agent');
    expect(placed?.kebele, 'Damota');
    expect(placed?.woreda, 'Haremaya');
    expect(placed?.region, 'Oromiya');
    expect(
      attendancePlaceFromOwnProfile(<String, Object?>{
        'data': <String, String>{
          'region': 'ET04',
          'zone': 'ET0410',
          'woreda': 'ET041006',
          'kebele': '41006888010',
        },
      }).kebele,
      '41006888010',
    );
    expect(
      attendanceDuplicate('You have already punched in on 2026-12-24.'),
      AttendanceDuplicate.punchedIn,
    );
    expect(
      attendanceDuplicate('You have already punched out on 2026-12-24.'),
      AttendanceDuplicate.punchedOut,
    );
  });

  testWidgets('timesheet loads the month of attendance punches', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final DateTime today = DateTime.now();
    final String punchedDate = formatIsoDate(today);
    await AccountStore(database).save(
      LocalAccount(
        email: 'da@example.com',
        fullName: 'Suresh Saheb',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        region: 'ET01',
        woreda: 'ET010108',
        kebele: 'ET01010805',
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _TimesheetScript script = _TimesheetScript(punchedDate);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: AttendanceHistoryPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    final http.Request request = script.requests.single;
    expect(request.method, 'GET');
    expect(request.url.path, '/v1/da-services/attendance-punches');
    expect(
      request.url.queryParameters['user'],
      'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    );
    expect(
      request.url.queryParameters['from_date'],
      formatIsoDate(DateTime(today.year, today.month, 1)),
    );
    expect(
      request.url.queryParameters['to_date'],
      formatIsoDate(DateTime(today.year, today.month + 1, 0)),
    );
    expect(request.url.queryParameters['limit'], '50');
    expect(request.url.queryParameters['start'], '0');
    expect(request.url.queryParameters['kebele'], 'ET01010805');
    expect(find.text('This month'), findsOneWidget);
    expect(find.text('1/${monthWeekdays(today)}'), findsOneWidget);
    expect(find.text('Check-In : 07:12 PM'), findsOneWidget);
    expect(find.text('Check-Out : 07:12 PM'), findsOneWidget);
    expect(find.text('0h 0m'), findsOneWidget);
    expect(
      find.text(
        const <String>[
          'Mon',
          'Tue',
          'Wed',
          'Thu',
          'Fri',
          'Sat',
          'Sun',
        ][today.weekday - 1],
      ),
      findsOneWidget,
    );
  });

  test('gatherings read the flat data list for a day', () {
    final List<DaGathering> rows = gatheringsFromResponse(<String, Object?>{
      'data': <Object?>[
        <String, Object?>{
          'name': 'DA-GATH-2026-0000581',
          'title': 'gathering title',
          'scheduled_at': '2026-11-30T09:00:00',
          'address': 'kebele meeting, Lekatit, Shire Endaslasie town, North Western, Tigray',
          'location': <String, Object?>{'name': 'kebele meeting'},
          'visit_type': 'Gathering',
        },
        <String, Object?>{
          'name': 'DA-GATH-2026-0000584',
          'title': 'Gathering 11',
          'scheduled_at': '2026-11-30T16:00:00',
          'location_name': 'Farm',
          'address':
              'Farm, Lekatit, Shire Endaslasie town, North Western, Tigray',
        },
      ],
      'status': 'success',
    });

    expect(rows, hasLength(2));
    expect(rows.first.title, 'gathering title');
    expect(rows.first.place, 'Lekatit');
    expect(rows.first.scheduledAt, DateTime(2026, 11, 30, 9));
    expect(rows.last.label, 'Gathering 11');
    expect(rows.last.scheduledAt, DateTime(2026, 11, 30, 16));
  });

  test('gathering detail reads attendees, venue, and status', () {
    final GatheringDetail? detail = gatheringDetailFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'name': 'DA-GATH-2026-0000581',
          'title': 'gathering title',
          'scheduled_at': '2026-11-30T09:00:00',
          'status': 'Planned',
          'planner_status': 'overdue',
          'location': <String, Object?>{'name': 'kebele meeting'},
          'address': 'kebele meeting, Lekatit, Shire Endaslasie town, North Western, Tigray',
          'attendees': <Object?>[
            <String, Object?>{
              'farmer_id': 'FR-670527974506',
              'farmer_name': 'Abdulahi Shukri Zakir',
              'phone': '+251913176036',
              'sms_status': 'Queued',
            },
            <String, Object?>{
              'farmer_id': 'FR-980574031704',
              'farmer_name': 'Kedija Jemal Redwan',
              'phone': '+251738942204',
              'sms_status': 'Queued',
            },
          ],
        },
      },
    );

    expect(detail, isNotNull);
    expect(detail!.name, 'DA-GATH-2026-0000581');
    expect(detail.venue, 'kebele meeting');
    expect(detail.status, 'Planned');
    expect(gatheringWhenLabel(detail.scheduledAt), '30 Nov, 09:00');
    expect(detail.attendees, hasLength(2));
    expect(detail.attendees.first.name, 'Abdulahi Shukri Zakir');
    expect(detail.attendees.first.smsStatus, 'Queued');
  });

  testWidgets('visits list shows compact rows for today', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _VisitListScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VisitListPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Plan visit'), findsOneWidget);
    expect(find.text('Planned'), findsWidgets);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('For today'), findsNWidgets(4));
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Visits 2 total'), findsOneWidget);
    expect(find.text('Abdulahi Shukri Zakir'), findsOneWidget);
    expect(find.text('AS'), findsOneWidget);
    expect(find.text('Physical Visit Complete'), findsOneWidget);
    expect(find.text('Kedija Jemal Redwan'), findsOneWidget);
    expect(find.text('KJ'), findsOneWidget);
    expect(find.text('Planned'), findsWidgets);
    expect(find.text('FR-670527974506 · DA-VIS-2026-0000577'), findsOneWidget);
  });

  testWidgets('visit planner shows gatherings for the selected day', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Suresh Saheb',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        daId: '4c75d12f-3fb9-4aca-a1e6-0e8413c90b25',
      ),
    );
    final _GatheringDayScript script = _GatheringDayScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: VisitPlannerPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    final http.Request request = script.requests.singleWhere(
      (http.Request item) =>
          item.method == 'GET' && item.url.path.endsWith('/gatherings'),
    );
    expect(request.url.path, '/v1/da-services/gatherings');
    expect(request.url.queryParameters['date'], formatIsoDate(DateTime.now()));
    expect(find.text('Time'), findsOneWidget);
    expect(find.text('Visits'), findsOneWidget);
    expect(find.text('gathering title'), findsOneWidget);
    expect(find.text('Gathering 11'), findsOneWidget);
    expect(find.text('Abdulahi Shukri Zakir'), findsOneWidget);
    expect(find.text('SCHEDULED'), findsNWidgets(3));
    expect(find.text('Lekatit'), findsNWidgets(3));
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('11:00'), findsOneWidget);
    expect(find.text('16:00'), findsOneWidget);

    await tester.tap(find.text('Abdulahi Shukri Zakir'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('farmer-visits-list')), findsOneWidget);
  });

  testWidgets('check-in and check-out follow the attendance punch', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        region: 'ET01',
        woreda: 'ET010108',
        kebele: 'ET01010805',
      ),
    );
    final _PunchScript script = _PunchScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check-In'), findsOneWidget);
    expect(find.text('Check-Out'), findsNothing);
    expect(
      _buttonFill(tester, const Key('home-check-in')),
      const Color(0xFFFFFFFF),
    );
    final http.Request today = script.requests.singleWhere(
      (http.Request request) =>
          request.url.path.endsWith('/attendance-punches/today'),
    );
    expect(today.method, 'GET');

    await tester.tap(find.text('Check-In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check-In').last);
    await tester.pumpAndSettle();

    final http.Request punchIn = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/attendance-punches'),
    );
    final Map<String, Object?> punchInBody =
        jsonDecode(punchIn.body) as Map<String, Object?>;
    expect(punchInBody['action'], 'Punch In');
    expect(punchInBody['punched_date'], formatIsoDate(DateTime.now()));
    expect(
      punchInBody['punched_time'],
      matches(RegExp(r'^\d{2}:\d{2}:\d{2}$')),
    );
    expect(punchInBody['region'], 'ET01');
    expect(punchInBody['zone'], 'ET0101');
    expect(punchInBody['woreda'], 'ET010108');
    expect(punchInBody['kebele'], 'ET01010805');
    expect(punchInBody['lat'], 0);
    expect(punchInBody['lng'], 0);
    expect(find.text('Check-In'), findsNothing);
    expect(find.text('Check-Out'), findsOneWidget);
    expect(find.text('Checked-In'), findsOneWidget);
    expect(find.byKey(const Key('home-work-ring')), findsOneWidget);
    expect(
      _buttonFill(tester, const Key('home-check-out')),
      const Color(0xFFFFDB00),
    );

    await tester.tap(find.text('Check-Out').first);
    await tester.pumpAndSettle();
    expect(
      _buttonFill(tester, const Key('attendance-check-out')),
      const Color(0xFFFFDB00),
    );
    await tester.tap(find.text('Check-Out').last);
    await tester.pumpAndSettle();

    final http.Request punchOut = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/attendance-punches'),
    );
    final Map<String, Object?> punchOutBody =
        jsonDecode(punchOut.body) as Map<String, Object?>;
    expect(punchOutBody['action'], 'Punch Out');
    expect(punchOutBody.containsKey('kebele'), isFalse);
    expect(punchOutBody['region'], 'ET01');
    expect(punchOutBody['zone'], 'ET0101');
    expect(punchOutBody['woreda'], 'ET010108');
    expect(find.text('Attendance recorded'), findsOneWidget);
    expect(find.text('Today you worked for'), findsOneWidget);
    expect(find.text(script.hoursLogged), findsOneWidget);
    expect(
      _buttonFill(tester, const Key('attendance-done')),
      const Color(0xFFFFDB00),
    );

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Check-In'), findsNothing);
    expect(find.text('Check-Out'), findsNothing);
    expect(find.text('Attendance recorded'), findsNothing);
    expect(find.text('Checked-Out'), findsOneWidget);
    expect(find.text('Worked'), findsOneWidget);
    expect(find.text(script.hoursLogged), findsOneWidget);
    expect(find.byKey(const Key('home-work-ring')), findsOneWidget);
    expect(
      script.requests.where(
        (http.Request request) =>
            request.method == 'POST' &&
            request.url.path.endsWith('/attendance-punches'),
      ),
      hasLength(2),
    );
  });

  testWidgets('punch uses /me when the saved place and profile/me are empty', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'lami@gmail.com',
        fullName: 'Lami Kuma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        serverBody: '{"data":{"user":{"user":"7c5c9f2c802bf1661583d997f0e9819f@iam.internal"}}}',
      ),
    );
    final _PunchScript script = _PunchScript()
      ..profileMissing = true
      ..mePlace = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final http.Request listed = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'GET' &&
          request.url.path.endsWith('/attendance-punches'),
    );
    expect(listed.url.queryParameters['kebele'], '41006888010');

    await tester.tap(find.text('Check-In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check-In').last);
    await tester.pumpAndSettle();

    final http.Request punchIn = script.requests.lastWhere(
      (http.Request request) =>
          request.method == 'POST' &&
          request.url.path.endsWith('/attendance-punches'),
    );
    final Map<String, Object?> body =
        jsonDecode(punchIn.body) as Map<String, Object?>;
    expect(body['region'], 'ET04');
    expect(body['zone'], 'ET0410');
    expect(body['woreda'], 'ET041006');
    expect(body['kebele'], '41006888010');
    expect(find.text('Check-Out'), findsOneWidget);
  });

  testWidgets('already punched today follows the registry duplicate', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        region: 'ET01',
        woreda: 'ET010108',
        kebele: 'ET01010805',
      ),
    );
    final _PunchScript script = _PunchScript()..hideToday = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Check-In'), findsOneWidget);

    await tester.tap(find.text('Check-In'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check-In').last);
    await tester.pumpAndSettle();

    expect(find.text('Check-In'), findsNothing);
    expect(find.text('Check-Out'), findsOneWidget);
    expect(find.byKey(const Key('app-error-alert')), findsNothing);

    await tester.tap(find.text('Check-Out').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check-Out').last);
    await tester.pumpAndSettle();

    expect(find.text('Attendance recorded'), findsOneWidget);
    expect(find.byKey(const Key('app-error-alert')), findsNothing);
  });

  testWidgets('today punch rows block a second check-in or check-out', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        region: 'ET01',
        woreda: 'ET010108',
        kebele: 'ET01010805',
      ),
    );
    final String today = formatIsoDate(DateTime.now());
    final _PunchScript checkedIn = _PunchScript()
      ..next = 'Punch Out'
      ..checkIn = '08:15:00'
      ..punchedDate = today;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: checkedIn,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check-In'), findsNothing);
    expect(find.text('Check-Out'), findsOneWidget);
    expect(
      checkedIn.requests.where(
        (http.Request request) =>
            request.method == 'POST' &&
            request.url.path.endsWith('/attendance-punches'),
      ),
      isEmpty,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    final AppDatabase closedDatabase = AppDatabase.memory();
    addTearDown(closedDatabase.close);
    await AccountStore(closedDatabase).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        region: 'ET01',
        woreda: 'ET010108',
        kebele: 'ET01010805',
      ),
    );
    final _PunchScript checkedOut = _PunchScript()
      ..next = 'Punch In'
      ..checkIn = '08:15:00'
      ..checkOut = '17:02:11'
      ..hoursLogged = '8h 47m'
      ..punchedDate = today;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(closedDatabase),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: checkedOut,
              baseUrl: 'https://example.test',
              credentials: AccountStore(closedDatabase),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Check-In'), findsNothing);
    expect(find.text('Check-Out'), findsNothing);
    expect(find.text('Attendance recorded'), findsNothing);
    expect(find.text('Checked-Out'), findsOneWidget);
    expect(find.text('Worked'), findsOneWidget);
    expect(find.text('8h 47m'), findsOneWidget);
    expect(find.byKey(const Key('home-work-ring')), findsOneWidget);
    expect(
      checkedOut.requests.where(
        (http.Request request) =>
            request.method == 'POST' &&
            request.url.path.endsWith('/attendance-punches'),
      ),
      isEmpty,
    );
  });

  test('agent login stores the token and then loads /me', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final _DaScript script = _DaScript();
    final AuthRepository repository = AuthRepository(
      api: AuthApi(
        ApiClient(
          client: script,
          baseUrl: 'https://example.test',
          credentials: AccountStore(database),
        ),
      ),
      accounts: AccountStore(database),
      connectivity: _Online(),
    );

    final AuthAttempt attempt = await repository.agentLogin(
      email: 'da-agent@services.com',
      password: 'secret',
    );

    expect(attempt.entered, isTrue);
    expect(script.paths, <String>[
      '/v1/da-services/sso/login',
      '/v1/da-services/me',
    ]);
    expect(script.loginBody['username'], 'da-agent@services.com');
    expect(script.loginBody['password'], 'secret');
    expect(script.loginBody['key'], 'agent');
    expect(script.meAuthorization, 'Bearer token-1');
    expect(script.meCookie, 'sid=agent-session');
    expect(script.meCsrf, 'csrf-1');
    final LocalAccount? saved = await AccountStore(database).read();
    expect(saved?.token, 'token-1');
    expect(saved?.sessionId, 'agent-session');
    expect(saved?.csrfToken, 'csrf-1');
    expect(saved?.fullName, 'DA Agent');
    expect(saved?.phone, '+251911234567');
    expect(saved?.role, 'Development Agent');
    expect(saved?.kebele, isEmpty);
    expect(await AccountStore(database).bearerToken(), 'token-1');
  });

  test('grievance list and summary parse the registry payload', () {
    final List<DaGrievanceTicket> tickets = grievancesFromResponse(
      <String, Object?>{
        'data': <Object>[
          <String, Object?>{
            'category': 'Other',
            'complainant_name': 'IVR Caller',
            'created_at': '2026-11-10 12:27:08.473224',
            'location': null,
            'status': 'Assigned',
            'subject': 'Grievance registered through the IVR helpline.',
            'ticket_id': 'Z-006-0001-0',
            'ticket_number': 'Z-006-0001-0',
          },
          <String, Object?>{'subject': 'missing ticket'},
        ],
      },
    );
    expect(tickets, hasLength(1));
    expect(tickets.first.ticketId, 'Z-006-0001-0');
    expect(tickets.first.location, isEmpty);
    expect(tickets.first.complainant, 'IVR Caller');
    expect(tickets.first.submittedLabel, '10 Nov 2026');

    final List<DaGrievanceTicket> page = grievancesFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'items': <Object>[
            <String, Object?>{
              'description': 'testshikha',
              'grievance_type_name': 'Price',
              'location':
                  'Lekatit, Shire Endaslasie town, North Western, Tigray',
              'service_category': 'Agricultural inputs',
              'status': 'In Progress',
              'submitted_on': '2026-12-06 15:19:19.464197',
              'submitter_name': 'Suresh Saheb',
              'ticket_number': '0-C01-0003-0',
            },
          ],
          'pagination': <String, Object?>{'page': 1, 'total_count': 1},
        },
      },
    );
    expect(page, hasLength(1));
    expect(page.first.ticketId, '0-C01-0003-0');
    expect(page.first.subject, 'testshikha');
    expect(page.first.category, 'Agricultural inputs');
    expect(page.first.complainant, 'Suresh Saheb');
    expect(page.first.status, 'In Progress');
    expect(page.first.submittedLabel, '6 Dec 2026');
    expect(page.first.kebele, 'Lekatit');
    expect(page.first.crop, isEmpty);

    final List<DaGrievanceCard> cards = grievanceCardsFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'cards': <Object>[
            <String, Object?>{
              'count': 74,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'All',
              'order': 1,
              'status': 'All',
            },
            <String, Object?>{
              'count': 0,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'Submitted',
              'order': 2,
              'status': 'Submitted',
            },
            <String, Object?>{
              'count': 49,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'Assigned',
              'order': 3,
              'status': 'Assigned',
            },
            <String, Object?>{
              'count': 2,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'Reopened',
              'order': 4,
              'status': 'Reopened',
            },
            <String, Object?>{
              'count': 9,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'In Progress',
              'order': 5,
              'status': 'In Progress',
            },
            <String, Object?>{
              'count': 0,
              'is_open': 0,
              'is_terminal': 1,
              'label': 'Duplicates',
              'order': 6,
              'status': 'Duplicate',
            },
            <String, Object?>{
              'count': 4,
              'is_open': 0,
              'is_terminal': 1,
              'label': 'Rejected',
              'order': 7,
              'status': 'Rejected',
            },
            <String, Object?>{
              'count': 4,
              'is_open': 1,
              'is_terminal': 0,
              'label': 'Resolved',
              'order': 8,
              'status': 'Resolved',
            },
            <String, Object?>{
              'count': 6,
              'is_open': 0,
              'is_terminal': 1,
              'label': 'Closed',
              'order': 9,
              'status': 'Closed',
            },
          ],
        },
        'message': 'Success',
        'status': 'success',
      },
    );
    expect(
      cards.map((DaGrievanceCard card) => '${card.label} ${card.count}'),
      <String>[
        'All 74',
        'Submitted 0',
        'Assigned 49',
        'Reopened 2',
        'In Progress 9',
        'Duplicates 0',
        'Rejected 4',
        'Resolved 4',
        'Closed 6',
      ],
    );
  });

  test('grievance detail and timeline parse the registry payload', () {
    final DaGrievanceDetail? detail = grievanceDetailFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'assigned_to': 'almaz.worku@mdtb.gov.et',
          'category': 'Credit',
          'complainant_id': '',
          'complainant_name': 'sanat Farmer  Testest',
          'complainant_role': 'Individual Farmer',
          'created_at': null,
          'description': 'credit score is high',
          'region': null,
          'resolution': null,
          'resolved_at': null,
          'sla_consumed_percent': 205,
          'sla_due_date': '2026-11-10T10:35:23.158310Z',
          'status': 'Reopened',
          'subcategory': 'Interest Rate Discrepancy',
          'subject': 'credit score is high',
          'ticket_id': '0-004-0005-0',
          'ticket_number': '0-004-0005-0',
          'timeline': <Object>[
            <String, Object?>{
              'action': 'submission',
              'actor': 'sanat Farmer  Testest',
              'detail': 'credit score is high',
              'timestamp': '2026-11-09T10:22:23.042819Z',
            },
          ],
          'updated_at': null,
          'woreda': 'kebele-ET010308101005',
        },
      },
    );
    expect(detail, isNotNull);
    expect(detail!.ticketId, '0-004-0005-0');
    expect(detail.subject, 'credit score is high');
    expect(detail.category, 'Credit');
    expect(detail.complainant, 'sanat Farmer  Testest');
    expect(detail.role, 'Individual Farmer');
    expect(detail.location, 'kebele-ET010308101005');
    expect(detail.status, 'Reopened');
    expect(detail.submittedLabel, '9 Nov 2026');
    expect(detail.slaDueLabel, '10 Nov 2026');
    expect(detail.timeline, hasLength(1));

    final List<DaGrievanceEvent> timeline = grievanceTimelineFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'action': 'submission',
            'actor': 'sanat Farmer  Testest',
            'detail': 'credit score is high',
            'timestamp': '2026-11-09T10:22:23.042819Z',
          },
          <String, Object?>{
            'action': 'escalation',
            'actor': 'Administrator',
            'detail': 'Case escalated to Senior Nodal Officer',
            'timestamp': '2026-11-10T11:32:05.378795Z',
          },
        ],
      },
    );
    expect(timeline.map((DaGrievanceEvent event) => event.action), <String>[
      'submission',
      'escalation',
    ]);
    expect(timeline.last.detail, 'Case escalated to Senior Nodal Officer');

    final DaGrievanceDetail?
    live = grievanceDetailFromResponse(<String, Object?>{
      'status': 'success',
      'data': <String, Object?>{
        'description':
            'testing raise grievence 7 dec\n\nVoice grievance - please listen.',
        'grievance_type_name': 'Late delivery',
        'location': 'Lekatit, Shire Endaslasie town, North Western, Tigray',
        'service_category': 'Agricultural inputs',
        'sla': <String, Object?>{
          'sla_due_date': '2026-12-15T09:06:05.294172Z',
          'sla_start_at': '2026-12-07T09:06:05.294172Z',
        },
        'status': 'In Progress',
        'submitter': <String, Object?>{
          'name': 'Anonymous Submitter',
          'submitter_type': 'Development Agent',
        },
        'ticket_number': '0-C01-0004-0',
        'attachments': <Object>[
          <String, Object?>{
            'file_name': 'group.png',
            'file_size': 12729,
            'name': 'GR-ATT-002870',
          },
        ],
        'timeline': <Object>[
          <String, Object?>{
            'author_name': 'Suresh Saheb',
            'author_role': 'Development Agent',
            'body': 'testing raise grievence 7 dec',
            'created_on': '2026-12-07T09:06:05.494247Z',
            'entry_type': 'submission',
          },
        ],
      },
    });
    expect(live?.ticketId, '0-C01-0004-0');
    expect(live?.subject, 'testing raise grievence 7 dec');
    expect(live?.category, 'Agricultural inputs');
    expect(live?.complainant, 'Anonymous Submitter');
    expect(live?.role, 'Development Agent');
    expect(live?.status, 'In Progress');
    expect(live?.submittedLabel, '7 Dec 2026');
    expect(live?.slaDueLabel, '15 Dec 2026');
    expect(live?.timeline.single.actor, 'Suresh Saheb');
    expect(live?.timeline.single.action, 'submission');
    expect(live?.attachments.single.id, 'GR-ATT-002870');
    expect(live?.attachments.single.name, 'group.png');
    expect(live?.attachments.single.sizeLabel, '12 KB');

    final List<DaGrievanceAttachment> listed = grievanceAttachmentsFromResponse(
      <String, Object?>{
        'data': <Object>[
          <String, Object?>{
            'file_name': 'voice-note-20261207-090353.mp3',
            'mime_type': 'audio/mpeg',
            'name': 'GR-ATT-002871',
            'size_bytes': 18432,
          },
        ],
      },
    );
    expect(listed.single.id, 'GR-ATT-002871');
    expect(listed.single.name, 'voice-note-20261207-090353.mp3');
    expect(listed.single.sizeLabel, '18 KB');
  });

  test('grievance options and kebeles parse the registry payload', () {
    final DaGrievanceOptions? options = grievanceOptionsFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'categories': <Object>[
            <String, Object?>{
              'code': '004',
              'label': 'Credit',
              'subcategories': <String>[
                'Interest Rate Discrepancy',
                'Loan Disbursement Delay',
              ],
              'value': 'Credit',
            },
            <String, Object?>{
              'label': 'Fertilizer',
              'subcategories': <String>['Fertilizer insufficient'],
              'value': 'Fertilizer',
            },
          ],
          'submitter_types': <Object>[
            <String, Object?>{
              'code': 'DA',
              'description': null,
              'type_name': 'Development Agent',
            },
            <String, Object?>{'code': 'IND', 'type_name': 'Individual Farmer'},
          ],
        },
      },
    );
    expect(options, isNotNull);
    expect(options!.submitterTypes.first.label, 'Development Agent');
    expect(options.categories.first.subcategories, <String>[
      'Interest Rate Discrepancy',
      'Loan Disbursement Delay',
    ]);
    final DaGrievanceOptions? objects = grievanceOptionsFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'categories': <Object>[
            <String, Object?>{
              'label': 'Credit',
              'grievance_types': <Object>[
                <String, Object?>{'label': 'Loan Disbursement Delay'},
              ],
            },
          ],
        },
      },
    );
    expect(objects?.categories.single.subcategories, <String>[
      'Loan Disbursement Delay',
    ]);
    final DaGrievanceOptions? catalog = grievanceOptionsFromResponse(
      <String, Object?>{
        'data': <String, Object?>{
          'service_categories': <Object>[
            <String, Object?>{
              'category_name': 'Land and tenure',
              'code': 'C05',
              'sort_order': 5,
            },
            <String, Object?>{
              'category_name': 'Credit',
              'code': '004',
              'sort_order': 4,
            },
            <String, Object?>{
              'category_name': 'Land and Tenure',
              'code': '009',
              'sort_order': 9,
            },
          ],
          'grievance_types': <Object>[
            <String, Object?>{
              'service_category': 'Credit',
              'type_name': 'Interest Rate Discrepancy',
            },
            <String, Object?>{
              'service_category': 'Land and tenure',
              'type_name': 'Boundary',
            },
            <String, Object?>{
              'service_category': 'Land and Tenure',
              'type_name': 'Boundary Dispute',
            },
          ],
          'submitter_types': <Object>[
            <String, Object?>{'code': 'DA', 'type_name': 'Development Agent'},
          ],
        },
      },
    );
    expect(
      catalog?.categories.map((DaGrievanceCategoryOption item) => item.label),
      <String>['Credit', 'Land and tenure'],
    );
    expect(
      catalog?.categories
          .firstWhere(
            (DaGrievanceCategoryOption item) => item.label == 'Land and tenure',
          )
          .subcategories,
      <String>['Boundary', 'Boundary Dispute'],
    );
    final DaGrievanceCategoryOption land = catalog!.categories.firstWhere(
      (DaGrievanceCategoryOption item) => item.label == 'Land and tenure',
    );
    expect(land.categoryForType('Boundary'), 'Land and tenure');
    expect(land.categoryForType('Boundary Dispute'), 'Land and Tenure');
    expect(
      catalog?.categories
          .firstWhere(
            (DaGrievanceCategoryOption item) => item.label == 'Credit',
          )
          .subcategories,
      <String>['Interest Rate Discrepancy'],
    );
    expect(
      grievanceFailureText(
        const ApiResult(
          statusCode: 422,
          status: ApiStatus.invalid,
          body: '{"code":"VALIDATION_ERROR","details":{"":"Grievance type Interest Rate Discrepancy belongs to category Credit, not Land and tenure."},"message":"Validation failed"}',
        ),
      ),
      'Grievance type Interest Rate Discrepancy belongs to category Credit, not Land and tenure.',
    );

    final List<DaKebeleArea> areas = grievanceAreasFromResponse(
      <String, Object?>{
        'areas': <Object>[
          <String, Object?>{
            'area_id': 'kebele-ET030403101001',
            'area_name': 'Kutaber',
            'code': 'ET030403101001',
          },
          <String, Object?>{
            'area_id': 'kebele-ET030403888006',
            'area_name': 'Abaselama',
            'code': 'ET030403888006',
          },
        ],
      },
    );
    expect(areas, hasLength(2));
    expect(matchGrievanceKebele(areas, 'Kutaber')?.code, 'ET030403101001');
    final List<DaKebeleArea> regions = grievanceAreasFromResponse(
      <String, Object?>{
        'areas': <Object>[
          <String, Object?>{
            'area_id': 'region-ET04',
            'area_name': 'Oromia',
            'code': 'ET04',
            'depth': 2,
            'is_group': 1,
            'level_name': 'Region',
            'parent_administrative_area': 'ETH',
            'path_code': 'ET.ET04',
          },
        ],
      },
    );
    expect(regions.single.id, 'region-ET04');
    expect(regions.single.name, 'Oromia');
    expect(regions.single.code, 'ET04');
    expect(
      grievanceWoredaParent(<String, Object?>{
        'data': <String, Object?>{
          'agent': <String, String>{'woreda': 'woreda-ET030403'},
        },
      }),
      'woreda-ET030403',
    );
    expect(woredaAreaId('ET030403'), 'woreda-ET030403');
    expect(woredaAreaId('ET01010805'), 'woreda-ET010108');
    expect(
      grievanceAdministrativeArea(areaId: '', code: 'ET01010805'),
      'ET01010805',
    );
    expect(
      grievanceAdministrativeArea(areaId: '', code: 'ET030403101001'),
      'ET030403101001',
    );
    expect(
      grievanceAdministrativeArea(
        areaId: 'kebele-ET030403101001',
        code: 'ET01010805',
      ),
      'ET030403101001',
    );
    expect(
      grievanceRaisedTicketId(
        const ApiResult(
          statusCode: 200,
          status: ApiStatus.success,
          json: <String, Object?>{
            'status': 'success',
            'message': 'Success',
            'data': <String, Object?>{
              'status': 'Submitted',
              'ticket_number': '0-C01-0006-0',
              'client_submission_uuid': 'da99eefb-6c2e-4764-84a0-f69bef30920a',
              'attachments': <Object>[
                <String, Object?>{
                  'attachment': 'GR-ATT-002934',
                  'file_name': 'group.png',
                  'mime_type': 'image/png',
                },
                <String, Object?>{
                  'attachment': 'GR-ATT-002935',
                  'file_name': 'voice-note-20261208-070315.mp3',
                  'mime_type': 'audio/mpeg',
                },
              ],
            },
          },
        ),
      ),
      '0-C01-0006-0',
    );
    expect(
      grievanceWasRaised(
        const ApiResult(
          statusCode: 400,
          status: ApiStatus.badRequest,
          json: <String, Object?>{
            'status': 'success',
            'message': 'Success',
            'data': <String, Object?>{
              'message': 'Grievance submitted',
              'ticket_id': '2-004-0007-0',
              'ticket_number': '2-004-0007-0',
            },
          },
        ),
      ),
      isTrue,
    );
    expect(
      grievanceRaisedTicketId(
        const ApiResult(
          statusCode: 200,
          status: ApiStatus.success,
          json: <String, Object?>{
            'data': <String, Object?>{'ticket_number': '2-004-0007-0'},
          },
        ),
      ),
      '2-004-0007-0',
    );
    expect(matchGrievanceKebele(areas, 'ET01010805')?.id, isNull);
    expect(
      grievanceFailureText(
        const ApiResult(
          statusCode: 400,
          status: ApiStatus.badRequest,
          message: 'Failed to submit',
          json: <String, Object?>{
            'status': 'error',
            'message': 'Failed to submit',
            'details': <String, Object?>{
              'grievance_type': <String>['Select a grievance type.'],
            },
          },
        ),
      ),
      'Select a grievance type.',
    );
  });

  test('summary and today parse the registry payload', () {
    final ({String from, String to}) range = dashboardRange(
      DateTime(2026, 11, 4),
    );
    expect(range.from, '2026-10-06');
    expect(range.to, '2026-11-04');
    expect(
      dashboardRange(DateTime(2026, 11, 4), SummarySpan.last7).from,
      '2026-10-29',
    );
    expect(
      dashboardRange(DateTime(2026, 11, 4), SummarySpan.quarter).from,
      '2026-10-01',
    );
    expect(
      dashboardRange(DateTime(2026, 11, 4), SummarySpan.year).from,
      '2026-01-01',
    );
    final DateTime today = DateTime(2026, 12, 11);
    expect(dashboardRange(today).to, '2026-12-11');
    expect(dashboardRange(today, SummarySpan.last7), (
      from: '2026-12-05',
      to: '2026-12-11',
    ));
    expect(dashboardRange(today, SummarySpan.last30), (
      from: '2026-11-12',
      to: '2026-12-11',
    ));
    expect(dashboardRange(today, SummarySpan.last90), (
      from: '2026-09-13',
      to: '2026-12-11',
    ));
    expect(dashboardRange(today, SummarySpan.quarter), (
      from: '2026-10-01',
      to: '2026-12-11',
    ));
    expect(dashboardRange(today, SummarySpan.year), (
      from: '2026-01-01',
      to: '2026-12-11',
    ));

    final DaSummary? summary = summaryFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'visits': <String, Object?>{
          'completed': 0,
          'in_progress': 0,
          'missed': 0,
          'planned': 1,
          'rescheduled': 0,
        },
        'tasks': <String, Object?>{
          'done': 0,
          'due_today': 0,
          'open': 0,
          'urgent': 0,
        },
        'sync': <String, Object?>{
          'conflicts': 0,
          'failed': 0,
          'last_received_at': '2026-11-04T10:56:25.268484',
          'server_pending': 0,
        },
      },
    });
    expect(
      visitListTotal(<String, Object?>{
        'data': <Object>[],
        'meta': <String, Object?>{'total': 0, 'limit': 500, 'start': 0},
      }),
      0,
    );
    expect(
      visitListTotal(<String, Object?>{
        'data': <Object>[],
        'meta': <String, Object?>{'total': 6},
      }),
      6,
    );
    expect(
      grievanceRaisedCount(<String, Object?>{
        'data': <String, Object?>{
          'cards': <Object>[
            <String, Object?>{
              'count': 15,
              'label': 'All',
              'order': 1,
              'status': 'All',
            },
            <String, Object?>{
              'count': 15,
              'label': 'In Progress',
              'order': 4,
              'status': 'In Progress',
            },
          ],
        },
      }),
      15,
    );
    expect(summary?.visitsCompleted, 0);
    expect(summary?.visitsPlanned, 1);
    expect(summary?.tasksOpen, 0);
    expect(summary?.tasksDone, 0);
    expect(summary?.tasksUrgent, 0);
    expect(summary?.tasksDueToday, 0);
    expect(summary?.syncClear, isTrue);
    expect(
      receivedAgo(summary?.lastReceivedAt, DateTime(2026, 11, 4, 11, 24, 25)),
      (unit: ReceivedUnit.minutes, count: 28),
    );

    final DaAgent? placed = agentFromMe(<String, Object?>{
      'data': <String, Object?>{
        'role_label': 'Development Agent',
        'user': <String, String>{'name': 'DA Agent'},
        'agent': <String, String>{
          'first_name': 'Tadesse',
          'last_name': 'Alemu',
          'kebele': 'Bako Tibe',
          'woreda': 'Bako Tibe',
          'region': 'Oromia',
        },
      },
    });
    expect(placed?.name, 'Tadesse Alemu');
    expect(placed?.kebele, 'Bako Tibe');
    expect(placed?.woreda, 'Bako Tibe');
    expect(placed?.region, 'Oromia');
    expect(placed?.roleLabel, 'Development Agent');

    final List<DaPlanItem> plan = planFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'items': <Object>[
          <String, Object?>{
            'id': 'DA-VIS-2026-0000096',
            'title': 'Farm visit',
            'subtitle': 'Planning-round crop survey',
            'time': '09:00',
            'status': 'Overdue',
          },
        ],
      },
    });
    expect(plan, hasLength(1));
    expect(plan.first.time, '09:00');
    expect(plan.first.status, 'Overdue');

    final List<DaVisit> visits = visitsFromResponse(<String, Object?>{
      'data': <Object>[
        <String, Object?>{
          'name': 'DA-VIS-2026-0000096',
          'farmer_id': '9a2ddcb2-1d06-451c-9c09-5151f8107b14',
          'kebele': null,
          'purpose': 'Planning-round crop survey — record plot boundary and crop split',
          'ui_status': 'Planned',
          'planner_status': 'overdue',
          'physical_status': 'Planned',
          'scheduled_at': '2026-11-04T09:00:00',
        },
      ],
    });
    expect(visits, hasLength(1));
    expect(visits.first.farmerId, '9a2ddcb2-1d06-451c-9c09-5151f8107b14');
    expect(visits.first.kebele, isEmpty);
    expect(visits.first.scheduledAt, DateTime(2026, 11, 4, 9));
    final List<DaVisit> dated = visitsFromResponse(<String, Object?>{
      'data': <Object>[
        <String, Object?>{
          'farmer_id': 'FR-670527974506',
          'farmer_name': 'Abdulahi Shukri Zakir',
          'kebele': 'ET01010805',
          'name': 'DA-VIS-2026-0000577',
          'physical_status': 'Physical Visit Complete',
          'purpose': 'E2E outcome note Lekatit',
          'scheduled_at': '2026-11-30 09:00:00',
          'farmer_confirmation': 'Unknown',
        },
        <String, Object?>{
          'farmer_id': 'FR-980574031704',
          'farmer_name': 'Kedija Jemal Redwan',
          'name': 'DA-VIS-2026-0000578',
          'physical_status': 'Planned',
          'purpose': 'E2E-VISITS-20261130 DA Lekatit batch plan',
          'scheduled_at': '2026-11-30 09:00:00',
        },
      ],
    });
    expect(dated, hasLength(2));
    expect(dated.first.farmerName, 'Abdulahi Shukri Zakir');
    expect(dated.first.farmerId, 'FR-670527974506');
    expect(dated.first.name, 'DA-VIS-2026-0000577');
    expect(dated.first.physicalStatus, 'Physical Visit Complete');
    expect(dated.first.confirmation, 'Unknown');
    expect(dated.first.scheduledAt, DateTime(2026, 11, 30, 9));
    expect(dated[1].farmerName, 'Kedija Jemal Redwan');
    expect(dated[1].physicalStatus, 'Planned');
    final List<DaVisit> split = visitsFromResponse(<String, Object?>{
      'data': <Object>[
        <String, Object?>{
          'name': 'DA-VIS-2026-0000537',
          'farmer_id': 'FR-7578273763',
          'scheduled_date': '2026-12-23',
          'scheduled_time': '11:11:00',
        },
      ],
    });
    expect(split.single.scheduledAt, DateTime(2026, 12, 23, 11, 11));
    final List<DaVisit> shortTime = visitsFromResponse(<String, Object?>{
      'data': <Object>[
        <String, Object?>{
          'name': 'DA-VIS-2026-0000538',
          'scheduled_date': '2026-12-23',
          'scheduled_time': '11:11',
        },
      ],
    });
    expect(shortTime.single.scheduledAt, DateTime(2026, 12, 23, 11, 11));
    final VisitCounts counts = visitCounts(visits);
    expect(counts.planned, 0);
    expect(counts.overdue, 1);
    expect(counts.completed, 0);
    expect(counts.missed, 0);
    expect(counts.onTimePercent, isNull);

    final List<RegistryFarmer> farmers = farmersFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'farmers': <Object>[
          <String, Object?>{
            'farmer_id': '441863fc-7a09-48a4-aaf5-c11a3c483871',
            'farmer_name': 'Genet Bekele Mulugeta',
            'kebele': 'Lekatit',
            'phone': '+251977961714',
            'reg_id': 'FR-763298575803',
            'region': 'Tigray',
            'woreda': 'Shire Endaslasie town',
          },
          <String, Object?>{
            'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
            'farmer_name': 'Zewditu Bekele Mulugetaa',
            'kebele': 'Lekatit',
            'reg_id': 'FR-297590870792',
            'woreda': 'Shire Endaslasie town',
          },
          <String, Object?>{'farmer_id': 'empty'},
        ],
        'total': 2,
      },
    });
    expect(farmers, hasLength(2));
    expect(farmers.first.name, 'Genet Bekele Mulugeta');
    expect(farmers.first.initials, 'GB');
    expect(
      farmers.first.meta,
      'FR-763298575803 · Lekatit, Shire Endaslasie town',
    );
    expect(farmers.first.phone, '+251977961714');
    expect(farmers[1].regId, 'FR-297590870792');
    expect(
      farmersTotalFromResponse(<String, Object?>{
        'data': <String, Object?>{'farmers': <Object>[], 'total': 2},
      }),
      2,
    );

    final List<RegistryFarmer> listed = farmersFromResponse(<String, Object?>{
      'data': <Object>[
        <String, Object?>{
          'birth_date': null,
          'created_at': '2026-11-30T04:22:31.280760',
          'education_level': 'PRIMARY',
          'first_name': 'Abdulahi',
          'foundational_id': '1799565982785187',
          'functional_record_id': 'FR-670527974506',
          'gender': 'MALE',
          'internal_record_id': 'c0b776f0-67f9-4ea1-a627-9c4642d047b9',
          'kebele_name': 'Lekatit',
          'last_approved_at': '2026-11-30T04:23:55.178796',
          'last_name': 'Zakir',
          'middle_name': 'Shukri',
          'primary_phone_number': '+251913176036',
          'record_name': 'Abdulahi Shukri Zakir',
          'region_name': 'Tigray',
          'total_land_area': '2.25',
          'total_plots': '1',
          'woreda_name': 'Shire Endaslasie town',
          'zone_name': 'North Western',
        },
      ],
      'meta': <String, Object?>{'number_of_items': 26, 'number_of_pages': 3},
    });
    expect(listed, hasLength(1));
    expect(listed.first.name, 'Abdulahi Shukri Zakir');
    expect(listed.first.regId, 'FR-670527974506');
    expect(listed.first.farmerId, 'c0b776f0-67f9-4ea1-a627-9c4642d047b9');
    expect(listed.first.kebele, 'Lekatit');
    expect(listed.first.woreda, 'Shire Endaslasie town');
    expect(listed.first.region, 'Tigray');
    expect(listed.first.zone, 'North Western');
    expect(listed.first.phone, '+251913176036');
    expect(listed.first.landHectares, 2.25);
    expect(listed.first.plotCount, 1);
    expect(listed.first.registeredAt, '2026-11-30T04:23:55.178796');
    expect(
      farmersTotalFromResponse(<String, Object?>{
        'data': <Object>[],
        'meta': <String, Object?>{'number_of_items': 26, 'number_of_pages': 3},
      }),
      26,
    );
    expect(
      farmersPageCountFromResponse(<String, Object?>{
        'meta': <String, Object?>{'number_of_pages': 3},
      }),
      3,
    );

    final DaVisitDetail? detail = visitFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'name': 'DA-VIS-2026-0000145',
        'farmer_id': 'FR-297590870792',
        'kebele': 'ET01010805',
        'woreda': 'ET030403',
        'region': 'ET03',
        'purpose':
            'Planning-round crop survey — record plot boundary and crop split',
        'priority': 'Medium',
        'visit_type': 'Crop Survey',
        'duration_min': 45,
        'scheduled_at': '2026-11-05T09:00:00',
        'location_lat': 0.0,
        'location_lng': 0.0,
      },
    });
    expect(detail?.name, 'DA-VIS-2026-0000145');
    expect(detail?.farmerId, 'FR-297590870792');
    expect(detail?.place, 'ET01010805 · ET030403 · ET03');
    expect(detail?.priority, 'Medium');
    expect(detail?.visitType, 'Crop Survey');
    expect(detail?.outcome, '');
    expect(detail?.nextActionType, '');
    expect(detail?.durationMin, 45);
    expect(detail?.scheduledAt, DateTime(2026, 11, 5, 9));
    expect(visitFromResponse(<String, Object?>{'data': <Object>[]}), isNull);
    final DaVisitDetail? logged = visitFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'name': 'DA-VIS-2026-0000059',
        'visit_type': 'Crop Survey',
        'purpose': 'Armyworm infestation — inspect and agree next steps',
        'outcome': null,
        'farmer_confirmation': 'Unknown',
        'next_action_type': 'None',
        'next_action_date': null,
      },
    });
    expect(logged?.visitType, 'Crop Survey');
    expect(
      logged?.purpose,
      'Armyworm infestation — inspect and agree next steps',
    );
    expect(logged?.outcome, '');
    expect(logged?.nextActionType, 'None');
    expect(logged?.nextActionDate, isNull);
  });

  testWidgets('summary dropdown applies the last 7 days', (
    WidgetTester tester,
  ) async {
    SummarySpan? chosen;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Builder(
          builder: (BuildContext context) {
            return TextButton(
              onPressed: () async {
                chosen = await showSummaryRangeDialog(
                  context,
                  SummarySpan.last30,
                );
              },
              child: const Text('open'),
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Last 30 days'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Last 90 days'), findsOneWidget);
    expect(find.text('This quarter'), findsOneWidget);
    expect(find.text('This year'), findsOneWidget);

    await tester.tap(find.text('Last 7 days'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(chosen, SummarySpan.last7);
  });

  testWidgets('summary cards use the registry counts', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          daHomeProvider.overrideWith(_RegistryHome.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tadesse Alemu'), findsOneWidget);
    expect(find.text('TA'), findsOneWidget);
    expect(find.text('Development Agent · Bako Tibe'), findsOneWidget);
    expect(
      find.textContaining('Bako Tibe kebele · Meher season'),
      findsOneWidget,
    );
    expect(find.text('Visits completed'), findsOneWidget);
    expect(find.text('Follow ups completed'), findsOneWidget);
    expect(find.text('Advisories completed'), findsOneWidget);
    expect(find.text('Raised grievances'), findsOneWidget);
    expect(find.text('0'), findsWidgets);
    expect(find.text('Nothing planned for today'), findsOneWidget);
  });

  testWidgets('view calendar opens the registry visits', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        daId: 'DA-5167618350',
      ),
    );
    final _VisitScript script = _VisitScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          daHomeProvider.overrideWith(_RegistryHome.new),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View calendar'));
    await tester.pumpAndSettle();

    expect(find.byType(VisitPlannerPage), findsOneWidget);
    expect(script.paths, contains('/v1/da-services/visits'));
    expect(script.dates, contains(formatIsoDate(DateTime.now())));
    expect(find.text('DUE TODAY'), findsWidgets);
    expect(find.textContaining('9a2ddcb2'), findsWidgets);
    expect(find.text('09:00'), findsWidgets);
  });

  testWidgets('today plan calendar opens the farm visit planner', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Offline()),
          daHomeProvider.overrideWith(_RegistryHome.new),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('View calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View calendar'));
    await tester.pumpAndSettle();

    expect(find.byType(VisitPlannerPage), findsOneWidget);
    expect(find.text('Start farm visit'), findsWidgets);
  });

  testWidgets('summary cards and today plan open their screens', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
        daId: 'DA-5167618350',
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          daHomeProvider.overrideWith(_PlanHome.new),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _VisitScript(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Visits completed'));
    await tester.tap(find.text('Visits completed'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerVisitsPage), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Follow ups completed'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerVisitsPage), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Advisories completed'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerVisitsPage), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Raised grievances'));
    await tester.pumpAndSettle();
    expect(find.byType(DaGrievanceQueuePage), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Farm visit'));
    await tester.tap(find.text('Farm visit'));
    await tester.pumpAndSettle();
    expect(find.byType(VisitPlannerPage), findsOneWidget);
    expect(find.text('Start farm visit'), findsWidgets);
  });

  test('service badges count only unread notices for that service', () {
    final Map<String, int> counts = unreadServiceCounts(<RegistryNotice>[
      const RegistryNotice(
        id: '1',
        title: 'Broadcast',
        body: '',
        kind: 'Broadcast',
        read: false,
        at: '',
      ),
      const RegistryNotice(
        id: '2',
        title: 'Read broadcast',
        body: '',
        kind: 'Broadcast',
        read: true,
        at: '',
      ),
      const RegistryNotice(
        id: '3',
        title: 'Survey',
        body: '',
        kind: 'Survey',
        read: true,
        at: '',
      ),
      const RegistryNotice(
        id: '4',
        title: 'Approval',
        body: '',
        kind: 'Approval',
        read: false,
        at: '',
      ),
    ]);

    expect(counts['broadcast'], 1);
    expect(counts.containsKey('survey'), isFalse);
    expect(counts.containsKey('approval'), isFalse);
  });

  testWidgets('home service badge appears only for unread notices', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'DA Agent',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );

    final _NoticeBadgeScript script = _NoticeBadgeScript();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Broadcast'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();

    expect(
      script.paths.any((String path) => path.endsWith('/notifications')),
      isTrue,
    );
    expect(find.bySemanticsLabel('Broadcast, 1'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Survey'),
      400,
      scrollable: find
          .descendant(
            of: find.byType(SingleChildScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Survey'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'Survey,')), findsNothing);
  });

  testWidgets('home summary uses the last 30 day registry counts', (
    WidgetTester tester,
  ) async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    await AccountStore(database).save(
      const LocalAccount(
        email: 'da@example.com',
        fullName: 'Selamawit Tesfaye Girma',
        phone: '',
        passwordHash: 'hash',
        token: 'token',
        pending: false,
      ),
    );
    final _SummaryScript script = _SummaryScript();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: script,
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DashboardPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final ({String from, String to}) range = dashboardRange(DateTime.now());
    expect(script.visitQueries, isNotEmpty);
    final int initialVisitCalls = script.visitQueries.length;
    for (final Map<String, String> query in script.visitQueries) {
      expect(query['status'], 'Completed');
      expect(query['from'], range.from);
      expect(query['to'], range.to);
      expect(query['limit'], '500');
      expect(query['start'], '0');
      expect(query.containsKey('visit_type'), isFalse);
    }
    expect(
      script.paths.where((String path) => path.endsWith('/grievances/summary')),
      isNotEmpty,
    );
    expect(find.text('Visits completed'), findsOneWidget);
    expect(find.text('Follow ups completed'), findsOneWidget);
    expect(find.text('Advisories completed'), findsOneWidget);
    expect(find.text('Raised grievances'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('15'), findsOneWidget);

    await tester.tap(find.text('Last 30 days'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Last 7 days'));
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    final ({String from, String to}) week = dashboardRange(
      DateTime.now(),
      SummarySpan.last7,
    );
    expect(script.visitQueries.length, greaterThan(initialVisitCalls));
    for (final Map<String, String> query in script.visitQueries.skip(
      initialVisitCalls,
    )) {
      expect(query['status'], 'Completed');
      expect(query['from'], week.from);
      expect(query['to'], week.to);
      expect(query['limit'], '500');
      expect(query['start'], '0');
      expect(query.containsKey('visit_type'), isFalse);
    }
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
  });
}

class _NoticeBadgeScript extends http.BaseClient {
  final List<String> paths = <String>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    final Object body = request.url.path.endsWith('/notifications')
        ? <String, Object?>{
            'status': 'success',
            'data': <Object?>[
              <String, Object?>{
                'id': 'DA-NTF-1',
                'title': 'Field broadcast',
                'body': 'Unread',
                'kind': 'Broadcast',
                'read': false,
                'at': '2026-11-30T09:00:00',
              },
              <String, Object?>{
                'id': 'DA-NTF-2',
                'title': 'Survey done',
                'body': 'Read',
                'kind': 'Survey',
                'read': true,
                'at': '2026-11-30T08:00:00',
              },
            ],
          }
        : <String, Object?>{'status': 'success', 'data': <String, Object?>{}};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _SummaryScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<Map<String, String>> visitQueries = <Map<String, String>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    paths.add(path);
    if (path.endsWith('/visits')) {
      visitQueries.add(request.url.queryParameters);
    }
    final bool week =
        request.url.queryParameters['from'] ==
        dashboardRange(DateTime.now(), SummarySpan.last7).from;
    final List<Object?> visits = week
        ? <Object?>[
            <String, Object?>{'visit_type': 'Follow-up'},
            <String, Object?>{'visit_type': 'Advisory'},
            <String, Object?>{'visit_type': 'Crop Survey'},
          ]
        : <Object?>[
            <String, Object?>{'visit_type': 'Follow-up'},
            <String, Object?>{'visit_type': 'Follow-up'},
            <String, Object?>{'visit_type': 'Advisory'},
            <String, Object?>{'visit_type': 'Crop Survey'},
            <String, Object?>{'visit_type': 'Services'},
          ];
    final Object body = path.endsWith('/visits')
        ? <String, Object?>{
            'status': 'success',
            'data': visits,
            'meta': <String, Object?>{
              'total': visits.length,
              'limit': 500,
              'start': 0,
            },
          }
        : path.endsWith('/grievances/summary')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'cards': <Object>[
                <String, Object?>{
                  'count': 15,
                  'label': 'All',
                  'order': 1,
                  'status': 'All',
                },
              ],
            },
          }
        : path.endsWith('/today')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{'items': <Object>[]},
          }
        : <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'role_label': 'Development Agent',
              'user': <String, String>{'name': 'Selamawit Tesfaye Girma'},
            },
          };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _PlanHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async {
    return const DaHomeSnapshot(
      agentName: 'Tadesse Alemu',
      roleLabel: 'Development Agent',
      kebele: 'Bako Tibe',
      woreda: 'Bako Tibe',
      region: 'Oromia',
      plan: <DaPlanItem>[
        DaPlanItem(
          id: 'DA-VIS-2026-0000096',
          title: 'Farm visit',
          subtitle: 'Planning-round crop survey',
          time: '09:00',
          status: 'Overdue',
        ),
      ],
    );
  }
}

class _RegistryHome extends DaHomeNotifier {
  @override
  Future<DaHomeSnapshot> build() async {
    return DaHomeSnapshot(
      agentName: 'Tadesse Alemu',
      roleLabel: 'Development Agent',
      kebele: 'Bako Tibe',
      woreda: 'Bako Tibe',
      region: 'Oromia',
      summary: DaSummary(
        visitsCompleted: 0,
        visitsPlanned: 1,
        tasksOpen: 0,
        tasksDone: 0,
        tasksUrgent: 0,
        tasksDueToday: 0,
        syncPending: 0,
        syncFailed: 0,
        syncConflicts: 0,
        lastReceivedAt: DateTime.now().subtract(const Duration(minutes: 28)),
      ),
    );
  }
}

class _Offline implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => false;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _VisitListScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_visitList))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _visitList = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'farmer_id': 'FR-670527974506',
      'farmer_name': 'Abdulahi Shukri Zakir',
      'name': 'DA-VIS-2026-0000577',
      'physical_status': 'Physical Visit Complete',
      'scheduled_at': '2026-11-30 09:00:00',
    },
    <String, Object?>{
      'farmer_id': 'FR-980574031704',
      'farmer_name': 'Kedija Jemal Redwan',
      'name': 'DA-VIS-2026-0000578',
      'physical_status': 'Planned',
      'scheduled_at': '2026-11-30 09:00:00',
    },
  ],
};

const Map<String, Object?> _dayVisits = <String, Object?>{
  'status': 'success',
  'data': <Object?>[
    <String, Object?>{
      'name': 'DA-VIS-2026-0000577',
      'farmer_id': 'FR-670527974506',
      'farmer_name': 'Abdulahi Shukri Zakir',
      'kebele': 'Lekatit',
      'ui_status': 'Planned',
      'scheduled_at': '2026-11-30T11:00:00',
    },
  ],
};

const Map<String, Object?> _visitDetail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'name': 'DA-VIS-2026-0000577',
    'farmer_id': 'FR-670527974506',
    'kebele': 'Lekatit',
    'purpose': 'Field visit',
    'ui_status': 'Planned',
    'scheduled_at': '2026-11-30T11:00:00',
  },
};

const Map<String, Object?> _gatheringDetail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'name': 'DA-GATH-2026-0000581',
    'title': 'gathering title',
    'scheduled_at': '2026-11-30T09:00:00',
    'status': 'Planned',
    'location': <String, Object?>{'name': 'kebele meeting'},
    'attendees': <Object?>[
      <String, Object?>{
        'farmer_id': 'FR-670527974506',
        'farmer_name': 'Abdulahi Shukri Zakir',
        'phone': '+251913176036',
        'sms_status': 'Queued',
      },
      <String, Object?>{
        'farmer_id': 'FR-980574031704',
        'farmer_name': 'Kedija Jemal Redwan',
        'phone': '+251738942204',
        'sms_status': 'Queued',
      },
    ],
  },
};

class _GatheringDayScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final Object body = sent.url.path.endsWith('/visits/DA-VIS-2026-0000577')
        ? _visitDetail
        : sent.url.path.endsWith('/visits') &&
              sent.url.queryParameters.containsKey('date')
        ? _dayVisits
        : sent.url.path.endsWith('/gatherings/DA-GATH-2026-0000581')
        ? _gatheringDetail
        : sent.url.path.endsWith('/gatherings')
        ? <String, Object?>{
            'status': 'success',
            'data': <Object?>[
              <String, Object?>{
                'name': 'DA-GATH-2026-0000581',
                'title': 'gathering title',
                'scheduled_at': '2026-11-30T09:00:00',
                'address': 'kebele meeting, Lekatit, Shire Endaslasie town, North Western, Tigray',
                'visit_type': 'Gathering',
              },
              <String, Object?>{
                'name': 'DA-GATH-2026-0000584',
                'title': 'Gathering 11',
                'scheduled_at': '2026-11-30T16:00:00',
                'address': 'Farm, Lekatit, Shire Endaslasie town, North Western, Tigray',
                'visit_type': 'Gathering',
              },
            ],
          }
        : <String, Object?>{'status': 'success', 'data': <Object?>[]};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _TimesheetScript extends http.BaseClient {
  _TimesheetScript(this.punchedDate);

  final String punchedDate;
  final List<http.Request> requests = <http.Request>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': 'success',
            'message': 'Success',
            'data': <Object?>[
              <String, Object?>{
                'check_in': '19:12:43',
                'check_out': '19:12:51',
                'da_id': '4c75d12f-3fb9-4aca-a1e6-0e8413c90b25',
                'hours_logged': '0h 0m',
                'kebele': 'ET01010805',
                'punched_date': punchedDate,
                'status': 'Checked In',
                'user': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
                'user_name': 'Suresh Saheb',
              },
            ],
            'meta': <String, Object?>{'limit': 50, 'start': 0, 'total': 1},
          }),
        ),
      ),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

Color? _buttonFill(WidgetTester tester, Key key) {
  final DecoratedBox box = tester.widget<DecoratedBox>(
    find.descendant(of: find.byKey(key), matching: find.byType(DecoratedBox)),
  );
  final Decoration decoration = box.decoration;
  return decoration is BoxDecoration ? decoration.color : null;
}

String _hoursBetween(String start, String end) {
  int minutesOf(String clock) {
    final List<String> parts = clock.split(':');
    if (parts.length < 2) {
      return 0;
    }
    return (int.tryParse(parts[0]) ?? 0) * 60 + (int.tryParse(parts[1]) ?? 0);
  }

  final int minutes = minutesOf(end) - minutesOf(start);
  final int safe = minutes < 0 ? 0 : minutes;
  return '${safe ~/ 60}h ${safe % 60}m';
}

class _PunchScript extends http.BaseClient {
  final List<http.Request> requests = <http.Request>[];
  String next = 'Punch In';
  String punchedDate = '2026-11-24';
  String punchedTime = '15:29:10';
  String checkIn = '';
  String checkOut = '';
  String hoursLogged = '';
  bool profileMissing = false;
  bool mePlace = false;
  bool hideToday = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final http.Request sent = request as http.Request;
    requests.add(sent);
    final String path = sent.url.path;
    final Object body;
    var status = 200;
    if (path.endsWith('/attendance-punches') && sent.method == 'POST') {
      final Map<String, Object?> posted =
          jsonDecode(sent.body) as Map<String, Object?>;
      punchedDate = '${posted['punched_date'] ?? punchedDate}';
      punchedTime = '${posted['punched_time'] ?? punchedTime}';
      if (hideToday) {
        status = 409;
        body = <String, Object?>{
          'status': 'error',
          'code': 'DUPLICATE_ENTRY',
          'message': posted['action'] == 'Punch In'
              ? 'You have already punched in on $punchedDate.'
              : 'You have already punched out on $punchedDate.',
        };
      } else {
        if (posted['action'] == 'Punch In') {
          next = 'Punch Out';
          checkIn = punchedTime;
          checkOut = '';
        } else {
          next = 'Punch In';
          checkOut = punchedTime;
          hoursLogged = _hoursBetween(checkIn, checkOut);
        }
        status = 201;
        body = <String, Object?>{
          'status': 'success',
          'message': 'Attendance punch recorded',
          'data': null,
        };
      }
    } else if (path.endsWith('/attendance-punches/today')) {
      body = hideToday
          ? <String, Object?>{
              'status': 'success',
              'data': <String, Object?>{
                'id': null,
                'next_action': 'Punch In',
                'punched_date': null,
                'punched_time': null,
              },
            }
          : <String, Object?>{
              'status': 'success',
              'data': <String, Object?>{
                'id': 'DA-ATP-2026-0000453',
                'next_action': next,
                'punched_date': punchedDate,
                'punched_time': punchedTime,
              },
            };
    } else if (path.endsWith('/attendance-punches') && sent.method == 'GET') {
      body = hideToday || (checkIn.isEmpty && checkOut.isEmpty)
          ? <String, Object?>{
              'status': 'success',
              'data': <Object?>[],
              'meta': <String, Object?>{'limit': 50, 'start': 0, 'total': 0},
            }
          : <String, Object?>{
              'status': 'success',
              'data': <Object?>[
                <String, Object?>{
                  'check_in': checkIn,
                  'check_out': checkOut,
                  'da_id': '4c75d12f-3fb9-4aca-a1e6-0e8413c90b25',
                  'hours_logged': hoursLogged,
                  'kebele': 'ET01010805',
                  'punched_date': punchedDate,
                  'status': checkOut.isEmpty ? 'Checked In' : 'Checked Out',
                  'user': 'da@example.com',
                  'user_name': 'Selamawit Tesfaye Girma',
                },
              ],
              'meta': <String, Object?>{'limit': 50, 'start': 0, 'total': 1},
            };
    } else if (path.endsWith('/profile/me')) {
      if (profileMissing) {
        status = 404;
        body = <String, Object?>{'status': 'error', 'message': 'Not found'};
      } else {
        body = <String, Object?>{
          'status': 'success',
          'data': <String, Object?>{
            'profile': <String, Object?>{
              'region': 'ET01',
              'zone': 'ET0101',
              'woreda': 'ET010108',
              'kebele': 'ET01010805',
            },
          },
        };
      }
    } else if (mePlace &&
        path.endsWith('/me') &&
        !path.endsWith('/profile/me')) {
      body = <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{
          'kebele': <String, String>{'id': '41006888010', 'name': 'Damota'},
          'region': <String, String>{'id': 'ET04', 'name': 'Oromiya'},
          'woreda': <String, String>{'id': 'ET041006', 'name': 'Haremaya'},
          'zone': <String, String>{'id': 'ET0410', 'name': 'Misrak Hararge'},
          'user': <String, String>{'name': 'Lami Kuma'},
        },
      };
    } else {
      body = <String, Object?>{
        'status': 'success',
        'data': <String, Object?>{},
      };
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _DaScript extends http.BaseClient {
  final List<String> paths = <String>[];
  Map<String, Object?> loginBody = <String, Object?>{};
  String? meAuthorization;
  String? meCookie;
  String? meCsrf;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    final http.Request sent = request as http.Request;
    if (request.url.path.endsWith('/sso/login')) {
      loginBody = Map<String, Object?>.from(
        jsonDecode(sent.body) as Map<Object?, Object?>,
      );
      return _json(200, <String, Object?>{
        'data': <String, Object?>{
          'access_token': 'token-1',
          'csrf_token': 'csrf-1',
          'user': <String, String>{'first_name': 'DA', 'last_name': 'Agent'},
        },
      }, cookies: 'sid=agent-session; Path=/');
    }
    meAuthorization = sent.headers['authorization'];
    meCookie = sent.headers['cookie'];
    meCsrf = sent.headers['x-frappe-csrf-token'];
    expect(sent.headers['x-csrf-token'], 'csrf-1');
    return _json(200, <String, Object?>{
      'data': <String, Object?>{
        'da_id': '123',
        'role_label': 'Development Agent',
        'user': <String, String>{
          'name': 'DA Agent',
          'mobile_no': '+251911234567',
        },
      },
    });
  }

  http.StreamedResponse _json(
    int status,
    Map<String, Object?> body, {
    String? cookies,
  }) {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      status,
      headers: <String, String>{
        'content-type': 'application/json',
        if (cookies != null) 'set-cookie': cookies,
      },
    );
  }
}

class _VisitScript extends http.BaseClient {
  final List<String> paths = <String>[];
  final List<String?> dates = <String?>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    paths.add(request.url.path);
    dates.add(request.url.queryParameters['date']);
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': 'success',
            'data': <Object>[
              <String, Object?>{
                'name': 'DA-VIS-2026-0000096',
                'farmer_id': '9a2ddcb2-1d06-451c-9c09-5151f8107b14',
                'purpose': 'Planning-round crop survey — record plot boundary and crop split',
                'ui_status': 'Planned',
                'planner_status': 'overdue',
                'physical_status': 'Planned',
                'scheduled_at': '2026-11-04T09:00:00',
              },
            ],
          }),
        ),
      ),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

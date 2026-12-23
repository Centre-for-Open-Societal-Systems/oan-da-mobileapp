import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/teams/presentation/advisor_detail_page.dart';
import 'package:open_agri_net/features/teams/presentation/my_team_page.dart';

void main() {
  test('advisor response keeps every directory field', () {
    final List<DaExpert> advisors = advisorsFromResponse(_advisors);
    expect(advisors, hasLength(1));
    final DaExpert advisor = advisors.single;
    expect(advisor.fullName, 'Hawi Bekele Negasa');
    expect(advisor.daId, 'ADV-0022');
    expect(advisor.specialisation, 'Soil fertility');
    expect(advisor.unit, 'Soil Fertility Improvement Directorate');
    expect(advisor.region, 'Oromia');
    expect(advisor.woreda, 'Ambo Zuria');
    expect(advisor.activeStatus, 'Active');
    expect(advisor.availability, 'Mon, Wed, Fri, 14:00–17:00');
    expect(advisor.phone, '+251 930 744 219');
    expect(advisor.email, 'hawi.bekele@moa.example.et');
    expect(advisor.updatedAt, '2026-11-29 22:12:41');

    final DaExpert? detail = advisorFromResponse(_advisor);
    expect(detail?.woreda, 'Ambo Zuria');
    expect(detail?.availability, 'Mon, Wed, Fri, 14:00–17:00');
  });

  testWidgets(
    'advisor response with all fields shows name, expertise, unit, region, woreda, availability, phone, email, and updated time',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            connectivityPortProvider.overrideWithValue(_Online()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: _AdvisorScript(),
                baseUrl: 'https://example.test',
                credentials: AccountStore(database),
              ),
            ),
          ],
          child: const MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: AdvisorsPage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Hawi Bekele Negasa'), findsOneWidget);
      expect(find.text('ADV-0022'), findsOneWidget);
      expect(find.text('Soil fertility'), findsOneWidget);

      await tester.tap(find.text('Hawi Bekele Negasa'));
      await tester.pumpAndSettle();
      expect(
        find.text('Soil Fertility Improvement Directorate'),
        findsOneWidget,
      );
      expect(find.text('Oromia'), findsOneWidget);
      expect(find.text('+251 930 744 219'), findsOneWidget);
      expect(find.text('29 Nov 2026, 22:12'), findsOneWidget);
      expect(find.text('Ambo Zuria'), findsOneWidget);
      expect(find.text('hawi.bekele@moa.example.et'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Mon, Wed, Fri, 14:00–17:00'), findsOneWidget);

      await tester.tap(find.text('View'));
      await tester.pumpAndSettle();
      expect(find.byType(AdvisorDetailPage), findsOneWidget);
      expect(find.text('Hawi Bekele Negasa'), findsOneWidget);
      expect(find.text('Soil fertility'), findsWidgets);
      expect(
        find.text('Soil Fertility Improvement Directorate'),
        findsOneWidget,
      );
      expect(find.text('Oromia'), findsOneWidget);
      expect(find.text('Ambo Zuria'), findsOneWidget);
      expect(find.text('Active • Mon, Wed, Fri, 14:00–17:00'), findsOneWidget);
      expect(find.text('+251 930 744 219'), findsOneWidget);
      expect(find.text('hawi.bekele@moa.example.et'), findsOneWidget);
      expect(find.text('29 Nov 2026, 22:12'), findsOneWidget);
      expect(find.text('Call advisor'), findsOneWidget);
      expect(find.text('Email advisor'), findsOneWidget);
    },
  );
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _AdvisorScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final Object body = request.url.path.endsWith('/ADV-0022')
        ? _advisor
        : _advisors;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _hawi = <String, Object?>{
  'name': 'Hawi Bekele Negasa',
  'id': 'ADV-0022',
  'expertise': 'Soil fertility',
  'unit': 'Soil Fertility Improvement Directorate',
  'region': 'Oromia',
  'woreda': 'Ambo Zuria',
  'status': 'Active',
  'availability': 'Mon, Wed, Fri, 14:00–17:00',
  'phone': '+251 930 744 219',
  'email': 'hawi.bekele@moa.example.et',
  'updated_at': '2026-11-29 22:12:41',
};

const Map<String, Object?> _advisors = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': <Map<String, Object?>>[_hawi],
  'meta': <String, Object?>{'limit': 500, 'start': 0, 'total': 1},
};

const Map<String, Object?> _advisor = <String, Object?>{
  'status': 'success',
  'message': 'Success',
  'data': _hawi,
};

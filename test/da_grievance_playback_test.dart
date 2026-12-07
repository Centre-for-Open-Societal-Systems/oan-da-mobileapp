import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_detail_page.dart';

void main() {
  testWidgets('grievance view plays voice and downloads evidence', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(
            ApiClient(
              client: _Script(),
              baseUrl: 'https://example.test',
              credentials: AccountStore(database),
            ),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DaGrievanceDetailPage(
            ticket: DaGrievanceTicket(
              ticketId: '0-C01-0004-0',
              subject: 'testing raise grievence 7 dec',
              category: 'Agricultural inputs',
              complainant: 'Anonymous Submitter',
              location: 'Lekatit',
              status: 'In Progress',
              createdAt: '2026-12-07T09:06:05.294172Z',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Voice grievance'), findsOneWidget);
    expect(
      find.text('please listen to the attached audio recording.'),
      findsOneWidget,
    );
    expect(find.text('0:00'), findsOneWidget);
    expect(find.text('-0:00'), findsOneWidget);
    expect(find.byIcon(Icons.fast_rewind), findsOneWidget);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(find.byIcon(Icons.fast_forward), findsOneWidget);
    expect(find.text('Evidence documents (1/10)'), findsOneWidget);
    final ButtonStyle? refresh = tester
        .widget<OutlinedButton>(
          find.byKey(const Key('grievance-evidence-refresh')),
        )
        .style;
    expect(
      refresh?.backgroundColor?.resolve(<WidgetState>{}),
      AppColors.visitGreen,
    );
    expect(find.text('group.png'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Download'), findsOneWidget);

    expect(find.text('Download'), findsOneWidget);
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final String path = request.url.path;
    final Object body = path.endsWith('/attachments')
        ? <String, Object?>{
            'status': 'success',
            'data': <Object>[
              <String, Object?>{
                'file_name': 'group.png',
                'mime_type': 'image/png',
                'name': 'GR-ATT-002870',
                'scan_status': 'Clean',
                'size_bytes': 12729,
                'creation': '2026-12-07 14:36:05.617376',
              },
              <String, Object?>{
                'file_name': 'voice-note.mp3',
                'mime_type': 'audio/mpeg',
                'name': 'GR-ATT-002871',
                'scan_status': 'Clean',
                'size_bytes': 18432,
                'creation': '2026-12-07 14:36:05.693182',
              },
            ],
          }
        : <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'ticket_number': '0-C01-0004-0',
              'description': 'testing raise grievence 7 dec',
              'status': 'In Progress',
              'service_category': 'Agricultural inputs',
              'location': 'Lekatit',
              'submitter': <String, Object?>{
                'name': 'Anonymous Submitter',
                'submitter_type': 'Development Agent',
              },
              'timeline': <Object>[
                <String, Object?>{
                  'author_name': 'Anonymous Submitter',
                  'body': 'testing raise grievence 7 dec',
                  'created_on': '2026-12-07T09:06:05.494247Z',
                  'entry_type': 'submission',
                },
              ],
            },
          };
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: <String, String>{'content-type': 'application/json'},
    );
  }
}

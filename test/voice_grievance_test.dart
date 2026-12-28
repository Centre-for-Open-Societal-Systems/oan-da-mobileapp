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
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/grievances/data/grievance_files.dart';
import 'package:open_agri_net/features/grievances/presentation/da_grievance_detail_page.dart';

void main() {
  test('voice filings get the standard description when it is short', () {
    expect(
      grievanceSubmissionDescription('', voice: true),
      grievanceVoiceDescription,
    );
    expect(
      grievanceSubmissionDescription(' Late ', voice: true),
      'Late. $grievanceVoiceDescription',
    );
    const String full = 'The fertilizer arrived three weeks late.';
    expect(grievanceSubmissionDescription(full, voice: true), full);
    expect(grievanceSubmissionDescription('Late', voice: false), 'Late');
  });

  test('skip_duplicate_check is sent only with an audio attachment', () async {
    final AppDatabase database = await _database();
    final _Script script = _Script();
    final DaServicesApi api = DaServicesApi(_client(database, script));
    const Map<String, Object?> body = <String, Object?>{
      'subject': 'Voice grievance',
      'skip_duplicate_check': 1,
    };

    await api.raiseGrievance(body);
    await api.raiseGrievance(
      body,
      files: <({String name, List<int> bytes})>[
        (name: 'photo.png', bytes: <int>[1, 2, 3]),
      ],
    );
    final ApiResult result = await api.raiseGrievance(
      body,
      files: <({String name, List<int> bytes})>[
        (name: 'voice.wav', bytes: <int>[1, 2, 3]),
      ],
    );

    expect(script.posted[0].containsKey('skip_duplicate_check'), isFalse);
    expect(script.posted[1].containsKey('skip_duplicate_check'), isFalse);
    expect(script.posted[2]['skip_duplicate_check'], '1');
    expect(script.audioType, 'audio/wav');
    expect(result.statusCode, 201);
    expect(grievanceWasRaised(result), isTrue);
    expect(grievanceRaisedTicketId(result), 'GRV-E2E-1');
    final DaGrievanceAttachment file = grievanceAttachmentsFromResponse(
      result.json,
    ).single;
    expect(file.id, 'GAT-E2E-1');
    expect(file.isAudio, isTrue);
  });

  testWidgets('a confirmed duplicate shows the original ticket', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final AppDatabase database = await _database();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          connectivityPortProvider.overrideWithValue(_Online()),
          apiClientProvider.overrideWithValue(_client(database, _Script())),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: DaGrievanceDetailPage(
            ticket: DaGrievanceTicket(
              ticketId: 'GRV-E2E-2',
              subject: 'Voice grievance',
              category: 'Credit',
              complainant: 'Lami Kuma',
              location: 'Damota',
              status: 'Submitted',
              createdAt: '2026-12-28T09:00:00Z',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Duplicate'), findsOneWidget);
    expect(
      find.textContaining(RegExp('Duplicate of', caseSensitive: false)),
      findsOneWidget,
    );
    expect(find.text('GRV-E2E-1'), findsOneWidget);
  });
}

Future<AppDatabase> _database() async {
  final AppDatabase database = AppDatabase.memory();
  addTearDown(database.close);
  await AccountStore(database).save(
    const LocalAccount(
      email: 'da@example.com',
      fullName: 'Lami Kuma',
      phone: '',
      passwordHash: 'hash',
      token: 'token',
      pending: false,
    ),
  );
  return database;
}

ApiClient _client(AppDatabase database, http.Client client) => ApiClient(
  client: client,
  baseUrl: 'https://example.test',
  credentials: AccountStore(database),
);

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Script extends http.BaseClient {
  final List<Map<String, Object?>> posted = <Map<String, Object?>>[];
  String audioType = '';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    int status = 200;
    Object data = <Object>[];
    if (request.method == 'POST') {
      status = 201;
      if (request is http.MultipartRequest) {
        posted.add(Map<String, Object?>.of(request.fields));
        audioType = request.files.single.contentType.mimeType;
      } else {
        posted.add(
          jsonDecode((request as http.Request).body) as Map<String, Object?>,
        );
      }
      data = <String, Object?>{
        'ticket_number': 'GRV-E2E-1',
        'status': 'Submitted',
        'attachments': <Object>[
          <String, Object?>{
            'attachment': 'GAT-E2E-1',
            'file_name': 'voice.wav',
            'mime_type': 'audio/wav',
          },
        ],
      };
    } else if (request.url.path.endsWith('/grievances/GRV-E2E-2')) {
      data = <String, Object?>{
        'ticket_number': 'GRV-E2E-2',
        'subject': 'Voice grievance',
        'status': 'Duplicate',
        'duplicate_of': 'GRV-E2E-1',
      };
    }
    return http.StreamedResponse(
      Stream<List<int>>.value(
        utf8.encode(
          jsonEncode(<String, Object?>{
            'status': 'success',
            'message': 'Success',
            'data': data,
          }),
        ),
      ),
      status,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

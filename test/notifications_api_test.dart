import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/features/notifications/application/notification_inbox.dart';
import 'package:open_agri_net/features/notifications/data/notification_catalog.dart';
import 'package:open_agri_net/features/notifications/data/notifications_api.dart';

void main() {
  const String payload = '''
{
  "data": {
    "notifications": [
      {
        "creation": "2026-10-16T11:45:23.739651+05:30",
        "document_name": null,
        "document_type": null,
        "email_content": "Your loan application has been approved by the bank.",
        "id": "2elot6on3o",
        "read": 0,
        "subject": "Loan Application Approved"
      }
    ],
    "unread_count": 1
  },
  "message": "Notifications retrieved successfully",
  "status": "success"
}
''';

  test('list, mark read, and delete use the notification routes', () async {
    final _Script script = _Script(body: payload);
    final NotificationsApi api = NotificationsApi(
      ApiClient(
        client: script,
        baseUrl: 'https://example.test',
        credentials: _Creds(),
      ),
    );

    final List<FarmerNotice> notices = noticesFromResponse(
      (await api.list()).json,
    );
    expect(script.last!.method, 'GET');
    expect(script.last!.url.path, '/v1/notifications');
    expect(script.last!.url.queryParameters, <String, String>{
      'read_status': 'all',
      'limit': '20',
      'start': '0',
    });
    expect(script.last!.headers['authorization'], 'Bearer saved-token');
    expect(notices, hasLength(1));
    expect(notices.single.id, '2elot6on3o');
    expect(notices.single.kind, NoticeKind.credit);
    expect(notices.single.read, isFalse);
    expect(notices.single.message, contains('approved by the bank'));

    await api.markRead(<String>['2elot6on3o']);
    expect(script.last!.method, 'PATCH');
    expect(script.last!.url.path, '/v1/notifications/read');
    expect(jsonDecode(script.last!.body), <String, Object>{
      'notification_ids': <String>['2elot6on3o'],
    });

    await api.deleteAll();
    expect(script.last!.method, 'DELETE');
    expect(script.last!.url.path, '/v1/notifications');
    expect(script.last!.body, isEmpty);
  });

  test('an online phone shows the gateway notifications', () async {
    const String live = '''
{
  "data": {
    "notifications": [
      {
        "creation": "2026-10-16T11:45:23.739651+05:30",
        "document_name": null,
        "document_type": null,
        "email_content": "Your loan application has been approved by the bank.",
        "id": "2elot6on3o",
        "read": 0,
        "subject": "Loan Application Approved"
      },
      {
        "creation": "2026-10-16T11:45:08.819183+05:30",
        "document_name": null,
        "document_type": null,
        "email_content": "Your loan application has been approved by the bank.",
        "id": "2a0u58laqt",
        "read": 0,
        "subject": "Loan Application Approved"
      }
    ],
    "unread_count": 2
  },
  "message": "Notifications retrieved successfully",
  "status": "success"
}
''';
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final NotificationInbox inbox = NotificationInbox(
      api: NotificationsApi(
        ApiClient(
          client: _Script(body: live),
          baseUrl: 'https://example.test',
          credentials: _Creds(),
        ),
      ),
      database: database,
      connectivity: _Link(true),
    );

    final List<FarmerNotice> notices = await inbox.load(
      lookupAppLocalizations(const Locale('en')),
    );

    expect(notices.map((FarmerNotice notice) => notice.id), <String>[
      '2elot6on3o',
      '2a0u58laqt',
    ]);
    expect(
      notices.every((FarmerNotice notice) => notice.kind == NoticeKind.credit),
      isTrue,
    );
    expect(notices.every((FarmerNotice notice) => !notice.read), isTrue);
    expect(notices.first.message, contains('approved by the bank'));
    expect(notices.first.createdAt, '2026-10-16T11:45:23.739651+05:30');
  });

  test('an offline phone keeps the saved inbox', () async {
    final AppDatabase database = AppDatabase.memory();
    addTearDown(database.close);
    final NotificationInbox inbox = NotificationInbox(
      api: NotificationsApi(
        ApiClient(client: _Script(body: payload), baseUrl: 'https://example.test'),
      ),
      database: database,
      connectivity: _Link(false),
    );
    final AppLocalizations l10n = lookupAppLocalizations(const Locale('en'));

    final List<FarmerNotice> first = await inbox.load(l10n);
    expect(first.first.title, 'Heavy rain expected');

    await database.writeSetting(
      NotificationInbox.storageKey,
      jsonEncode(<Object>[
        <String, Object>{
          'id': '2elot6on3o',
          'kind': 'credit',
          'title': 'Loan Application Approved',
          'message': 'Your loan application has been approved by the bank.',
          'action': false,
          'read': false,
        },
      ]),
    );
    final List<FarmerNotice> saved = await inbox.load(l10n);
    expect(saved.single.title, 'Loan Application Approved');
  });
}

class _Link implements ConnectivityPort {
  _Link(this.online);

  final bool online;

  @override
  Future<bool> get isOnline async => online;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _Creds implements ApiCredentials {
  @override
  Future<String?> bearerToken() async => 'saved-token';

  @override
  Future<String?> sessionCookie() async => null;

  @override
  Future<String?> portalCookie() async => null;
}

class _Script extends http.BaseClient {
  _Script({required this.body});

  final String body;
  http.Request? last;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request as http.Request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
    );
  }
}

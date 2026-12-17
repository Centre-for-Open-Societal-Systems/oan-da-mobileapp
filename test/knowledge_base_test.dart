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
import 'package:open_agri_net/features/library/presentation/library_home_page.dart';

const String _summary =
    'Row planting at 20 cm spacing cuts seed rate to 5–8 kg/ha and raises yield 20–30%.';

void main() {
  testWidgets(
    'knowledge article opens from the registry and send stays local',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 1600);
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
      final _KnowledgeScript script = _KnowledgeScript();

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
            home: LibraryHomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        script.requests.any(
          (http.BaseRequest request) =>
              request.method == 'GET' &&
              request.url.path.endsWith('/knowledge-base/categories'),
        ),
        isTrue,
      );
      final http.BaseRequest articles = script.requests.firstWhere(
        (http.BaseRequest request) =>
            request.url.path.endsWith('/knowledge-base/articles'),
      );
      expect(articles.method, 'GET');
      expect(articles.url.queryParameters['language'], 'EN');
      expect(articles.url.queryParameters['limit'], '100');
      expect(articles.url.queryParameters['start'], '0');
      expect(find.text('Crop Production'), findsWidgets);
      expect(find.text('Livestock'), findsWidgets);
      expect(
        find.text('Teff row-planting: spacing and seed rate'),
        findsOneWidget,
      );
      expect(find.text('Demo Executive'), findsOneWidget);
      expect(find.text('0 sends'), findsWidgets);
      expect(find.text('MoA crop directorate'), findsNothing);

      await tester.ensureVisible(find.text('Livestock').first);
      await tester.tap(find.text('Livestock').first);
      await tester.pump();
      expect(
        find.text('Teff row-planting: spacing and seed rate'),
        findsNothing,
      );
      expect(find.text('Cattle vaccination calendar'), findsOneWidget);
      await tester.ensureVisible(find.text('All'));
      await tester.tap(find.text('All'));
      await tester.pump();

      await tester.tap(find.text('Teff row-planting: spacing and seed rate'));
      await tester.pumpAndSettle();

      expect(
        script.requests.any(
          (http.BaseRequest request) =>
              request.method == 'GET' &&
              request.url.path.endsWith('/articles/KB-ART-00261'),
        ),
        isTrue,
      );
      expect(find.text('Published 10 Nov 2026'), findsOneWidget);
      expect(
        find.text(
          'Broadcasting teff wastes seed and makes weeding hard. Row planting at 20 cm between rows with a seed rate of 5–8 kg/ha gives stronger tillering and easier weeding.',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('<div'), findsNothing);
      expect(
        find.text('${_summary.length} characters · 1 segment'),
        findsOneWidget,
      );
      expect(find.text('English'), findsOneWidget);
      expect(find.text('All regions'), findsOneWidget);
      expect(find.text('0'), findsWidgets);
      expect(find.text('Bako Tibe'), findsNothing);
      expect(find.textContaining('1,240'), findsNothing);

      final int calls = script.requests.length;
      await tester.tap(find.text('Send to farmers'));
      await tester.pumpAndSettle();
      expect(find.text('Send to Farmers'), findsOneWidget);
      expect(find.text(_summary), findsWidgets);
      expect(
        find.text('${_summary.length} characters · 1 SMS segment'),
        findsOneWidget,
      );
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).first).value,
        isTrue,
      );
      expect(
        tester.widget<Checkbox>(find.byType(Checkbox).last).value,
        isFalse,
      );

      await tester.tap(find.text('Send'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dispatched through the Broadcast engine'),
        findsOneWidget,
      );
      expect(script.requests.length, calls);
      expect(
        script.requests.every(
          (http.BaseRequest request) => request.method == 'GET',
        ),
        isTrue,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );

  testWidgets('youtube loads registry videos for the selected category', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1600);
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
    final _KnowledgeScript script = _KnowledgeScript();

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
          home: LibraryHomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crop Production').first);
    await tester.pump();
    await tester.tap(find.text('YouTube'));
    await tester.pumpAndSettle();

    final http.BaseRequest videos = script.requests.firstWhere(
      (http.BaseRequest request) =>
          request.url.path.endsWith('/knowledge-base/videos'),
    );
    expect(videos.method, 'GET');
    expect(videos.url.queryParameters['limit'], '100');
    expect(videos.url.queryParameters['start'], '0');
    expect(videos.url.queryParameters['category'], 'Crop Production');
    expect(find.text('No videos'), findsOneWidget);
    expect(find.text('Teff row-planting: spacing and seed rate'), findsNothing);
    final OutlinedButton youtube = tester.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'YouTube'),
    );
    expect(
      youtube.style?.backgroundColor?.resolve(<WidgetState>{}),
      const Color(0xFFDC2626),
    );

    await tester.tap(find.text('YouTube'));
    await tester.pump();
    expect(
      find.text('Teff row-planting: spacing and seed rate'),
      findsOneWidget,
    );
    expect(find.text('No videos'), findsNothing);
    expect(
      script.requests.every(
        (http.BaseRequest request) => request.method == 'GET',
      ),
      isTrue,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _KnowledgeScript extends http.BaseClient {
  final List<http.BaseRequest> requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requests.add(request);
    final String path = request.url.path;
    final Object body = path.endsWith('/KB-ART-00261')
        ? _detail
        : path.endsWith('/articles')
        ? _articles
        : path.endsWith('/categories')
        ? _categories
        : const <String, Object?>{'status': 'success', 'data': <Object>[]};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _categories = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'category_name': 'Livestock',
      'category_name_am': 'Livestock',
      'name': 'Livestock',
      'sort_order': 2,
    },
    <String, Object?>{
      'category_name': 'Crop Production',
      'category_name_am': 'Crop production',
      'color': '#16a34a',
      'name': 'Crop Production',
      'sort_order': 1,
    },
  ],
};

const Map<String, Object?> _articles = <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'category': 'Livestock',
      'languages': <Object>['EN'],
      'name': 'KB-ART-00321',
      'published_on': '2026-11-12',
      'send_count': 0,
      'source': 'Demo Executive',
      'status': 'Published',
      'summary': 'Vaccination dates for cattle.',
      'title': 'Cattle vaccination calendar',
    },
    <String, Object?>{
      'category': 'Crop Production',
      'languages': <Object>['EN'],
      'name': 'KB-ART-00261',
      'published_on': '2026-11-10',
      'send_count': 0,
      'source': null,
      'status': 'Published',
      'summary': _summary,
      'title': 'Teff row-planting: spacing and seed rate',
    },
  ],
};

const Map<String, Object?> _detail = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'audience_scopes': <Object>[],
    'category': 'Crop Production',
    'languages': <Object>[
      <String, Object?>{
        'body': '<div class="ql-editor read-mode"><p>Broadcasting teff wastes seed and makes weeding hard. Row planting at 20 cm between rows with a seed rate of 5–8 kg/ha gives stronger tillering and easier weeding.</p><p>Prepare a fine, level seedbed. Mix seed with sand (1:2) to spread evenly. Cover lightly — teff must not be buried deeper than 1 cm.</p></div>',
        'language': 'EN',
        'summary': _summary,
        'title': 'Teff row-planting: spacing and seed rate',
      },
    ],
    'name': 'KB-ART-00261',
    'published_on': '2026-11-10',
    'send_count': 0,
    'source': null,
    'status': 'Published',
    'summary': _summary,
    'title': 'Teff row-planting: spacing and seed rate',
  },
};

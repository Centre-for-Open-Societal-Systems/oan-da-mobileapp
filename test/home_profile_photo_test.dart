import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/constants/app_images.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/widgets/profile_photo.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/home/presentation/dashboard_page.dart';
import 'package:open_agri_net/features/home/presentation/home_attendance.dart';
import 'package:open_agri_net/features/profile/presentation/profile_page.dart';

const String _photo = 'https://example.test/photo.png';

final Finder _icon = find.byWidgetPredicate(
  (Widget widget) =>
      widget is HomeGlyph && widget.asset == AppImages.homeProfile,
);

void main() {
  tearDown(() {
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  testWidgets('home shows the profile photo in place of the initials', (
    WidgetTester tester,
  ) async {
    final ui.Image image = (await tester.runAsync(
      () => createTestImage(width: 4, height: 4),
    ))!;
    imageCache.putIfAbsent(
      const NetworkImage(_photo),
      () => OneFrameImageStreamCompleter(
        SynchronousFuture<ImageInfo>(ImageInfo(image: image)),
      ),
    );

    await _openHome(tester, _photo);

    final Finder photo = find.byKey(const Key('home-agent-photo'));
    expect(
      find.descendant(of: photo, matching: find.byType(RawImage)),
      findsOneWidget,
    );
    expect(find.byType(ProfilePhoto), findsOneWidget);
    expect(find.text('LK'), findsNothing);
    expect(
      find.descendant(of: find.byTooltip('Profile'), matching: _icon),
      findsOneWidget,
    );

    await tester.tap(photo);
    await tester.pumpAndSettle();
    expect(find.byType(FarmerProfilePage), findsOneWidget);
  });

  testWidgets('home keeps the initials when there is no photo', (
    WidgetTester tester,
  ) async {
    await _openHome(tester, '');

    expect(find.byKey(const Key('home-agent-photo')), findsNothing);
    expect(_icon, findsOneWidget);
    expect(find.text('LK'), findsOneWidget);
  });

  testWidgets('home falls back to the initials when the photo fails', (
    WidgetTester tester,
  ) async {
    await _openHome(tester, 'https://example.test/missing.png');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-agent-photo')), findsOneWidget);
    expect(_icon, findsOneWidget);
    expect(find.text('LK'), findsOneWidget);

    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.byType(FarmerProfilePage), findsOneWidget);
  });
}

Future<void> _openHome(WidgetTester tester, String photo) async {
  tester.view.physicalSize = const Size(400, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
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
  final MockClient client = MockClient((http.Request request) async {
    final Object body = request.url.path.endsWith('/profile/my_profile')
        ? <String, Object?>{
            'status': 'success',
            'data': <String, Object?>{
              'profile': <String, Object?>{
                'full_name': 'Lami Kuma',
                'da_id': 'DA-1',
                'photo': photo,
              },
            },
          }
        : <String, Object?>{'status': 'success'};
    return http.Response(
      jsonEncode(body),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  });
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(_Online()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            client: client,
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
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/theme/app_colors.dart';
import 'package:open_agri_net/core/widgets/profile_photo.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/da/data/da_services.dart';
import 'package:open_agri_net/features/da/data/farmer_photo_cache.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_picker_page.dart';
import 'package:open_agri_net/features/farmers/presentation/farmer_profile_avatar.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';

const String _photo = 'https://garage.example/farmer.jpg?signature=abc';

Map<String, Object?> _list(Object? photo) => <String, Object?>{
  'status': 'success',
  'data': <Object>[
    <String, Object?>{
      'internal_record_id': 'internal-1',
      'functional_record_id': 'FR-1',
      'record_name': 'Genet Bekele',
      'record_image_url': photo,
    },
  ],
  'meta': <String, Object?>{'number_of_items': 1, 'number_of_pages': 1},
};

void main() {
  tearDown(() {
    FarmerPhotoCache.instance.clear();
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  test('the farmer list reads record_image_url', () {
    expect(farmersFromResponse(_list(_photo)).single.photoUrl, _photo);
    for (final Object? missing in <Object?>[null, '', 'null', 'doc-1']) {
      expect(farmersFromResponse(_list(missing)).single.photoUrl, '');
    }
  });

  testWidgets('a row with only a farmer id uses the listed photo', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(
          child: FarmerProfileAvatar(
            initials: 'GB',
            farmerIds: <String>['FR-1'],
          ),
        ),
      ),
    );
    String shown() =>
        tester.widget<ProfilePhoto>(find.byType(ProfilePhoto)).url;
    expect(shown(), '');

    farmersFromResponse(_list(_photo));
    await tester.pump();
    await tester.pump();
    expect(shown(), _photo);

    farmersFromResponse(_list(null));
    await tester.pump();
    await tester.pump();
    expect(shown(), '');
  });

  final Map<String, Widget Function(Object? photo)> screens =
      <String, Widget Function(Object? photo)>{
        'multi-select picker': (Object? photo) =>
            FarmerPickerPage(farmers: farmersFromResponse(_list(photo))),
        'single-select picker': (Object? photo) =>
            FarmerPickerPage.single(farmers: farmersFromResponse(_list(photo))),
        'My farmers': (Object? photo) => const MyFarmersListPage(),
      };

  for (final MapEntry<String, Widget Function(Object? photo)> screen
      in screens.entries) {
    Future<List<String>> open(WidgetTester tester, Object? photo) {
      return _open(tester, screen.value(photo), photo);
    }

    testWidgets('${screen.key} shows the photo in a 40px avatar', (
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
      final List<String> paths = await open(tester, _photo);

      final Finder avatar = find.byType(ProfilePhoto);
      expect(tester.getSize(avatar), const Size(40, 40));
      expect(
        find.descendant(of: avatar, matching: find.byType(ClipOval)),
        findsOneWidget,
      );
      expect(find.text('GB'), findsNothing);
      expect(paths.length, lessThanOrEqualTo(1));
    });

    testWidgets('${screen.key} keeps initials without a photo', (
      WidgetTester tester,
    ) async {
      await open(tester, null);
      expect(find.text('GB'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text('GB')).style?.color,
        AppColors.onFilled,
      );
      final DecoratedBox circle = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(FarmerProfileAvatar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect((circle.decoration as BoxDecoration).color, AppColors.primary);
      expect(tester.getSize(find.byType(ProfilePhoto)), const Size(40, 40));
    });

    testWidgets('${screen.key} keeps initials while the photo loads', (
      WidgetTester tester,
    ) async {
      imageCache.putIfAbsent(
        const NetworkImage(_photo),
        () => OneFrameImageStreamCompleter(Completer<ImageInfo>().future),
      );
      await open(tester, _photo);
      expect(find.text('GB'), findsOneWidget);
    });

    testWidgets('${screen.key} keeps initials when the photo fails', (
      WidgetTester tester,
    ) async {
      await open(tester, _photo);
      await tester.pumpAndSettle();
      expect(find.text('GB'), findsOneWidget);
    });
  }
}

Future<List<String>> _open(
  WidgetTester tester,
  Widget home,
  Object? photo,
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
  final List<String> paths = <String>[];
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        connectivityPortProvider.overrideWithValue(_Online()),
        apiClientProvider.overrideWithValue(
          ApiClient(
            client: MockClient((http.Request request) async {
              paths.add(request.url.path);
              return http.Response(
                jsonEncode(_list(photo)),
                200,
                headers: const <String, String>{
                  'content-type': 'application/json',
                },
              );
            }),
            baseUrl: 'https://example.test',
            credentials: AccountStore(database),
          ),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return paths;
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

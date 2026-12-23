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
import 'package:open_agri_net/core/widgets/app_back_button.dart';
import 'package:open_agri_net/features/profile/presentation/profile_page.dart';

void main() {
  test('my profile reads family members and certificates', () {
    final DaOwnProfile? profile = daOwnProfileFromResponse(<String, Object?>{
      'data': <String, Object?>{
        'profile': <String, Object?>{
          'active_status': 'Active',
          'da_id': 'DA-9627590932',
          'full_name': 'Suresh Saheb',
          'position': 'DEVELOPMENT_AGENT',
          'telegram_number': '0947248199',
          'photo': 'https://example.test/photo.png',
          'family_members': <Object>[
            <String, Object?>{
              'id': 'a72a9c58-15ea-4dfd-aea2-3e4c6517971b',
              'name': 'nikky',
              'relationship': 'REL_BROTHER',
              'date_of_birth': null,
            },
          ],
          'qualifications': <Object>[
            <String, Object?>{
              'education_level': 'CERTIFICATE',
              'passout_year': 2004,
              'is_main': true,
              'certificates': <Object>[
                <String, Object?>{
                  'document_id': '2b431437-4a8a-435c-b1a4-15d213a93aba',
                  'name': 'Bus.png',
                },
              ],
            },
          ],
        },
      },
    });
    expect(profile?.fullName, 'Suresh Saheb');
    expect(profileLabel(profile!.position), 'Development Agent');
    expect(profile.telegramNumber, '0947248199');
    expect(profile.photoUrl, 'https://example.test/photo.png');
    expect(profile.family, hasLength(1));
    expect(profile.family.first.name, 'nikky');
    expect(profileLabel(profile.family.first.relationship), 'Brother');
    expect(profile.certificateCount, 1);
    expect(profile.qualifications.first.certificates.first.name, 'Bus.png');
    expect(profileLabel('CERTIFICATE'), 'Certificate');
    expect(profileLabel('LIVESTOCK'), 'Livestock');
  });

  test('profile field edits use the change-request update body', () {
    expect(profileRegistryCode('Livestock'), 'LIVESTOCK');
    expect(profileRegistryCode('Crop Production'), 'CROP_PRODUCTION');
    expect(profileRegistryCode('Crop production'), 'CROP_PRODUCTION');
    expect(profileRegistryCode('Single'), 'SINGLE');
    expect(profileRegistryCode('Married'), 'MARRIED');
    expect(profileRegistryCode('married'), 'MARRIED');
    expect(profileRegistryCode('Livestock'), 'LIVESTOCK');
    expect(profileStoredPhone('0911234411'), '0911234411');
    expect(profileStoredPhone('+251 91 123 4411'), '0911234411');
    expect(profileStoredPhone('+251911234411'), '0911234411');
    expect(profileStoredPhone('0947248199'), '0947248199');
    expect(profileStoredPhone('+251 94 724 8199'), '0947248199');
    expect(profileMaritalOptions, <String>[
      'Single',
      'Married',
      'Widowed',
      'Divorced',
      'Separated',
    ]);
    expect(profileSpecialisationOptions, <String>[
      'Crop production',
      'Livestock',
      'Natural resources',
      'Agronomy',
      'Horticulture',
      'Other',
    ]);
    expect(
      profileOptionLabel('LIVESTOCK', profileSpecialisationOptions),
      'Livestock',
    );
    expect(profileOptionLabel('SINGLE', profileMaritalOptions), 'Single');
    expect(profileEditSections['marital_status'], 'Identity');
    expect(profileEditSections['mobile'], 'Contact');
    expect(profileEditSections['telegram'], 'Contact');
    expect(profileEditSections['specialisation'], 'Qualifications');
    expect(
      profileUpdateChangeBody(
        userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        clientOpId: '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
        section: 'Qualifications',
        changes: <Map<String, Object?>>[
          profileFieldChange(
            property: 'specialisation',
            oldValue: 'LIVESTOCK',
            newValue: 'CROP_PRODUCTION',
          ),
        ],
      ),
      <String, Object?>{
        'user_id': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        'section': 'Qualifications',
        'action': 'update',
        'changes': <Map<String, Object?>>[
          <String, Object?>{
            'property': 'specialisation',
            'old': 'LIVESTOCK',
            'new': 'CROP_PRODUCTION',
          },
        ],
        'reason': 'Updated from My profile',
        'client_op_id': '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
      },
    );
  });

  test('profile additions use the change-request body', () {
    expect(profileRelationshipCode('Sister'), 'REL_SISTER');
    expect(profileRelationshipCode('REL_BROTHER'), 'REL_BROTHER');
    expect(profileEducationCode('Certificate'), 'CERTIFICATE');
    expect(profilePassoutYear('2014-06-01'), 2014);

    expect(
      profileAddChangeBody(
        userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        clientOpId: '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
        section: 'Education records',
        property: 'record:new',
        value: <String, Object?>{
          'education_level': 'CERTIFICATE',
          'passout_year': 2014,
        },
      ),
      <String, Object?>{
        'user_id': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        'section': 'Education records',
        'action': 'add',
        'changes': <Map<String, Object?>>[
          <String, Object?>{
            'property': 'record:new',
            'old': null,
            'new': <String, Object?>{
              'education_level': 'CERTIFICATE',
              'passout_year': 2014,
            },
          },
        ],
        'reason': 'Updated from My profile',
        'client_op_id': '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
      },
    );
    expect(
      profileAddChangeBody(
        userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        clientOpId: 'cd176236-9087-4ba5-bfe6-c54f1ede50a3',
        section: 'Family members',
        property: 'family:new',
        value: <String, Object?>{
          'name': 'Harpeet',
          'relationship': 'REL_SISTER',
          'date_of_birth': '2026-12-01',
        },
      )['changes'],
      <Map<String, Object?>>[
        <String, Object?>{
          'property': 'family:new',
          'old': null,
          'new': <String, Object?>{
            'name': 'Harpeet',
            'relationship': 'REL_SISTER',
            'date_of_birth': '2026-12-01',
          },
        },
      ],
    );
  });

  test('change requests read the list of field changes', () {
    final List<DaProfileChange> changes = daChangeRequestsFromResponse(
      <String, Object?>{
        'status': 'success',
        'data': <Object>[
          <String, Object?>{
            'name': 'DA-PCR-2026-0000146',
            'section': 'Family members',
            'status': 'Pending',
            'status_label': 'Waiting for a decision',
            'reason': 'Updated from My profile',
            'changes': <Object>[
              <String, Object?>{
                'property': 'family:new',
                'old': null,
                'new': <String, Object?>{
                  'date_of_birth': '2026-12-01',
                  'name': 'Harpeet',
                  'relationship': 'REL_SISTER',
                },
              },
            ],
          },
          <String, Object?>{
            'name': 'DA-PCR-2026-0000139',
            'section': 'Education records',
            'status': 'Pending',
            'changes': <Object>[
              <String, Object?>{
                'property': 'record:new',
                'old': null,
                'new': <String, Object?>{
                  'education_level': 'CERTIFICATE',
                  'passout_year': 2014,
                },
              },
            ],
          },
          <String, Object?>{
            'section': 'Contact',
            'status': 'Approved',
            'changes': <Object>[
              <String, Object?>{
                'property': 'email',
                'old': 'suresh@gmail.com',
                'new': 'suressh@gmail.com',
              },
            ],
          },
        ],
      },
    );
    expect(changes, hasLength(3));
    expect(changes.first.statusLabel, 'Waiting for a decision');
    expect(
      changes.first.fields.map((DaFieldChange field) => field.field),
      <String>['name', 'relationship', 'date_of_birth'],
    );
    expect(changes.first.fields[1].toValue, 'Sister');
    expect(changes[1].fields.first.toValue, 'Certificate');
    expect(changes[1].fields.last.toValue, '2014');
    expect(changes.last.fields.single.field, 'email');
    expect(changes.last.fields.single.fromValue, 'suresh@gmail.com');
    expect(changes.last.fields.single.toValue, 'suressh@gmail.com');
  });

  test(
    'certificate upload posts the file, then the education record',
    () async {
      final _Capture capture = _Capture();
      final DaServicesApi api = DaServicesApi(
        ApiClient(client: capture, baseUrl: 'https://example.test'),
      );
      capture.json = <String, Object?>{
        'status': 'success',
        'message': 'Document uploaded.',
        'data': <String, Object?>{
          'document_id': '5768c690-cf80-495a-9f64-56a35b1717c6',
          'file_name': 'file-sample_150kB.pdf',
          'url': 'https://garage.example/file.pdf',
        },
      };
      final ApiResult uploaded = await api.uploadProfileDocument(
        fileName: 'file-sample_150kB.pdf',
        bytes: <int>[1, 2, 3, 4],
      );
      expect(uploaded.ok, isTrue);
      final DaUploadedDocument? document = daUploadedDocumentFromResponse(
        uploaded.json,
      );
      expect(document?.documentId, '5768c690-cf80-495a-9f64-56a35b1717c6');
      expect(document?.fileName, 'file-sample_150kB.pdf');
      final http.MultipartRequest file = capture.last! as http.MultipartRequest;
      expect(file.method, 'POST');
      expect(file.url.path, '/v1/da-services/profile/uploads');
      expect(file.files, hasLength(1));
      expect(file.files.single.field, 'file');
      expect(file.files.single.filename, 'file-sample_150kB.pdf');

      capture.json = <String, Object?>{
        'status': 'success',
        'message': 'Change request submitted',
        'data': <String, Object?>{'status': 'Pending'},
      };
      final ApiResult submitted = await api.submitProfileChange(
        profileAddChangeBody(
          userId: 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
          clientOpId: '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
          section: 'Education records',
          property: 'record:new',
          value: <String, Object?>{
            'education_level': 'CERTIFICATE',
            'passout_year': 2014,
          },
        ),
      );
      expect(submitted.ok, isTrue);
      expect(
        profileResponseMessage(submitted.json),
        'Change request submitted',
      );
      final http.Request request = capture.last! as http.Request;
      expect(request.url.path, '/v1/da-services/profile/change-requests');
      expect(jsonDecode(request.body), <String, Object?>{
        'user_id': 'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
        'section': 'Education records',
        'action': 'add',
        'changes': <Object>[
          <String, Object?>{
            'property': 'record:new',
            'old': null,
            'new': <String, Object?>{
              'education_level': 'CERTIFICATE',
              'passout_year': 2014,
            },
          },
        ],
        'reason': 'Updated from My profile',
        'client_op_id': '3d425d16-f75f-49f6-b3aa-1a35c4a57538',
      });
    },
  );

  testWidgets('demographics shows the registry profile fields', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2200);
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
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _ProfileScript script = _ProfileScript();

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
          home: FarmerProfilePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      script.uris.any((Uri uri) => uri.path.endsWith('/profile/my_profile')),
      isTrue,
    );
    expect(find.text('0'), findsOneWidget);
    expect(find.text('Selamawit Tesfaye Girma'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('DA-5167618350'), findsOneWidget);
    expect(find.textContaining('Kutaber'), findsWidgets);
    final ServiceTenure? tenure = serviceTenure('2019-10-01', DateTime.now());
    expect(find.text(tenure!.years), findsOneWidget);
    expect(find.text('Since ${tenure.since}'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.ensureVisible(find.text('Family members / dependents'));
    await tester.tap(find.text('Family members / dependents'));
    await tester.pumpAndSettle();
    expect(find.text('No family members yet.'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Qualifications & learning'));
    await tester.tap(find.text('Qualifications & learning'));
    await tester.pumpAndSettle();
    expect(find.text('Diploma'), findsOneWidget);
    expect(find.text('Livestock'), findsOneWidget);
    expect(find.text('No certificates yet.'), findsOneWidget);
    await tester.tap(find.byType(AppBackButton).first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Demographics & personal details'));
    await tester.tap(find.text('Demographics & personal details'));
    await tester.pumpAndSettle();

    expect(find.text('Drag & drop your photo here'), findsOneWidget);
    final Finder add = find.widgetWithText(FilledButton, 'Add');
    final Finder cancel = find.widgetWithText(FilledButton, 'Cancel');
    expect(tester.widget<FilledButton>(add).onPressed, isNull);
    expect(tester.widget<FilledButton>(cancel).onPressed, isNull);
    await tester.ensureVisible(find.text('Edit'));
    await tester.tap(find.text('Edit'));
    await tester.pump();
    expect(tester.widget<FilledButton>(add).onPressed, isNotNull);
    expect(tester.widget<FilledButton>(cancel).onPressed, isNotNull);
    expect(find.text('Mrs'), findsOneWidget);
    expect(find.text('Selamawit'), findsOneWidget);
    expect(find.text('Tesfaye'), findsOneWidget);
    expect(find.text('9720110400000002'), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
    expect(find.text('Single'), findsOneWidget);
    expect(find.text('Megabit'), findsOneWidget);
    expect(find.text('1990'), findsOneWidget);
    expect(find.text('0911234411'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('profile-telegram-field')));
    expect(find.byKey(const Key('profile-telegram-field')), findsOneWidget);
    expect(find.text('TELEGRAM NUMBER'), findsOneWidget);
    expect(find.widgetWithText(TextField, '0947248199'), findsOneWidget);
    expect(
      find.text('svctest.selamawit.0913110402@example.org'),
      findsOneWidget,
    );
    expect(find.text('Diploma'), findsNothing);
    expect(find.text('Education level'), findsNothing);
    expect(find.text('Senior development agent'), findsWidgets);
    expect(find.text('Livestock'), findsOneWidget);
    expect(find.text('Ethiopia'), findsOneWidget);
    expect(find.text('Amhara'), findsOneWidget);
    expect(find.text('South Wello'), findsOneWidget);
    expect(find.text('Kutaber'), findsWidgets);

    await tester.tap(find.byType(AppBackButton).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('My change requests'));
    await tester.tap(find.text('My change requests'));
    await tester.pumpAndSettle();
    expect(
      script.uris.any(
        (Uri uri) =>
            uri.path.endsWith('/profile/change-requests') &&
            uri.queryParameters['limit'] == '50' &&
            uri.queryParameters['start'] == '0' &&
            uri.queryParameters['user_id'] ==
                'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
      ),
      isTrue,
    );
    expect(find.text('Contact · Phone number'), findsNWidgets(2));
    expect(find.text('DA-PCR-2026-0000136'), findsOneWidget);
    expect(find.text('DA-PCR-2026-0000125'), findsOneWidget);
    expect(find.text('Applied'), findsNWidgets(2));
    expect(
      find.text('Each edit you submit goes to your Woreda supervisor.'),
      findsOneWidget,
    );

    await tester.tap(find.text('DA-PCR-2026-0000125'));
    await tester.pumpAndSettle();
    expect(find.text('0913110402'), findsOneWidget);
    expect(find.text('+251 91 234 5678'), findsOneWidget);
    expect(find.text('Approved from frontend'), findsOneWidget);
    expect(find.text('Updated from My profile'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);

    await tester.tap(find.byType(AppBackButton).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppBackButton).first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Settings'));
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('ACCESSIBILITY'), findsOneWidget);
    expect(find.text('High contrast'), findsNothing);
    expect(find.text('Read Screen'), findsNothing);
    expect(find.text('DATA & ACCOUNT'), findsOneWidget);
  });

  testWidgets('demographics edit submits only the pencil fields', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 2400);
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
        serverBody: '{"data":{"user":{"user":"c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal"}}}',
      ),
    );
    final _ProfileScript script = _ProfileScript();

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
          home: FarmerProfilePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Demographics & personal details'));
    await tester.tap(find.text('Demographics & personal details'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    await tester.ensureVisible(find.text('Edit'));
    await tester.tap(find.text('Edit'));
    await tester.pump();

    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.byKey(const Key('profile-marital-picker')), findsOneWidget);
    expect(find.byKey(const Key('profile-phone-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-telegram-field')), findsOneWidget);
    expect(
      find.byKey(const Key('profile-specialisation-picker')),
      findsOneWidget,
    );
    expect(find.widgetWithText(TextField, '0911234411'), findsOneWidget);
    expect(find.widgetWithText(TextField, '0947248199'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Single'), findsNothing);
    expect(find.widgetWithText(TextField, 'Livestock'), findsNothing);
    expect(find.widgetWithText(TextField, 'Female'), findsNothing);
    expect(find.text('Single'), findsOneWidget);
    expect(find.text('Livestock'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Mrs'), findsNothing);
    expect(
      find.widgetWithText(
        TextField,
        'svctest.selamawit.0913110402@example.org',
      ),
      findsNothing,
    );
    expect(find.widgetWithText(TextField, 'Amhara'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, '0911234411'),
      '+251 91 234 5678',
    );
    await tester.enterText(
      find.widgetWithText(TextField, '0947248199'),
      '+251 91 100 0000',
    );
    await tester.ensureVisible(find.byKey(const Key('profile-marital-picker')));
    await tester.tap(find.byKey(const Key('profile-marital-picker')));
    await tester.pumpAndSettle();
    expect(find.text('Married'), findsOneWidget);
    expect(find.text('Widowed'), findsOneWidget);
    expect(find.text('Divorced'), findsOneWidget);
    expect(find.text('Separated'), findsOneWidget);
    await tester.tap(find.text('Married'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(const Key('profile-specialisation-picker')),
    );
    await tester.tap(find.byKey(const Key('profile-specialisation-picker')));
    await tester.pumpAndSettle();
    expect(find.text('Crop production'), findsOneWidget);
    expect(find.text('Natural resources'), findsOneWidget);
    expect(find.text('Agronomy'), findsOneWidget);
    expect(find.text('Horticulture'), findsOneWidget);
    expect(find.text('Other'), findsOneWidget);
    await tester.tap(find.text('Crop production'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add'));
    await tester.pumpAndSettle();

    expect(script.posts, hasLength(3));
    expect(
      script.posts.map((Map<String, Object?> body) => body['section']),
      <String>['Identity', 'Contact', 'Qualifications'],
    );
    expect(script.posts[0]['action'], 'update');
    expect(script.posts[0]['reason'], 'Updated from My profile');
    expect(
      script.posts[0]['user_id'],
      'c0e3abdf63a54a8de3af9ef5dba34fc8@iam.internal',
    );
    expect(script.posts[0]['changes'], <Map<String, Object?>>[
      <String, Object?>{
        'property': 'marital_status',
        'old': 'SINGLE',
        'new': 'MARRIED',
      },
    ]);
    expect(script.posts[1]['section'], 'Contact');
    expect(script.posts[1]['action'], 'update');
    expect(script.posts[1]['reason'], 'Updated from My profile');
    expect(script.posts[1]['changes'], <Map<String, Object?>>[
      <String, Object?>{
        'property': 'mobile',
        'old': '0911234411',
        'new': '0912345678',
      },
      <String, Object?>{
        'property': 'telegram',
        'old': '0947248199',
        'new': '0911000000',
      },
    ]);
    expect(script.posts[2]['section'], 'Qualifications');
    expect(script.posts[2]['changes'], <Map<String, Object?>>[
      <String, Object?>{
        'property': 'specialisation',
        'old': 'LIVESTOCK',
        'new': 'CROP_PRODUCTION',
      },
    ]);
    expect(
      script.posts.every(
        (Map<String, Object?> body) =>
            (body['client_op_id'] as String).isNotEmpty,
      ),
      isTrue,
    );
    expect(find.text('Change request submitted'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('Single'), findsOneWidget);
    expect(find.text('0911234411'), findsOneWidget);
    expect(find.text('0947248199'), findsOneWidget);
    expect(find.text('Livestock'), findsOneWidget);
    expect(find.text('Married'), findsNothing);
    expect(find.text('0912345678'), findsNothing);
    expect(find.text('0911000000'), findsNothing);
    expect(find.text('Crop Production'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}

class _ProfileScript extends http.BaseClient {
  final List<Uri> uris = <Uri>[];
  final List<Map<String, Object?>> posts = <Map<String, Object?>>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    uris.add(request.url);
    if (request.method == 'POST' &&
        request.url.path.endsWith('/change-requests') &&
        request is http.Request) {
      posts.add(jsonDecode(request.body) as Map<String, Object?>);
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(
            jsonEncode(<String, Object?>{
              'status': 'success',
              'message': 'Change request submitted',
              'data': <String, Object?>{'status': 'Pending'},
            }),
          ),
        ),
        200,
        headers: const <String, String>{'content-type': 'application/json'},
      );
    }
    final Object body = request.url.path.endsWith('/change-requests')
        ? _requests
        : request.url.path.endsWith('/my_profile') ||
              request.url.path.endsWith('/profile/me')
        ? _profile
        : const <String, Object?>{'status': 'success'};
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(body))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _requests = <String, Object?>{
  'status': 'success',
  'meta': <String, Object?>{'limit': 50, 'start': 0, 'total': 2},
  'data': <Object>[
    <String, Object?>{
      'name': 'DA-PCR-2026-0000136',
      'section': 'Contact',
      'status': 'Applied',
      'reason': 'Updated from My profile',
      'decision_note': 'Approved',
      'creation': '2026-11-04T17:08:40.003136',
      'decided_at': '2026-11-04T17:13:11.450119',
      'approver': '566c6253f94b55159ff450c505abc496@iam.internal',
      'registry_approval': 'Pending',
      'registry_sync_state': 'Accepted',
      'registry_reference': '47ec06a4-87ab-4bb7-a275-93a8a1d59d24',
      'changes': <String, Object?>{
        'mobile': <String, Object?>{
          'from': '+251 91 234 5678',
          'to': '+251 91 234 5680',
        },
      },
    },
    <String, Object?>{
      'name': 'DA-PCR-2026-0000125',
      'section': 'Contact',
      'status': 'Applied',
      'reason': 'Updated from My profile',
      'decision_note': 'Approved from frontend',
      'creation': '2026-11-04T14:09:56.855725',
      'decided_at': '2026-11-04T14:11:30.691342',
      'approver': '566c6253f94b55159ff450c505abc496@iam.internal',
      'registry_approval': 'Approved',
      'registry_sync_state': 'Accepted',
      'registry_reference': 'bbf6e070-e38c-49c5-8358-e6c2f7764395',
      'changes': <String, Object?>{
        'mobile': <String, Object?>{
          'from': '0913110402',
          'to': '+251 91 234 5678',
        },
      },
    },
  ],
};

const Map<String, Object?> _profile = <String, Object?>{
  'status': 'success',
  'data': <String, Object?>{
    'pending_requests': <Object>[
      <String, Object?>{
        'section': 'Contact',
        'status': 'Applied',
        'reason': 'Updated from My profile',
        'changes': <String, Object?>{
          'mobile': <String, Object?>{
            'from': '+251 91 234 5678',
            'to': '+251 91 234 5680',
          },
        },
      },
    ],
    'profile': <String, Object?>{
      'active_status': 'Active',
      'birth_month_name': 'Megabit',
      'birth_year_ec': 1990,
      'country': 'Ethiopia',
      'da_id': 'DA-5167618350',
      'education_tier': 'Diploma',
      'email': 'svctest.selamawit.0913110402@example.org',
      'father_name': 'Tesfaye',
      'fayda_id': '9720110400000002',
      'first_name': 'Selamawit',
      'full_name': 'Selamawit Tesfaye Girma',
      'gender': 'Female',
      'joined_at': '2019-10-01',
      'kebele': 'ET01010805',
      'kebele_name': 'Kutaber',
      'marital_status': 'Single',
      'mobile': '0911234411',
      'telegram_number': '0947248199',
      'position': 'Senior development agent',
      'region_name': 'Amhara',
      'salutation': 'Mrs',
      'specialisation': 'Livestock',
      'woreda_name': 'Kutaber',
      'zone_name': 'South Wello',
    },
  },
};

class _Capture extends http.BaseClient {
  http.BaseRequest? last;
  Map<String, Object?> json = const <String, Object?>{'status': 'success'};

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    last = request;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(json))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:open_agri_net/app/providers.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:open_agri_net/core/export/table_export.dart';
import 'package:open_agri_net/core/l10n/app_localizations.dart';
import 'package:open_agri_net/core/network/api_client.dart';
import 'package:open_agri_net/core/sync/connectivity_port.dart';
import 'package:open_agri_net/core/theme/app_theme.dart';
import 'package:open_agri_net/features/auth/application/auth_providers.dart';
import 'package:open_agri_net/features/auth/data/local_account.dart';
import 'package:open_agri_net/features/farmers/presentation/my_farmers_list_page.dart';

void main() {
  test('table export writes non-empty csv, xlsx, and pdf', () async {
    const List<String> headers = <String>['Name', 'Farmer ID'];
    const List<List<String>> rows = <List<String>>[
      <String>['Genet Bekele Mulugeta', 'FR-763298575803'],
    ];
    final List<int> csv = await tableExportBytes(
      headers: headers,
      rows: rows,
      kind: ExportKind.csv,
    );
    final List<int> xlsx = await tableExportBytes(
      headers: headers,
      rows: rows,
      kind: ExportKind.excel,
    );
    final List<int> pdf = await tableExportBytes(
      headers: headers,
      rows: rows,
      kind: ExportKind.pdf,
    );
    expect(csv, isNotEmpty);
    expect(utf8.decode(csv), contains('Genet Bekele Mulugeta'));
    expect(utf8.decode(csv), contains('FR-763298575803'));
    expect(xlsx, isNotEmpty);
    expect(xlsx.sublist(0, 2), <int>[0x50, 0x4B]);
    expect(
      utf8.decode(xlsx, allowMalformed: true),
      contains('FR-763298575803'),
    );
    final Directory dir = Directory.systemTemp.createTempSync('oan-xlsx');
    addTearDown(() => dir.deleteSync(recursive: true));
    final File workbook = File('${dir.path}/farmers.xlsx')
      ..writeAsBytesSync(xlsx);
    final ProcessResult unzipped = await Process.run('unzip', <String>[
      '-p',
      workbook.path,
      'xl/worksheets/sheet1.xml',
    ]);
    expect(unzipped.exitCode, 0);
    expect(unzipped.stdout, contains('Genet Bekele Mulugeta'));
    expect(unzipped.stdout, contains('FR-763298575803'));
    expect(pdf, isNotEmpty);
    expect(latin1.decode(pdf.take(8).toList()), startsWith('%PDF-'));
    expect(
      latin1.decode(pdf, allowInvalid: true),
      contains('Genet Bekele Mulugeta'),
    );
    expect(latin1.decode(pdf, allowInvalid: true), contains('FR-763298575803'));
  });

  testWidgets(
    'my farmers export downloads shown farmers as pdf, xlsx, and csv',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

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

      final List<_ExportFile> files = <_ExportFile>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            connectivityPortProvider.overrideWithValue(_Online()),
            apiClientProvider.overrideWithValue(
              ApiClient(
                client: _FarmersScript(),
                baseUrl: 'https://example.test',
                credentials: AccountStore(database),
              ),
            ),
          ],
          child: MaterialApp(
            theme: AppTheme.light(),
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MyFarmersListPage(
              shareExport: (String filename, List<int> bytes) async {
                files.add(_ExportFile(filename, bytes));
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
      expect(find.text('Zewditu Bekele Mulugetaa'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'Genet');
      await tester.pumpAndSettle();
      expect(find.text('Genet Bekele Mulugeta'), findsOneWidget);
      expect(find.text('Zewditu Bekele Mulugetaa'), findsNothing);

      await _exportFormat(tester, files, 'PDF document (.pdf)');
      await _exportFormat(tester, files, 'Excel spreadsheet (.xlsx)');
      await _exportFormat(tester, files, 'CSV file (.csv)');

      expect(files, hasLength(3));
      expect(files[0].filename, 'my-farmers.pdf');
      expect(files[1].filename, 'my-farmers.xlsx');
      expect(files[2].filename, 'my-farmers.csv');

      final String pdf = latin1.decode(files[0].bytes, allowInvalid: true);
      expect(files[0].bytes, isNotEmpty);
      expect(pdf, startsWith('%PDF-'));
      expect(pdf, contains('Genet Bekele Mulugeta'));
      expect(pdf, contains('FR-763298575803'));
      expect(pdf, isNot(contains('Zewditu Bekele Mulugetaa')));

      expect(files[1].bytes, isNotEmpty);
      expect(files[1].bytes.sublist(0, 2), <int>[0x50, 0x4B]);
      final String xlsx = utf8.decode(files[1].bytes, allowMalformed: true);
      expect(xlsx, contains('Genet Bekele Mulugeta'));
      expect(xlsx, contains('FR-763298575803'));
      expect(xlsx, isNot(contains('Zewditu Bekele Mulugetaa')));

      final String csv = utf8.decode(files[2].bytes);
      expect(files[2].bytes, isNotEmpty);
      expect(csv, contains('Genet Bekele Mulugeta'));
      expect(csv, contains('FR-763298575803'));
      expect(csv, contains('+251977961714'));
      expect(csv, contains('Lekatit'));
      expect(csv, contains('Active'));
      expect(csv, isNot(contains('Zewditu Bekele Mulugetaa')));
    },
  );
}

Future<void> _exportFormat(
  WidgetTester tester,
  List<_ExportFile> files,
  String label,
) async {
  final int before = files.length;
  await tester.tap(find.byKey(const Key('list-download')));
  await tester.pumpAndSettle();
  expect(find.text('PDF document (.pdf)'), findsOneWidget);
  expect(find.text('Excel spreadsheet (.xlsx)'), findsOneWidget);
  expect(find.text('CSV file (.csv)'), findsOneWidget);
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.tap(find.text('Export'));
  await tester.pumpAndSettle();
  expect(files, hasLength(before + 1));
}

class _ExportFile {
  const _ExportFile(this.filename, this.bytes);

  final String filename;
  final List<int> bytes;
}

class _Online implements ConnectivityPort {
  @override
  Future<bool> get isOnline async => true;

  @override
  Stream<bool> get onStatusChanged => const Stream<bool>.empty();
}

class _FarmersScript extends http.BaseClient {
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(jsonEncode(_farmers))),
      200,
      headers: const <String, String>{'content-type': 'application/json'},
    );
  }
}

const Map<String, Object?> _farmers = <String, Object?>{
  'status': 'success',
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
        'status': 'Active',
      },
      <String, Object?>{
        'farmer_id': '87711300-af42-4ffe-a8b4-d7e636c5bf4a',
        'farmer_name': 'Zewditu Bekele Mulugetaa',
        'kebele': 'Lekatit',
        'phone': '+251979661022',
        'reg_id': 'FR-297590870792',
        'region': 'Tigray',
        'woreda': 'Shire Endaslasie town',
        'status': 'Inactive',
      },
    ],
    'total': 2,
  },
};

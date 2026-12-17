import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:open_agri_net/core/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

void main() {
  test('schema 2 adds pest tables and keeps existing rows', () async {
    final Directory dir = await Directory.systemTemp.createTemp('oan_pest_db');
    final File file = File(p.join(dir.path, 'open_agri_net.sqlite'));
    final Database raw = sqlite3.open(file.path);
    raw
      ..execute('''
        CREATE TABLE farm_records (
          id TEXT NOT NULL,
          note TEXT NOT NULL,
          updated_at_ms INTEGER NOT NULL,
          sync_state TEXT NOT NULL,
          server_note TEXT NULL,
          PRIMARY KEY (id)
        )
      ''')
      ..execute(
        "INSERT INTO farm_records (id, note, updated_at_ms, sync_state) "
        "VALUES ('1', 'teff', 10, 'savedOnDevice')",
      )
      ..execute('''
        CREATE TABLE outbox_entries (
          entity_type TEXT NOT NULL,
          entity_id TEXT NOT NULL,
          action TEXT NOT NULL,
          payload_json TEXT NOT NULL,
          revision INTEGER NOT NULL,
          sync_state TEXT NOT NULL,
          server_payload_json TEXT NULL,
          PRIMARY KEY (entity_type, entity_id)
        )
      ''')
      ..execute('''
        CREATE TABLE app_settings (
          key TEXT NOT NULL,
          value TEXT NOT NULL,
          PRIMARY KEY (key)
        )
      ''')
      ..execute(
        "INSERT INTO app_settings (key, value) VALUES ('language', 'am')",
      )
      ..execute('PRAGMA user_version = 1')
      ..close();

    final AppDatabase database = AppDatabase(
      NativeDatabase(file, setup: AppDatabase.configureSqlite),
    );
    addTearDown(database.close);
    addTearDown(() => dir.delete(recursive: true));

    final FarmRecord? record = await database.farmById('1');
    expect(record?.note, 'teff');
    expect(await database.readLanguageCode(), 'am');

    final List<String> names = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name IN ('farm_records', 'outbox_entries', 'app_settings', "
          "'pest_history', 'pest_info')",
        )
        .map((QueryRow row) => row.read<String>('name'))
        .get();
    expect(names.toSet(), <String>{
      'farm_records',
      'outbox_entries',
      'app_settings',
      'pest_history',
      'pest_info',
    });

    expect(await _pragmaString(database, 'journal_mode'), 'wal');
    expect(await _pragmaInt(database, 'synchronous'), 1);
    expect(await _pragmaInt(database, 'cache_size'), -1000);

    final int historyCount = await database
        .customSelect('SELECT COUNT(*) AS n FROM pest_history')
        .map((QueryRow row) => row.read<int>('n'))
        .getSingle();
    expect(historyCount, 0);
  });
}

Future<String> _pragmaString(AppDatabase database, String name) {
  return database
      .customSelect('PRAGMA $name')
      .map((QueryRow row) => row.read<String>(name))
      .getSingle();
}

Future<int> _pragmaInt(AppDatabase database, String name) {
  return database
      .customSelect('PRAGMA $name')
      .map((QueryRow row) => row.read<int>(name))
      .getSingle();
}

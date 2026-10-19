import 'package:drift/drift.dart';

/// Offline pest knowledge, one row per class and locale (`en` or `am`).
///
/// Copy lives in this table so screens can read it without hardcoded strings.
/// There is no image column. Farmer photos are file paths on pest history.
class PestInfo extends Table {
  TextColumn get pestId => text()();
  TextColumn get locale => text()();
  TextColumn get commonName => text()();
  TextColumn get scientificName => text()();
  TextColumn get summary => text()();
  TextColumn get severity => text()();
  TextColumn get actionsJson => text()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{pestId, locale};
}

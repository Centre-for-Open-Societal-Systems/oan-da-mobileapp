import 'package:drift/drift.dart';

/// One on-device identification. The photo is a file path, never a blob.
@TableIndex(
  name: 'pest_history_created_at_ms',
  columns: {IndexedColumn(#createdAtMs, orderBy: OrderingMode.desc)},
)
class PestHistory extends Table {
  TextColumn get id => text()();
  TextColumn get imagePath => text()();
  TextColumn get pestId => text()();
  IntColumn get confidencePercent => integer()();
  IntColumn get createdAtMs => integer()();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{id};
}

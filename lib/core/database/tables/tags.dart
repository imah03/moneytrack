import 'package:drift/drift.dart';

/// Tag transaksi (many-to-many via tabel link, dibuat di P4).
class Tags extends Table {
  TextColumn get id => text()();
  TextColumn get workspaceId => text()();
  TextColumn get name => text().withLength(min: 1, max: 32)();
  IntColumn get color => integer().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
